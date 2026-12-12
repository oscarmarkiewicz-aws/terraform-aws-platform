# Terraform AWS Platform

AWS platform built with **Terraform**: reusable modules, separate environments and layers, and remote state in **Amazon S3** with S3-native state locking.

---

## Layers

Each layer has its own Terraform state and its own documentation.

1. **[Network](docs/01-network.md)**: VPC across 2 AZs, public/private subnets, NAT Gateway per AZ, remote state in S3
2. **[Application](docs/02-app.md)**: Node.js API on ECS Fargate behind an ALB, RDS PostgreSQL, image built in CodeBuild and stored in ECR

---

## Repository structure

```text
terraform-aws-platform/
├── app/                    # Sample Node.js API, Dockerfile, CodeBuild buildspec
├── bootstrap/              # S3 bucket for remote state (run once, local state)
├── modules/                # Reusable modules
├── envs/
│   └── <env>/
│       └── <layer>/        # One root module per environment and layer
├── docs/                   # Documentation per layer
│   └── screenshots/
├── .gitignore
└── README.md
```

---

## Conventions

- State: one state file per environment and layer, key `envs/<env>/<layer>/terraform.tfstate`.
- Locking: S3-native (`use_lockfile = true`).
- Backend bucket: passed at `terraform init -backend-config="bucket=..."`, so no account ID is stored in the repo.
- Workflow: `terraform plan -out tfplan` → `terraform apply tfplan`.
- Region: `eu-west-3`.

---

## Requirements

| Tool | Version |
| --- | --- |
| Terraform | 1.17.3 |
| AWS provider | `hashicorp/aws ~> 6.0` |
| Docker | Not needed locally, images are built in AWS CodeBuild |

---

## Security

- No credentials in the code. Terraform uses the local AWS CLI profile.
- State bucket: versioning, SSE-S3 encryption, all public access blocked.
- `*.tfstate`, `tfplan` and `.terraform/` are excluded in `.gitignore`.
- No account IDs or ARNs in this repository, placeholders only.

---

## Next steps

- HTTPS with an ACM certificate and a custom domain in Route 53
- Apply the `prod` environment (network is planned, app is validated)
- CI/CD: `plan` on pull request, `apply` after merge