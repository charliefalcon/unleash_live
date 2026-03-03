output "lambda_exec_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.lambda_exec.arn
}

output "lambda_exec_role_name" {
  description = "Name of the Lambda execution role"
  value       = aws_iam_role.lambda_exec.name
}

output "ecs_task_exec_role_arn" {
  description = "ARN of the ECS task execution role (used by ECS control plane)"
  value       = aws_iam_role.ecs_task_exec.arn
}

output "ecs_task_exec_role_name" {
  description = "Name of the ECS task execution role"
  value       = aws_iam_role.ecs_task_exec.name
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task role (assumed by the running container)"
  value       = aws_iam_role.ecs_task_role.arn
}

output "ecs_task_role_name" {
  description = "Name of the ECS task role"
  value       = aws_iam_role.ecs_task_role.name
}
