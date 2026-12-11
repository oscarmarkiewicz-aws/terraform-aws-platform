# Network layer

VPC across two Availability Zones, built from a custom Terraform module, with remote state in S3.

---

## What it builds

| # | Resource | Why it matters |
| --- | --- | --- |
| 1 | S3 state bucket | Shared, versioned state that does not live on one laptop |
| 2 | VPC across 2 AZs | Network isolated from other workloads in the account |
| 3 | Public subnets | Internet-facing resources (load balancers, NAT Gateways) |
| 4 | Private subnets | Application and database tiers with no direct internet access |
| 5 | Internet Gateway | Internet access for the public subnets |
| 6 | NAT Gateway per AZ | Outbound internet for private subnets, no single-AZ dependency |
| 7 | Route tables | One public route table, one private route table per AZ |

---

## Architecture

```text
Terraform → S3 state bucket (lock file) → VPC (2 AZs) → public subnets → IGW / private subnets → NAT Gateway per AZ
```

---

## How it works

1. `bootstrap/` creates the S3 state bucket once, with local state.
2. `modules/vpc/` defines the network: VPC, subnets, gateways and routing.
3. `envs/dev/network/` calls the module and stores its state under `envs/dev/network/terraform.tfstate`.
4. During `plan` and `apply` Terraform writes a `.tflock` file next to the state, so two runs cannot change the state at the same time.
5. Other layers read the network outputs (`vpc_id`, subnet IDs) instead of managing the network themselves.

---

## Files

```text
bootstrap/
├── main.tf          # State bucket: versioning, encryption, public access block
└── outputs.tf
modules/vpc/
├── main.tf          # VPC, subnets, IGW, NAT Gateways, route tables
├── variables.tf
└── outputs.tf
envs/dev/network/
├── backend.tf       # S3 backend with use_lockfile
├── providers.tf
├── main.tf          # Calls the VPC module
└── outputs.tf
```

---

## Configuration

| Variable | Dev value | Description |
| --- | --- | --- |
| `name` | `tf-platform-dev` | Prefix for resource names |
| `cidr_block` | `10.0.0.0/16` | VPC CIDR |
| `azs` | `eu-west-3a`, `eu-west-3b` | Availability Zones |
| `public_subnet_cidrs` | `10.0.1.0/24`, `10.0.2.0/24` | One public subnet per AZ |
| `private_subnet_cidrs` | `10.0.11.0/24`, `10.0.12.0/24` | One private subnet per AZ |
| `single_nat_gateway` | `false` (module default) | `true` = one NAT Gateway for both AZs (cheaper, no AZ redundancy) |

---

## Deployment

#### Part 1 — Remote state bucket (bootstrap)

**What I did:** Created the S3 bucket for Terraform state from `bootstrap/`. Versioning keeps every previous state, public access is fully blocked, and the bootstrap itself keeps its state locally because the bucket does not exist before it runs.


![State bucket](screenshots/tf-platform-p1-state-bucket.png)

#### Part 2 — VPC module

**What I did:** Wrote a reusable VPC module instead of using a public one, so every resource and route is defined explicitly. Subnets are created per AZ from lists, and one variable switches between a NAT Gateway per AZ and a single NAT Gateway.

| Setting | Value |
|---|---|
| Module path | `modules/vpc` |
| Subnets | 2 public, 2 private |
| NAT Gateways | 2 (one per AZ) |
| DNS hostnames / support | Enabled |
| Outputs | `vpc_id`, `public_subnet_ids`, `private_subnet_ids`, `nat_gateway_ids` |
| Tags | `Project = terraform-aws-platform`, `Environment = dev`, `ManagedBy = terraform` |

#### Part 3 — Dev network with remote state

**What I did:** Created the dev network that calls the VPC module, with state in the S3 bucket and S3-native locking. Saved the plan to a file and applied exactly that plan, then checked the network in the VPC resource map and the state file in the bucket.

| Setting | Value |
|---|---|
| Path | `envs/dev/network` |
| Backend | S3, bucket name passed at `init` (not stored in the repo) |
| State key | `envs/dev/network/terraform.tfstate` |
| Locking | `use_lockfile = true` |
| Workflow | `plan -out tfplan` → `apply tfplan` |


![Apply output](screenshots/tf-platform-p3-apply-output.png)


![Resource map](screenshots/tf-platform-p3-resource-map.png)


![State object](screenshots/tf-platform-p3-state-object.png)

#### Part 4 — Cleanup

**What I did:** Destroyed the dev network right after the test, because NAT Gateways are billed per hour. The state bucket stays for the next layers.

- [x] `terraform destroy` in `envs/dev/network`
- [x] State bucket `tf-platform-state-<account-id>` kept

![Destroy](screenshots/tf-platform-p4-destroy.png)

---

## Cost estimate

NAT Gateways and their Elastic IPs are the only billed resources, charged per hour while they exist. The network was destroyed after testing. The state bucket holds a few KB and costs effectively nothing.

---

## Summary

- **Terraform modules:** a VPC module written from scratch and used by the dev environment.
- **Remote state:** S3 backend with versioning and S3-native locking (`use_lockfile`), DynamoDB not needed.
- **Network design:** public and private subnets in two AZs with a NAT Gateway per AZ, the standard highly available layout.
- **Safe workflow:** saved plan files and full cleanup after each test.