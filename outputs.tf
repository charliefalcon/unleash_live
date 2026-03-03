output "cognito_user_pool_id" {
  description = "Cognito User Pool ID (us-east-1)"
  value       = module.auth.user_pool_id
}

output "cognito_client_id" {
  description = "Cognito App Client ID"
  value       = module.auth.client_id
}

output "api_url_us_east_1" {
  description = "API Gateway invoke URL – us-east-1"
  value       = module.compute_us_east_1.api_url
}

output "api_url_eu_west_1" {
  description = "API Gateway invoke URL – eu-west-1"
  value       = module.compute_eu_west_1.api_url
}

output "lambda_exec_role_arn_us" {
  description = "Lambda execution role ARN – us-east-1"
  value       = module.iam_us_east_1.lambda_exec_role_arn
}

output "lambda_exec_role_arn_eu" {
  description = "Lambda execution role ARN – eu-west-1"
  value       = module.iam_eu_west_1.lambda_exec_role_arn
}
