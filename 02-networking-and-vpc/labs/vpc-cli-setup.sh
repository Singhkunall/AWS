#!/usr/bin/env bash
# ==============================================================================
# Lab: Create a 2-AZ Production-Style VPC via AWS CLI
# Note: This script creates free VPC resources (no NAT Gateway = $0 cost).
# Always run the cleanup commands at the bottom if you test other paid resources.
# ==============================================================================
set -euo pipefail

REGION="ap-south-1"
VPC_CIDR="10.0.0.0/16"

echo "1. Creating VPC..."
VPC_ID=$(aws ec2 create-vpc \
  --cidr-block "$VPC_CIDR" \
  --region "$REGION" \
  --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=aws-zero-to-hero-vpc}]' \
  --query 'Vpc.VpcId' --output text)

# Enable DNS hostnames (needed for RDS, EFS, Interface Endpoints)
aws ec2 modify-vpc-attribute --vpc-id "$VPC_ID" --enable-dns-support '{"Value":true}' --region "$REGION"
aws ec2 modify-vpc-attribute --vpc-id "$VPC_ID" --enable-dns-hostnames '{"Value":true}' --region "$REGION"
echo "VPC Created: $VPC_ID"

echo "2. Creating Public & Private Subnets across 2 AZs..."
PUB_SUB_A=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.1.0/24 --availability-zone "${REGION}a" \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=public-subnet-a}]' --region "$REGION" --query 'Subnet.SubnetId' --output text)

PUB_SUB_B=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.2.0/24 --availability-zone "${REGION}b" \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=public-subnet-b}]' --region "$REGION" --query 'Subnet.SubnetId' --output text)

PRIV_SUB_A=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.11.0/24 --availability-zone "${REGION}a" \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=private-subnet-a}]' --region "$REGION" --query 'Subnet.SubnetId' --output text)

PRIV_SUB_B=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block 10.0.12.0/24 --availability-zone "${REGION}b" \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=private-subnet-b}]' --region "$REGION" --query 'Subnet.SubnetId' --output text)

echo "3. Creating & Attaching Internet Gateway..."
IGW_ID=$(aws ec2 create-internet-gateway \
  --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=hero-igw}]' \
  --region "$REGION" --query 'InternetGateway.InternetGatewayId' --output text)
aws ec2 attach-internet-gateway --vpc-id "$VPC_ID" --internet-gateway-id "$IGW_ID" --region "$REGION"

echo "4. Creating Public Route Table & Associating Public Subnets..."
PUB_RTB=$(aws ec2 create-route-table --vpc-id "$VPC_ID" \
  --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=public-rtb}]' \
  --region "$REGION" --query 'RouteTable.RouteTableId' --output text)

aws ec2 create-route --route-table-id "$PUB_RTB" --destination-cidr-block 0.0.0.0/0 --gateway-id "$IGW_ID" --region "$REGION"
aws ec2 associate-route-table --route-table-id "$PUB_RTB" --subnet-id "$PUB_SUB_A" --region "$REGION"
aws ec2 associate-route-table --route-table-id "$PUB_RTB" --subnet-id "$PUB_SUB_B" --region "$REGION"

# Auto-assign public IPv4 on public subnets
aws ec2 modify-subnet-attribute --subnet-id "$PUB_SUB_A" --map-public-ip-on-launch --region "$REGION"
aws ec2 modify-subnet-attribute --subnet-id "$PUB_SUB_B" --map-public-ip-on-launch --region "$REGION"

echo "5. Creating Private Route Table..."
PRIV_RTB=$(aws ec2 create-route-table --vpc-id "$VPC_ID" \
  --tag-specifications 'ResourceType=route-table,Tags=[{Key=Name,Value=private-rtb}]' \
  --region "$REGION" --query 'RouteTable.RouteTableId' --output text)
aws ec2 associate-route-table --route-table-id "$PRIV_RTB" --subnet-id "$PRIV_SUB_A" --region "$REGION"
aws ec2 associate-route-table --route-table-id "$PRIV_RTB" --subnet-id "$PRIV_SUB_B" --region "$REGION"

echo "Done! Created VPC=$VPC_ID IGW=$IGW_ID"
echo "Public Subnets: $PUB_SUB_A, $PUB_SUB_B"
echo "Private Subnets: $PRIV_SUB_A, $PRIV_SUB_B"
