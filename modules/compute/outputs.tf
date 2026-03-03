output "api_url" {
  description = "API Gateway HTTP stage invoke URL"
  value       = aws_apigatewayv2_stage.default.invoke_url
}

output "dynamodb_table_name" {
  description = "Name of the regional GreetingLogs table"
  value       = aws_dynamodb_table.greeting_logs.name
}

output "dynamodb_table_arn" {
  description = "ARN of the regional GreetingLogs table (consumed by the iam module)"
  value       = aws_dynamodb_table.greeting_logs.arn
}

output "ecs_cluster_arn" {
  description = "ARN of the regional ECS cluster"
  value       = aws_ecs_cluster.main.arn
}
