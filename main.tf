# ── Authentication (us-east-1 only) ──────────────────────────────────────────
module "auth" {
  source = "./modules/auth"

  test_user_email    = var.test_user_email
  test_user_password = var.test_user_password

  providers = {
    aws = aws.us_east_1
  }
}

# ── IAM: us-east-1 ────────────────────────────────────────────────────────────
module "iam_us_east_1" {
  source = "./modules/iam"

  region          = "us-east-1"
  name_prefix     = "unleash-us-east-1"
  sns_topic_arn   = var.sns_topic_arn
  dynamodb_table_arn = module.compute_us_east_1.dynamodb_table_arn

  providers = {
    aws = aws.us_east_1
  }

  depends_on = [module.compute_us_east_1]
}

# ── IAM: eu-west-1 ────────────────────────────────────────────────────────────
module "iam_eu_west_1" {
  source = "./modules/iam"

  region          = "eu-west-1"
  name_prefix     = "unleash-eu-west-1"
  sns_topic_arn   = var.sns_topic_arn
  dynamodb_table_arn = module.compute_eu_west_1.dynamodb_table_arn

  providers = {
    aws = aws.eu_west_1
  }

  depends_on = [module.compute_eu_west_1]
}

# ── Compute stack: us-east-1 ──────────────────────────────────────────────────
module "compute_us_east_1" {
  source = "./modules/compute"

  region                = "us-east-1"
  name_prefix           = "unleash-us-east-1"
  cognito_user_pool_id  = module.auth.user_pool_id
  cognito_client_id     = module.auth.client_id
  candidate_email       = var.test_user_email
  github_repo           = var.github_repo
  sns_topic_arn         = var.sns_topic_arn

  # IAM role ARNs injected from the IAM module
  lambda_exec_role_arn  = module.iam_us_east_1.lambda_exec_role_arn
  ecs_task_exec_role_arn = module.iam_us_east_1.ecs_task_exec_role_arn
  ecs_task_role_arn     = module.iam_us_east_1.ecs_task_role_arn

  providers = {
    aws = aws.us_east_1
  }
}

# ── Compute stack: eu-west-1 ──────────────────────────────────────────────────
module "compute_eu_west_1" {
  source = "./modules/compute"

  region                = "eu-west-1"
  name_prefix           = "unleash-eu-west-1"
  cognito_user_pool_id  = module.auth.user_pool_id
  cognito_client_id     = module.auth.client_id
  candidate_email       = var.test_user_email
  github_repo           = var.github_repo
  sns_topic_arn         = var.sns_topic_arn

  lambda_exec_role_arn   = module.iam_eu_west_1.lambda_exec_role_arn
  ecs_task_exec_role_arn = module.iam_eu_west_1.ecs_task_exec_role_arn
  ecs_task_role_arn      = module.iam_eu_west_1.ecs_task_role_arn

  providers = {
    aws = aws.eu_west_1
  }
}
