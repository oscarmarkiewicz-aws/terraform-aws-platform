# Application layer

Containerized Node.js API on **Amazon ECS Fargate** behind an **Application Load Balancer**, with **Amazon RDS for PostgreSQL** as the database. The image is built in **AWS CodeBuild** and stored in **Amazon ECR**. The layer runs on top of the network layer and reads its outputs from remote state.

---

## What it builds

| # | Resource | Why it matters |
| --- | --- | --- |
| 1 | ECR repository | Private registry for the app image, scan on push, lifecycle policy |
| 2 | CodeBuild project | Builds and pushes the image in AWS, no Docker needed locally |
| 3 | Application Load Balancer | Single public entry point, spreads traffic across 2 AZs |
| 4 | ECS Fargate service | Runs the container in private subnets, no servers to manage |
| 5 | RDS PostgreSQL | Managed database in private subnets, encrypted storage |
| 6 | RDS-managed secret | Master password generated and stored in Secrets Manager, never in code or state |
| 7 | Security groups | Chained access: internet → ALB → ECS → RDS |
| 8 | CloudWatch log groups | Build and container logs with retention |

---

## Architecture

```text
app/ (zip) → S3 → CodeBuild → ECR → ECS Fargate (private subnets) ← ALB (public subnets) ← Internet; ECS → RDS PostgreSQL (private subnets)
```

---

## How it works

1. `envs/dev/app` reads `vpc_id` and the subnet IDs of the dev network from its remote state (`terraform_remote_state`).
2. A targeted apply creates the ECR repository and the CodeBuild project first, because the service needs an image before it can start.
3. The `app/` folder is zipped and uploaded to the CodeBuild source bucket. CodeBuild runs `app/buildspec.yml`: logs in to ECR, builds the image for `linux/amd64` and pushes it with a short content-hash tag and `latest`.
4. The full apply creates RDS, the ALB and the ECS service. RDS generates the master password and keeps it in Secrets Manager; ECS injects the `username` and `password` keys of that secret into the container as environment variables.
5. The app connects to PostgreSQL over TLS and verifies the server certificate with the RDS CA bundle baked into the image.
6. The ALB health check calls `/health`; `/` writes a row to the database and returns the visit counter.

---

## Files

```text
app/
├── server.js        # HTTP API: /health and / with a PostgreSQL visit counter
├── package.json
├── package-lock.json
├── Dockerfile       # Node.js LTS (Alpine), RDS CA bundle, runs as non-root
├── .dockerignore
└── buildspec.yml    # CodeBuild: ECR login, docker build, push
modules/
├── ecr/             # Repository, scan on push, lifecycle policy
├── codebuild/       # Source bucket, project, build role, build logs
├── alb/             # ALB, target group (type ip), HTTP listener, ALB security group
├── ecs/             # Cluster, task definition, service, execution role, task security group, logs
└── rds/             # PostgreSQL instance, subnet group, DB security group
envs/dev/app/
├── backend.tf       # S3 backend with use_lockfile
├── providers.tf
├── data.tf          # Network remote state, VPC CIDR
├── variables.tf     # state_bucket, image_tag
├── main.tf          # Calls the five modules with dev values
└── outputs.tf
envs/prod/network/   # Same VPC module, prod CIDR
envs/prod/app/       # Same modules, prod values
```

---

## Configuration

| Setting | Dev | Prod |
| --- | --- | --- |
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` |
| NAT Gateways | 1 per AZ | 1 per AZ |
| ECS tasks | 1 | 2 |
| Task size | 0.25 vCPU, 512 MiB | 0.25 vCPU, 512 MiB |
| RDS class | `db.t4g.micro` | `db.t4g.micro` |
| RDS Multi-AZ | No | Yes |
| Backup retention | 1 day | 7 days |
| Deletion protection | Off | On |
| Final snapshot | Skipped | Created |
| ECR `force_delete` | `true` | `false` |
| Log retention | 7 days | 30 days |

---

## Deployment

#### Part 1 — Image build in CodeBuild

**What I did:** Created the ECR repository and the CodeBuild project with a targeted apply, then uploaded the zipped `app/` folder to the source bucket and started the build with the AWS CLI. CodeBuild runs in privileged mode so it can use Docker, and its role can only read the source object, push to this one repository and write its own logs.

| Setting | Value |
|---|---|
| Build image | `aws/codebuild/amazonlinux-x86_64-standard:6.0` (Amazon Linux 2023) |
| Compute | `BUILD_GENERAL1_SMALL` |
| Source | S3 object `app.zip` in a private, encrypted bucket |
| Base image | `node:26-alpine` from the ECR Public mirror (no Docker Hub rate limits) |
| Image tags | Short content hash (`f49dfa3`) and `latest` |
| Build time | ~1 min (first build `517efb2` was rebuilt after a Dockerfile lint warning) |

![CodeBuild build](screenshots/tf-platform-app-p1-codebuild-build.png)

![ECR image](screenshots/tf-platform-app-p1-ecr-image.png)

#### Part 2 — Dev application layer

**What I did:** Applied the full `envs/dev/app` layer: RDS, ALB and the ECS service on top of the dev network. Terraform waits until the service reaches a steady state, so the apply ends only when the task is running and healthy.

| Setting | Value |
|---|---|
| Path | `envs/dev/app` |
| State key | `envs/dev/app/terraform.tfstate` |
| Network input | `terraform_remote_state` on `envs/dev/network/terraform.tfstate`, bucket passed with `-var` |
| Resources | 30 in total: 10 in the targeted apply (ECR, CodeBuild), 20 in the full apply |
| Apply time | RDS 7 min 32 s, ECS service steady state 47 s |

![Apply output](screenshots/tf-platform-app-p2-apply-output.png)

#### Part 3 — ECS, ALB and RDS

**What I did:** Checked the running service, the target health and the database in the console. The task runs in a private subnet without a public IP, the target is healthy, and RDS is only reachable from the task security group.

| Setting | Value |
|---|---|
| ECS service | `tf-platform-dev-app`, 1 task, Fargate, private subnets, no public IP |
| Target group | Target type `ip`, port 3000, health check `/health` |
| RDS | PostgreSQL 18.3, `db.t4g.micro`, Single-AZ, gp3 20 GiB, encrypted |
| Publicly accessible | No |
| Security groups | ALB: 80 from the internet; ECS: 3000 from ALB SG; RDS: 5432 from ECS SG |
| DB credentials | RDS-managed secret, passed as ECS secrets (`username`, `password`) |

![ECS service](screenshots/tf-platform-app-p3-ecs-service.png)

![Target health](screenshots/tf-platform-app-p3-target-health.png)

![RDS](screenshots/tf-platform-app-p3-rds.png)

#### Part 4 — Test through the ALB

**What I did:** Called the ALB DNS name with curl. `/health` answers without touching the database; `/` returned an increasing visit counter, which confirms the TLS connection from the task to RDS. The counter starts at 3 because I had already called `/` twice in a first check.

| Request | Result |
|---|---|
| `GET /health` | `{"status":"ok"}` |
| `GET /` (1st) | `{"message":"Hello from ECS Fargate","visits":3}` |
| `GET /` (2nd) | `{"message":"Hello from ECS Fargate","visits":4}` |

![Curl output](screenshots/tf-platform-app-p4-curl-output.png)

#### Part 5 — Prod environment (plan only)

**What I did:** Created the prod network and app layers from the same modules with prod values. The prod network was planned but not applied. `envs/prod/app` was only validated with `init -backend=false`, because its plan needs the prod network remote state, which does not exist until the prod network is applied.

| Setting | Value |
|---|---|
| `envs/prod/network` | `init`, `validate`, `plan`: 20 to add (not applied) |
| `envs/prod/app` | `init -backend=false`, `validate` |
| Differences from dev | CIDR `10.1.0.0/16`, 2 tasks, RDS Multi-AZ, deletion protection, final snapshot, 7-day backups |

![Prod plan](screenshots/tf-platform-app-p5-prod-plan.png)

#### Part 6 — Cleanup

**What I did:** Destroyed the app layer and then the network right after the test, because NAT Gateways, the ALB, RDS and Fargate are billed per hour. The state bucket stays.

- [x] `terraform destroy` in `envs/dev/app`: 30 resources, including the ECR repository with its images, the CodeBuild project, its role, logs and source bucket
- [x] `terraform destroy` in `envs/dev/network`
- [x] Checked with the AWS CLI: no NAT Gateway, Elastic IP, ALB, target group, RDS instance, ECS cluster, ECR repository or CodeBuild project left
- [x] RDS-managed secret deleted by RDS together with the instance (not listed, also not pending deletion)
- [x] State bucket `tf-platform-state-<account-id>` kept

![Destroy](screenshots/tf-platform-app-p6-destroy-output.png)

---

## Cost estimate

Hourly cost of the dev test in eu-west-3, on-demand prices:

| Item | Price | Per hour |
| --- | --- | --- |
| NAT Gateway × 2 | $0.05/h each | $0.100 |
| Public IPv4 × 4 (2 NAT, 2 ALB) | $0.005/h each | $0.020 |
| ALB | $0.02646/h + LCU ($0.0084) | ~$0.035 |
| RDS `db.t4g.micro` Single-AZ | $0.018/h | $0.018 |
| RDS gp3 storage 20 GiB | $0.133/GB-month | ~$0.004 |
| Fargate 0.25 vCPU, 0.5 GB | $0.0486/vCPU-h, $0.0053/GB-h | ~$0.015 |
| Secrets Manager secret | $0.40/month | ~$0.001 |
| **Total** | | **~$0.19/h** |

CodeBuild adds $0.005 per build minute (`general1.small`). Data processed by the NAT Gateways ($0.05/GB) was negligible.

---

## Summary

- **Containers on Fargate:** a Node.js API in private subnets behind an ALB, with health checks, a deployment circuit breaker and logs in CloudWatch.
- **Image build without local Docker:** CodeBuild builds the image from an S3 source and pushes it to ECR with a least-privilege role.
- **Managed database:** RDS PostgreSQL with encrypted storage, TLS with certificate verification, and a master password managed by RDS in Secrets Manager.
- **Network security:** security groups chained by reference (internet → ALB → ECS → RDS), no public IPs on tasks or the database.
- **Reusable layers:** five new modules used by dev and prod, network outputs read from remote state, prod planned from the same code.
