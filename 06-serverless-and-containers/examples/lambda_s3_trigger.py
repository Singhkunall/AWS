"""
Sample AWS Lambda function triggered by an Amazon S3 ObjectCreated event.
Demonstrates structured logging, reading S3 metadata with boto3, and error handling.
"""

import json
import logging
import urllib.parse
import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3_client = boto3.client("s3")


def lambda_handler(event: dict, context) -> dict:
    """Process S3 upload events and inspect uploaded object metadata."""
    processed = []

    for record in event.get("Records", []):
        bucket = record["s3"]["bucket"]["name"]
        key = urllib.parse.unquote_plus(record["s3"]["object"]["key"], encoding="utf-8")

        try:
            response = s3_client.head_object(Bucket=bucket, Key=key)
            size_bytes = response.get("ContentLength", 0)
            content_type = response.get("ContentType", "unknown")

            logger.info(
                json.dumps(
                    {
                        "message": "Processed S3 object",
                        "bucket": bucket,
                        "key": key,
                        "size_bytes": size_bytes,
                        "content_type": content_type,
                        "request_id": getattr(context, "aws_request_id", "local"),
                    }
                )
            )
            processed.append({"bucket": bucket, "key": key, "size_bytes": size_bytes})
        except Exception as exc:
            logger.error("Failed reading %s/%s: %s", bucket, key, str(exc))
            raise

    return {
        "statusCode": 200,
        "body": json.dumps({"processed_count": len(processed), "items": processed}),
    }
