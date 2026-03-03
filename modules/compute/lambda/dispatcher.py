import json
import os
import boto3

ecs = boto3.client("ecs")

ECS_CLUSTER         = os.environ["ECS_CLUSTER"]
TASK_DEFINITION_ARN = os.environ["TASK_DEFINITION_ARN"]
SUBNET_ID           = os.environ["SUBNET_ID"]
SECURITY_GROUP_ID   = os.environ["SECURITY_GROUP_ID"]
REGION              = os.environ["REGION"]


def handler(event, context):
    response = ecs.run_task(
        cluster        = ECS_CLUSTER,
        taskDefinition = TASK_DEFINITION_ARN,
        launchType     = "FARGATE",
        networkConfiguration={
            "awsvpcConfiguration": {
                "subnets":        [SUBNET_ID],
                "securityGroups": [SECURITY_GROUP_ID],
                "assignPublicIp": "ENABLED",  # required – public subnet, no NAT
            }
        },
        count = 1,
    )

    tasks   = response.get("tasks", [])
    task_id = tasks[0]["taskArn"].split("/")[-1] if tasks else "unknown"

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({
            "message": "ECS task dispatched",
            "region":  REGION,
            "task_id": task_id,
        }),
    }
