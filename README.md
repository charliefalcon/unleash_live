# unleash_live
Unleash live - AWS DevOps Engineer Skill Assessment
Multi-region AWS deployment using Terraform with a dedicated **IAM module** and **per-region config directories**.

---

## Repository Structure

```
aws-assessment/
├── terraform/
│   ├── providers.tf              # Two regional AWS provider aliases
│   ├── main.tf                   # Root: wires auth, iam (×2), compute (×2)
│   ├── variables.tf
│   ├── outputs.tf
│   │
│   ├── config/                   ← Per-region config directories
│   │   ├── common.tfvars         # Shared values (email, repo, SNS ARN, project)
│   │   ├── us-east-1/
│   │   │   ├── backend.hcl       # S3 state key for us-east-1
│   │   │   └── terraform.tfvars  # Region-specific overrides (if any)
│   │   └── eu-west-1/
│   │       ├── backend.hcl       # S3 state key for eu-west-1
│   │       └── terraform.tfvars  # Region-specific overrides (if any)
│   │
│   └── modules/
│       ├── auth/                 # Cognito User Pool (us-east-1 only)
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       ├── iam/                  ← NEW: all IAM roles and policies
│       │   ├── main.tf           # Lambda exec, ECS exec, ECS task roles
│       │   ├── variables.tf
│       │   └── outputs.tf
│       └── compute/              # VPC, DynamoDB, ECS, Lambda, API GW
│           ├── main.tf           # Consumes IAM role ARNs as inputs
│           ├── variables.tf
│           ├── outputs.tf
│           └── lambda/
│               ├── greeter.py
│               └── dispatcher.py
│
├── scripts/
│   └── test_deployment.py
├── .github/workflows/
│   └── deploy.yml
└── README.md
```

---

## Module Responsibilities

| Module | What it owns | What it receives |
|--------|-------------|-----------------|
| `auth` | Cognito User Pool, App Client, test user | — |
| `iam` | All IAM roles and inline policies | DynamoDB table ARN, SNS topic ARN |
| `compute` | VPC, DynamoDB, ECS, Lambda, API Gateway | IAM role ARNs from `iam` module |

The dependency chain in `main.tf` is:
```
auth ──► iam ──► compute
              ▲
         (DynamoDB ARN flows
          from compute to iam
          via depends_on)
```

---

## Config Directory Pattern

Instead of a single `terraform.tfvars`, values are split across three files:

```
config/common.tfvars              # email, repo URL, SNS ARN, project tag
config/<region>/terraform.tfvars  # region-specific overrides (e.g. log retention)
config/<region>/backend.hcl       # which S3 key stores this region's state
```

**Why this is better than one flat tfvars:**
- Common values are defined once, not duplicated
- Each region can independently override any variable
- Backend config is co-located with the region it configures
- The `.gitignore` blocks the tfvars files from accidental commits

---

## Prerequisites

- Terraform ≥ 1.5
- AWS CLI configured (`aws configure`)
- Python ≥ 3.10 with `pip install boto3 requests`
- An S3 bucket and DynamoDB table for Terraform state (or remove the `backend "s3" {}` block to use local state)

---

## Deployment (Manual)

### 1. Configure

```bash
# Edit shared values
vim terraform/config/common.tfvars

# Set your Cognito password via env var (keeps it off disk)
export TF_VAR_test_user_password='YourPass1!'

# Edit backend bucket name in both backend files
vim terraform/config/us-east-1/backend.hcl
vim terraform/config/eu-west-1/backend.hcl
```

### 2. Init and apply

```bash
cd terraform

# Initialise with the us-east-1 backend
terraform init -backend-config=config/us-east-1/backend.hcl

# Preview
terraform plan \
  -var-file=config/common.tfvars \
  -var-file=config/us-east-1/terraform.tfvars

# Apply
terraform apply \
  -var-file=config/common.tfvars \
  -var-file=config/us-east-1/terraform.tfvars
```

> Both regions are deployed in a single `apply` because the root module contains both `compute_us_east_1` and `compute_eu_west_1`. The region-specific tfvars file is loaded for any per-region overrides.

### 3. Set permanent Cognito password

```bash
aws cognito-idp admin-set-user-password \
  --user-pool-id  <cognito_user_pool_id output> \
  --username      your@email.com \
  --password      'YourPass1!' \
  --permanent \
  --region us-east-1
```

---

## Running the Test Script

```bash
python scripts/test_deployment.py \
  --user-pool-id  us-east-1_XXXXXXXX \
  --client-id     YYYYYYYYYYYY \
  --username      your@email.com \
  --password      'YourPass1!' \
  --api-us        https://XXXXX.execute-api.us-east-1.amazonaws.com \
  --api-eu        https://YYYYY.execute-api.eu-west-1.amazonaws.com
```

---

## Tear Down

```bash
cd terraform
terraform destroy \
  -var-file=config/common.tfvars \
  -var-file=config/us-east-1/terraform.tfvars
```

---

## CI/CD Pipeline

Five jobs in sequence:

| Job | What it does |
|-----|-------------|
| `lint-validate` | `terraform fmt -check` + `terraform validate` |
| `security-scan` | Checkov static analysis |
| `plan-us-east-1` | `terraform plan` with us-east-1 backend + tfvars |
| `plan-eu-west-1` | `terraform plan` with eu-west-1 backend + tfvars |
| `deploy` | Both plans applied; gated behind GitHub environment approval |
| `integration-tests` | `test_deployment.py` placeholder (runs post-deploy) |

### Required GitHub Secrets

| Secret | Value |
|--------|-------|
| `AWS_ACCESS_KEY_ID` | IAM access key |
| `AWS_SECRET_ACCESS_KEY` | IAM secret key |
| `COGNITO_TEST_PASSWORD` | Permanent Cognito password |
| `CANDIDATE_EMAIL` | Your email address |
