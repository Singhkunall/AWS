# AWS CLI v2 Cheat Sheet

## Profile & Identity
```bash
aws configure --profile dev
aws sso login --profile prod
aws sts get-caller-identity --profile dev
export AWS_PROFILE=dev
export AWS_REGION=ap-south-1
```

## Amazon S3
```bash
aws s3 ls
aws s3 mb s3://my-unique-bucket-123
aws s3 cp ./file.txt s3://my-unique-bucket-123/
aws s3 sync ./dist s3://my-unique-bucket-123/ --delete
aws s3 presign s3://my-unique-bucket-123/file.txt --expires-in 300
aws s3 rb s3://my-unique-bucket-123 --force
```

## Amazon EC2 & VPC
```bash
# List running instances with Name tag & Private/Public IP (JMESPath query)
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --query "Reservations[].Instances[].[InstanceId,InstanceType,PrivateIpAddress,PublicIpAddress,Tags[?Key=='Name'].Value|[0]]" \
  --output table

# Start / Stop / Terminate
aws ec2 start-instances --instance-ids i-0123456789abcdef0
aws ec2 stop-instances --instance-ids i-0123456789abcdef0
aws ec2 terminate-instances --instance-ids i-0123456789abcdef0

# List VPCs & Subnets
aws ec2 describe-vpcs --output table
aws ec2 describe-subnets --query "Subnets[].[SubnetId,VpcId,CidrBlock,AvailabilityZone]" --output table
```

## SSM Session Manager & Parameter Store
```bash
# Connect to private EC2 without SSH
aws ssm start-session --target i-0123456789abcdef0

# Store & read encrypted parameter
aws ssm put-parameter --name "/prod/db/pass" --value "S3cret!" --type SecureString --overwrite
aws ssm get-parameter --name "/prod/db/pass" --with-decryption --query "Parameter.Value" --output text
```

## AWS Lambda & CloudWatch Logs
```bash
aws lambda list-functions --query "Functions[].[FunctionName,Runtime,MemorySize]" --output table
aws lambda invoke --function-name my-fn --payload '{"key":"val"}' --cli-binary-format raw-in-base64-out out.json

# Tail live Lambda logs
aws logs tail /aws/lambda/my-fn --follow
```

## IAM & Security
```bash
aws iam list-users --output table
aws iam list-roles --query "Roles[].[RoleName,CreateDate]" --output table
aws cloudtrail lookup-events --max-results 10
```

## Dry Run & Debugging
- Append `--dry-run` on supported EC2 commands to test IAM permissions without creating resources.
- Append `--debug` to see full HTTP request/response headers when troubleshooting.
