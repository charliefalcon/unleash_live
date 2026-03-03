#!/usr/bin/env python3
"""
Unleash Live Assessment – Automated Test Script
Authenticates with Cognito, concurrently calls /greet and /dispatch
in both regions, asserts region matches, and prints latency.

Usage:
    pip install boto3 requests
    python scripts/test_deployment.py \
        --user-pool-id  us-east-1_XXXXXXXX \
        --client-id     YYYYYYYYYYYYYYYY \
        --username      your@email.com \
        --password      'YourPass1!' \
        --api-us        https://XXXXX.execute-api.us-east-1.amazonaws.com \
        --api-eu        https://YYYYY.execute-api.eu-west-1.amazonaws.com
"""

import argparse
import json
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

import boto3
import requests


def get_jwt(user_pool_id: str, client_id: str, username: str, password: str) -> str:
    region = user_pool_id.split("_")[0]
    client = boto3.client("cognito-idp", region_name=region)
    print(f"[Auth] Authenticating '{username}' against pool '{user_pool_id}' …")
    response = client.initiate_auth(
        AuthFlow="USER_PASSWORD_AUTH",
        AuthParameters={"USERNAME": username, "PASSWORD": password},
        ClientId=client_id,
    )
    token = response["AuthenticationResult"]["IdToken"]
    print(f"[Auth] ✓ JWT obtained (first 40 chars): {token[:40]}…\n")
    return token


def call_endpoint(label: str, method: str, url: str, token: str) -> dict:
    headers = {"Authorization": token, "Content-Type": "application/json"}
    t_start = time.perf_counter()
    try:
        resp = requests.get(url, headers=headers, timeout=30) \
               if method.upper() == "GET" \
               else requests.post(url, headers=headers, timeout=30)
        latency_ms = (time.perf_counter() - t_start) * 1000
        body = resp.json() if "application/json" in resp.headers.get("Content-Type", "") else resp.text
        return {"label": label, "url": url, "status": resp.status_code,
                "latency_ms": round(latency_ms, 1), "body": body}
    except Exception as exc:
        latency_ms = (time.perf_counter() - t_start) * 1000
        return {"label": label, "url": url, "status": None,
                "latency_ms": round(latency_ms, 1), "error": str(exc)}


def assert_region(result: dict, expected_region: str) -> bool:
    body = result.get("body", {})
    actual = body.get("region", "") if isinstance(body, dict) else str(body)
    if actual == expected_region:
        print(f"  ✓ Region assertion passed: '{actual}' == '{expected_region}'")
        return True
    print(f"  ✗ Region mismatch: expected '{expected_region}', got '{actual}'")
    return False


def main() -> None:
    parser = argparse.ArgumentParser(description="Unleash Live deployment tester")
    parser.add_argument("--user-pool-id", required=True)
    parser.add_argument("--client-id",    required=True)
    parser.add_argument("--username",     required=True)
    parser.add_argument("--password",     required=True)
    parser.add_argument("--api-us",       required=True)
    parser.add_argument("--api-eu",       required=True)
    args = parser.parse_args()

    token = get_jwt(args.user_pool_id, args.client_id, args.username, args.password)

    tasks = [
        ("Greet    us-east-1", "GET",  f"{args.api_us}/greet",    "us-east-1"),
        ("Greet    eu-west-1", "GET",  f"{args.api_eu}/greet",    "eu-west-1"),
        ("Dispatch us-east-1", "POST", f"{args.api_us}/dispatch", "us-east-1"),
        ("Dispatch eu-west-1", "POST", f"{args.api_eu}/dispatch", "eu-west-1"),
    ]

    all_passed  = True
    futures_map = {}

    print("=" * 65)
    print("Firing 4 concurrent requests …")
    print("=" * 65)

    with ThreadPoolExecutor(max_workers=4) as executor:
        for label, method, url, expected in tasks:
            f = executor.submit(call_endpoint, label, method, url, token)
            futures_map[f] = expected

        for future in as_completed(futures_map):
            result = future.result()
            expected = futures_map[future]
            print(f"\n[{result['label']}]")
            print(f"  URL:     {result['url']}")
            print(f"  Status:  {result.get('status')}")
            print(f"  Latency: {result['latency_ms']} ms")
            if result.get("error"):
                print(f"  Error:   {result['error']}")
                all_passed = False
            else:
                print(f"  Body:    {json.dumps(result['body'], indent=2)}")
                if result["status"] == 200:
                    all_passed = assert_region(result, expected) and all_passed
                else:
                    print(f"  ✗ Non-200 status")
                    all_passed = False

    print("\n" + "=" * 65)
    print("✅  All assertions passed!" if all_passed else "❌  One or more assertions FAILED.")
    if not all_passed:
        sys.exit(1)


if __name__ == "__main__":
    main()
