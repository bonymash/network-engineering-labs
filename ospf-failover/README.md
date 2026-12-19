# OSPF troubleshooting and failover

Three Cisco 2911 routers in Packet Tracer, running OSPF area 0.
The destination is R3 Loopback0, 10.255.3.3/32.

| Link | Interfaces | Subnet |
| --- | --- | --- |
| R1–R2 | R1 Gi0/0 ↔ R2 Gi0/0 | 10.0.12.0/30 |
| R2–R3 | R2 Gi0/1 ↔ R3 Gi0/0 | 10.0.23.0/30 |
| R1–R3 | R1 Gi0/1 ↔ R3 Gi0/1 | 10.0.13.0/30 |

The first link-down test failed: R1 had no route to the loopback. A direct
ping between R3 and R2 passed, but OSPF was not enabled on R3 Gi0/0.
Adding 10.0.23.0/30 to area 0 on R3 brought the R2–R3 adjacency to FULL.

The retest switched R1 to R2 automatically (cost 3, 5/5 pings), with no
configuration change on R2 or R3. The direct link is preferred when
available (cost 2). Convergence time was not measured.

Recreate the topology above in Packet Tracer. Check the route from R1 with
`show ip route 10.255.3.3`, shut R1 Gi0/1, wait for the alternate route,
and ping 10.255.3.3. Restore Gi0/1 with `no shutdown`.
See [results.txt](results.txt) for the observed results.

This public copy contains the topology and observed CLI evidence. The original Packet Tracer project file is kept private.
