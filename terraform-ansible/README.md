# Network Security Automation Lab

A portfolio lab for learning AWS networking with Terraform and server
configuration with Ansible.

## Architecture

```text
AWS Stockholm (eu-north-1)
└── VPC: 10.20.0.0/16
    ├── App subnet:        10.20.1.0/24
    └── Management subnet: 10.20.2.0/24

Management security group ── SSH (TCP 22) ──> App security group
No SSH rule from the public internet.
```

## What I verified

- Terraform configuration validated successfully.
- Terraform plan: 7 to add, 0 to change, 0 to destroy.
- The seven planned resources are one VPC, two subnets, two security
  groups and two SSH rules.

Nothing has been deployed to AWS. The SSH rules are planned but have
not been tested with live traffic.

## Local Ansible demo

- Used a Mac as the Ansible control node and an Ubuntu Server ARM64 VM in UTM as the managed host.
- Verified key-based SSH and confirmed that password-only SSH was denied.
- Used `harden-lab.yml` to enforce owner-only access (`0700`) on a directory in the lab user's home folder.
- First run: `changed=1`, `failed=0`. Second run: `changed=0`, `failed=0`.
- The Ansible demo ran locally. The seven-resource AWS Terraform design was validated with `terraform plan` but not deployed.




## Reproduce the local demo

Copy `inventory.example.ini` to `inventory.ini` and substitute your own
Ubuntu VM address and user. Use your own SSH key with Ansible; never commit
it. Select your own AWS credentials in the shell before running Terraform.
The Terraform exercise stops at plan and does not require applying it.
