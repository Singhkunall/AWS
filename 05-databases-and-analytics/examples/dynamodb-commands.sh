#!/usr/bin/env bash
# ==============================================================================
# DynamoDB CLI Examples: Create Table, Put Item, Query, Scan, Delete Table
# ==============================================================================
set -euo pipefail

TABLE_NAME="OrdersZeroToHero"
REGION="ap-south-1"

echo "1. Creating DynamoDB table (On-Demand billing)..."
aws dynamodb create-table \
  --table-name "$TABLE_NAME" \
  --attribute-definitions \
    AttributeName=PK,AttributeType=S \
    AttributeName=SK,AttributeType=S \
  --key-schema \
    AttributeName=PK,KeyType=HASH \
    AttributeName=SK,KeyType=RANGE \
  --billing-mode PAY_PER_REQUEST \
  --region "$REGION"

aws dynamodb wait table-exists --table-name "$TABLE_NAME" --region "$REGION"

echo "2. Inserting sample items..."
aws dynamodb put-item \
  --table-name "$TABLE_NAME" \
  --item '{
    "PK": {"S": "USER#101"},
    "SK": {"S": "ORDER#2026-12-01#001"},
    "Amount": {"N": "49.99"},
    "Status": {"S": "SHIPPED"}
  }' \
  --region "$REGION"

echo "3. Querying by Partition Key (fast, never use Scan in prod!)..."
aws dynamodb query \
  --table-name "$TABLE_NAME" \
  --key-condition-expression "PK = :pk AND begins_with(SK, :prefix)" \
  --expression-attribute-values '{
    ":pk": {"S": "USER#101"},
    ":prefix": {"S": "ORDER#"}
  }' \
  --region "$REGION"

echo "4. Cleaning up table..."
aws dynamodb delete-table --table-name "$TABLE_NAME" --region "$REGION"
