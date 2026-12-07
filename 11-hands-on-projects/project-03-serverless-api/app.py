"""
Project 03: Serverless Notes CRUD API (AWS Lambda + DynamoDB)
Supports:
  - POST /notes       -> Create a note
  - GET /notes        -> List notes
  - GET /notes/{id}   -> Get a single note
  - DELETE /notes/{id}-> Delete a note
"""

import json
import os
import uuid
from datetime import datetime, timezone
import boto3

TABLE_NAME = os.environ["NOTES_TABLE"]
dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(TABLE_NAME)


def _response(status_code: int, body: dict | list) -> dict:
    return {
        "statusCode": status_code,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }


def lambda_handler(event: dict, context) -> dict:
    route_key = event.get("routeKey", "")
    path_params = event.get("pathParameters") or {}

    if route_key == "POST /notes":
        payload = json.loads(event.get("body") or "{}")
        if not payload.get("title"):
            return _response(400, {"error": "Field 'title' is required"})

        item = {
            "noteId": str(uuid.uuid4()),
            "title": payload["title"],
            "content": payload.get("content", ""),
            "createdAt": datetime.now(timezone.utc).isoformat(),
        }
        table.put_item(Item=item)
        return _response(201, item)

    if route_key == "GET /notes":
        result = table.scan(Limit=50)
        return _response(200, {"notes": result.get("Items", [])})

    if route_key == "GET /notes/{id}":
        note_id = path_params.get("id")
        result = table.get_item(Key={"noteId": note_id})
        item = result.get("Item")
        if not item:
            return _response(404, {"error": "Note not found"})
        return _response(200, item)

    if route_key == "DELETE /notes/{id}":
        note_id = path_params.get("id")
        table.delete_item(Key={"noteId": note_id})
        return _response(200, {"deleted": note_id})

    return _response(400, {"error": f"Unsupported route: {route_key}"})
