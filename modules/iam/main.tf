# ── Lambda Execution Role ─────────────────────────────────────────────────────
# Used by both Greeter and Dispatcher Lambda functions.
# Grants: CloudWatch Logs, DynamoDB PutItem, SNS Publish, ECS RunTask.

resource "aws_iam_role" "lambda_exec" {
  name        = "${var.name_prefix}-lambda-exec"
  description = "Execution role for Greeter and Dispatcher Lambda functions"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "LambdaAssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = { Project = var.project, Region = var.region }
}

resource "aws_iam_role_policy" "lambda_logs" {
  name = "${var.name_prefix}-lambda-logs"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowCloudWatchLogs"
      Effect   = "Allow"
      Action   = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
      Resource = "arn:aws:logs:${var.region}:*:*"
    }]
  })
}

resource "aws_iam_role_policy" "lambda_dynamodb" {
  name = "${var.name_prefix}-lambda-dynamodb"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowDynamoDBPutItem"
      Effect   = "Allow"
      Action   = ["dynamodb:PutItem"]
      Resource = var.dynamodb_table_arn
    }]
  })
}

resource "aws_iam_role_policy" "lambda_sns" {
  name = "${var.name_prefix}-lambda-sns"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowSNSPublish"
      Effect   = "Allow"
      Action   = ["sns:Publish"]
      Resource = var.sns_topic_arn
    }]
  })
}

resource "aws_iam_role_policy" "lambda_ecs" {
  name = "${var.name_prefix}-lambda-ecs"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowECSRunTask"
        Effect = "Allow"
        Action = ["ecs:RunTask"]
        Resource = "*"
      },
      {
        Sid    = "AllowPassRoleToECS"
        Effect = "Allow"
        Action = ["iam:PassRole"]
        # Scoped to only the ECS roles in this region/account, not all roles
        Resource = [
          aws_iam_role.ecs_task_exec.arn,
          aws_iam_role.ecs_task_role.arn,
        ]
      }
    ]
  })
}

# ── ECS Task Execution Role ───────────────────────────────────────────────────
# Used by the ECS control plane to pull images and ship logs.
# AWS-managed policy covers everything needed here.

resource "aws_iam_role" "ecs_task_exec" {
  name        = "${var.name_prefix}-ecs-exec"
  description = "ECS task execution role – image pull and CloudWatch logging"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "ECSAssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = { Project = var.project, Region = var.region }
}

resource "aws_iam_role_policy_attachment" "ecs_task_exec_managed" {
  role       = aws_iam_role.ecs_task_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ── ECS Task Role ─────────────────────────────────────────────────────────────
# Assumed by the running container itself.
# Only permission needed: publish the verification payload to SNS.

resource "aws_iam_role" "ecs_task_role" {
  name        = "${var.name_prefix}-ecs-task-role"
  description = "Runtime role for the Fargate dispatcher container"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "ECSTaskAssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = { Project = var.project, Region = var.region }
}

resource "aws_iam_role_policy" "ecs_task_sns" {
  name = "${var.name_prefix}-ecs-task-sns"
  role = aws_iam_role.ecs_task_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowSNSPublishFromContainer"
      Effect   = "Allow"
      Action   = ["sns:Publish"]
      Resource = var.sns_topic_arn
    }]
  })
}
