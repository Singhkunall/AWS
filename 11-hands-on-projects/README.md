# 11 — Hands-On AWS Portfolio Projects (Beginner -> Hero)

Build these 5 projects in order and document them in your GitHub/resume. Always run the teardown steps after testing to stay inside the Free Tier!

---

## Project 1: Secure Global Static Website (Beginner)
**Services**: `S3`, `CloudFront`, `OAC`, `ACM`, `Route 53` (optional custom domain)
- **Goal**: Host a fast, HTTPS-only portfolio website with **zero public S3 bucket permissions**.
- **Steps**:
  1. Create a private S3 bucket (`Block all public access = ON`) and upload `index.html`.
  2. Create a CloudFront Distribution pointing to the S3 bucket using **Origin Access Control (OAC)**.
  3. Copy the auto-generated S3 Bucket Policy allowing only `cloudfront.amazonaws.com` (scoped to your Distribution ARN).
  4. Configure Default Root Object = `index.html`, enforce `Redirect HTTP to HTTPS`.
- **Teardown**: Disable & delete CloudFront distribution, empty & delete S3 bucket.

---

## Project 2: Highly Available 3-Tier Web App (Intermediate)
**Services**: `VPC`, `ALB`, `EC2 Launch Template`, `Auto Scaling Group`, `SSM Session Manager`, `RDS Multi-AZ`
- **Goal**: Build a fault-tolerant architecture across 2 Availability Zones where app servers live in private subnets.
- **Steps**:
  1. Deploy a 2-AZ VPC using [02-networking-and-vpc/labs/vpc-cli-setup.sh](../02-networking-and-vpc/labs/vpc-cli-setup.sh).
  2. Create `ALB-SG` (port 80/443 from `0.0.0.0/0`), `App-SG` (port 80 from `ALB-SG` only), `DB-SG` (port 5432 from `App-SG` only).
  3. Attach `AmazonSSMManagedInstanceCore` role to EC2 Launch Template with [ec2-userdata-nginx.sh](../03-compute-ec2-elb-asg/examples/ec2-userdata-nginx.sh).
  4. Create an ASG (Min 2, Desired 2, Max 4) across Private Subnets attached to the ALB Target Group.
  5. Test resilience by terminating 1 EC2 instance -> verify ALB routes seamlessly and ASG replaces it!
- **Teardown**: Delete ASG, ALB, Target Group, RDS instance, NAT Gateways (if created), EIPs, and VPC.

---

## Project 3: Serverless Notes REST API (Intermediate -> Advanced)
**Services**: `API Gateway (HTTP API)`, `AWS Lambda (Python)`, `DynamoDB`, `AWS SAM`
- **Goal**: Deploy a 100% serverless CRUD API that costs `$0` when idle.
- **Starter Code Included**: See [project-03-serverless-api/](project-03-serverless-api/) (`app.py` + `template.yaml`).
- **Deploy with AWS SAM**:
  ```bash
  cd 11-hands-on-projects/project-03-serverless-api
  sam build
  sam deploy --guided
  ```
- **Test**:
  ```bash
  curl -X POST https://<api-id>.execute-api.<region>.amazonaws.com/notes \
    -H "Content-Type: application/json" \
    -d '{"title":"Study VPC","content":"Review Security Groups vs NACLs"}'
  curl https://<api-id>.execute-api.<region>.amazonaws.com/notes
  ```
- **Teardown**: `sam delete`

---

## Project 4: Containerized Microservice with Zero-Key CI/CD (Advanced)
**Services**: `Docker`, `Amazon ECR`, `ECS Fargate`, `ALB`, `CloudWatch Logs`, `GitHub Actions OIDC`
- **Goal**: Containerize a web app, push to private ECR on `git push main`, and trigger rolling zero-downtime deployment to ECS Fargate.
- **Steps**:
  1. Create an ECR repository (`aws ecr create-repository --repository-name hero-app`).
  2. Configure GitHub OIDC IAM Role (see [aws-oidc-deploy.yml](../09-devops-cicd-and-iac/github-actions/aws-oidc-deploy.yml)).
  3. Create an ECS Cluster + Fargate Task Definition + ECS Service behind an ALB.
  4. In GitHub Actions: build Docker image -> push to ECR -> update ECS service (`aws ecs update-service --force-new-deployment`).
- **Teardown**: Scale ECS service to `0`, delete service/cluster, delete ALB, delete ECR images/repo.

---

## Project 5: Production Infrastructure as Code with Terraform (Hero)
**Services**: `Terraform`, `S3 Remote State`, `VPC`, `IAM`, `KMS`, `CloudWatch`
- **Goal**: Manage multi-environment AWS infrastructure (`dev` and `prod`) declaratively with drift detection and peer-reviewed `terraform plan` output in PRs.
- **Starter Code Included**: [09-devops-cicd-and-iac/terraform/](../09-devops-cicd-and-iac/terraform/).
- **Steps**:
  1. Bootstrap an encrypted S3 bucket for remote Terraform state.
  2. Extend [main.tf](../09-devops-cicd-and-iac/terraform/main.tf) with an `aws_s3_bucket` backend block and modularize VPC + Compute.
  3. Run `terraform plan` and `terraform apply`.
- **Teardown**: `terraform destroy`
