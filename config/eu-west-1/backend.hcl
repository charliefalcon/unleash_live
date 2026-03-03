# config/eu-west-1/backend.hcl
# Passed to `terraform init -backend-config=config/eu-west-1/backend.hcl`
# Stores the Terraform state for the eu-west-1 deployment in S3.
# NOTE: The state bucket itself lives in us-east-1 (centralised state store).

bucket         = "YOUR_TFSTATE_BUCKET_NAME"
key            = "unleash-live/eu-west-1/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-state-lock"
encrypt        = true
