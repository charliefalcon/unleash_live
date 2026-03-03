variable "region" {
  description = "AWS region this IAM stack belongs to (used for tagging and log resource ARN scoping)"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for all IAM resource names, e.g. unleash-us-east-1"
  type        = string
}

variable "sns_topic_arn" {
  description = "ARN of the Unleash Live verification SNS topic"
  type        = string
}

variable "dynamodb_table_arn" {
  description = "ARN of the regional GreetingLogs DynamoDB table"
  type        = string
}

variable "project" {
  description = "Project tag value"
  type        = string
  default     = "unleash-live-assessment"
}
