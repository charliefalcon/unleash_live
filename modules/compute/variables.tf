variable "region" {
  description = "AWS region this compute stack is deployed to"
  type        = string
}

variable "name_prefix" {
  description = "Consistent name prefix for all resources, e.g. unleash-us-east-1"
  type        = string
}

variable "cognito_user_pool_id" {
  description = "ID of the Cognito User Pool (always in us-east-1)"
  type        = string
}

variable "cognito_client_id" {
  description = "Cognito App Client ID"
  type        = string
}

variable "candidate_email" {
  description = "Candidate email embedded in SNS verification payloads"
  type        = string
}

variable "github_repo" {
  description = "GitHub repo URL embedded in SNS verification payloads"
  type        = string
}

variable "sns_topic_arn" {
  description = "Unleash Live verification SNS Topic ARN"
  type        = string
}

variable "project" {
  description = "Project tag value"
  type        = string
  default     = "unleash-live-assessment"
}

# ── IAM role ARNs (injected from the iam module) ──────────────────────────────
variable "lambda_exec_role_arn" {
  description = "ARN of the Lambda execution role (from iam module)"
  type        = string
}

variable "ecs_task_exec_role_arn" {
  description = "ARN of the ECS task execution role (from iam module)"
  type        = string
}

variable "ecs_task_role_arn" {
  description = "ARN of the ECS task role assumed by the running container (from iam module)"
  type        = string
}
