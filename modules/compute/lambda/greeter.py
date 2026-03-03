import json
import os
import uuid
import boto3
from datetime import datetime, timezone

dynamodb = boto3.resource("dynamodb")
sns = boto3.client("sns", region_name="us-east-1")

TABLE_NAME      = os.environ["DYNAMODB_TABLE"]
SNS_TOPIC_ARN   = os.environ["SNS_TOPIC_ARN"]
CANDIDATE_EMAIL = os.environ["CANDIDATE_EMAIL"]
GITHUB_REPO     = os.environ["GITHUB_REPO"]
REGION          = os.environ["REGION"]


def handler(event, context):
    # 1. Write greeting record to regional DynamoDB table
    table = dynamodb.Table(TABLE_NAME)
    record_id = str(uuid.uuid4())
    table.put_item(Item={
        "id":        record_id,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "region":    REGION,
        "message":   "Hello from the Greeter Lambda!",
    })

    # 2. Publish verification payload to Unleash Live SNS topic
    payload = {
        "email":  CANDIDATE_EMAIL,
        "source": "Lambda",
        "region": REGION,
        "repo":   GITHUB_REPO,
    }
    sns.publish(
        TopicArn=SNS_TOPIC_ARN,
        Message=json.dumps(payload),
    )

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({
            "message": "Greetings!",
            "region":  REGION,
            "id":      record_id,
        }),
    }
