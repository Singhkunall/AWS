output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "artifact_bucket_name" {
  description = "Name of the encrypted S3 bucket"
  value       = aws_s3_bucket.artifacts.id
}
