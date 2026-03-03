# config/us-east-1/backend.hcl
# Passed to `terraform init -backend-config=config/us-east-1/backend.hcl`
# Stores the Terraform state for the us-east-1 deployment in S3.

bucket         = "YOUR_TFSTATE_BUCKET_NAME"
key            = "unleash-live/us-east-1/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-state-lock"
encrypt        = true
