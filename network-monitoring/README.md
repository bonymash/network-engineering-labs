# Network monitoring and outage triage

I built a single-VM monitoring lab on Ubuntu with Prometheus and Blackbox Exporter. The goal was to tell a web-service failure apart from a failed DNS or reachability check, and to verify the alert before calling the incident resolved.

```text
Prometheus (127.0.0.1:9090)
  └── Blackbox Exporter (127.0.0.1:9115)
      ├── HTTP → Python test site (127.0.0.1:8080)
      ├── ICMP → VM loopback (127.0.0.1)
      └── DNS  → Ubuntu's local resolver (127.0.0.53:53)
```

## Outage test

1. Run the website and check that all three probes return `probe_success = 1`.
2. Stop only the website. Check that the HTTP probe goes to `0`; use the independent DNS and ICMP probes to narrow the fault. Prometheus evaluates the rule every 10 seconds and requires 30 seconds of continuous HTTP failure before firing.
3. Restart the website and check that HTTP returns to `1`. I also checked the alert history after recovery with `max_over_time(ALERTS{alertname="LabWebDown",alertstate="firing"}[1h])`. It returned `1`, confirming the alert had fired.

The observed HTTP result was **1 → 0 → 1**. On the first run, the ICMP probe returned `0` even though ordinary ping worked. The exporter debug output showed it could not open an ICMP socket. Temporarily allowing ICMP sockets for the exporter user's group on the lab VM resolved it without running the exporter as root. I restored the original setting after the test.

## Reproduce

On a disposable Ubuntu VM with Prometheus, `promtool`, Blackbox Exporter and Python 3 installed, run the following commands in separate terminals from this project directory. Make sure other services are not using ports 8080, 9090 or 9115. Keep the listeners on loopback. The DNS probe assumes `systemd-resolved` is listening at `127.0.0.53`; use your lab's resolver if that differs. The exporter user must be allowed to open ICMP sockets.

```bash
python3 -m http.server 8080 --bind 127.0.0.1 --directory site
```

```bash
prometheus-blackbox-exporter --config.file=blackbox.yml --web.listen-address=127.0.0.1:9115
```

```bash
promtool check config prometheus.yml
prometheus --config.file=prometheus.yml --storage.tsdb.path=./data \
  --storage.tsdb.retention.time=1d --web.listen-address=127.0.0.1:9090
```

Open Prometheus locally or via an SSH tunnel and query `probe_success{job="lab_probes"}`. Use the historical query above to check alert firing after recovery.

**Scope:** All probes ran from the same VM. This validates local service monitoring and alert evaluation, not end-user reachability, external notification delivery, or production availability. A second monitoring host is the next upgrade.

## Outage evidence

### 1. Baseline

HTTP, DNS and ICMP probes all returned 1 (healthy).

![1. Baseline: HTTP, DNS and ICMP probes all returned 1 (healthy).](evidence/01-baseline.png)

### 2. Simulated outage

HTTP fell to 0; DNS and ICMP stayed at 1.

![2. Simulated outage: HTTP fell to 0; DNS and ICMP stayed at 1.](evidence/02-outage.png)

### 3. Alert confirmed

Prometheus alert history confirms LabWebDown entered the firing state; notification delivery was not tested.

![3. Alert confirmed: Prometheus alert history confirms LabWebDown entered the firing state; notification delivery was not tested.](evidence/03-alert.png)

### 4. Recovery

After the test web service restarted, HTTP returned to 1.

![4. Recovery: After the test web service restarted, HTTP returned to 1.](evidence/04-recovery.png)
