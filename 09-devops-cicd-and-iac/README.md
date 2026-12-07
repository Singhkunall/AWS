# 09 — DevOps, CI/CD & Infrastructure as Code (IaC)

Never click through the AWS Console for production environments! Define every resource in version-controlled code and deploy via automated pipelines.

---

## 1. IaC Comparison: CloudFormation vs CDK vs Terraform

| Feature | AWS CloudFormation | AWS CDK | Terraform (HashiCorp) |
| :--- | :--- | :--- | :--- |
| **Language** | YAML / JSON | TypeScript, Python, Java, Go, C# | HCL (HashiCorp Config Language) |
| **Cloud Support** | AWS only | AWS only (compiles to CloudFormation) | **Multi-cloud** (AWS, GCP, Azure, Cloudflare, GitHub) |
| **State Management** | Managed automatically inside AWS Stacks | Managed via CloudFormation | State file (`terraform.tfstate` stored in **S3 + DynamoDB lock**) |
| **Change Preview** | Change Sets | `cdk diff` | `terraform plan` |
| **Best For** | AWS-native teams, StackSets across Org | App developers who love real programming languages | Platform/DevOps teams, multi-cloud & industry standard |

---

## 2. AWS CloudFormation Essentials

- **Template Sections**: `AWSTemplateFormatVersion`, `Parameters`, `Mappings`, `Conditions`, `Resources` *(only required section)*, `Outputs`.
- **Intrinsic Functions**: `!Ref`, `!GetAtt`, `!Sub`, `!Join`, `!If`, `!ImportValue`.
- **StackSets**: Deploy one CloudFormation template across **multiple AWS accounts and regions** in one operation.
- **Drift Detection**: Detect if someone manually edited resources in the AWS Console outside CloudFormation.

See starter template: [cloudformation/s3-and-vpc.yaml](cloudformation/s3-and-vpc.yaml).

---

## 3. Terraform on AWS Best Practices

1. Store remote state in **encrypted S3** with versioning enabled (and DynamoDB state locking or S3 native lockfile `use_lockfile = true`).
2. Never hardcode AWS credentials in `.tf` files — use `aws sso login`, IAM roles, or GitHub OIDC.
3. Organize into reusable **modules** (`modules/vpc`, `modules/eks`, `envs/dev`, `envs/prod`).
4. Always run `terraform fmt`, `terraform validate`, and `terraform plan` before `terraform apply`.

See working Terraform starter in [terraform/](terraform/):
- [main.tf](terraform/main.tf)
- [variables.tf](terraform/variables.tf)
- [outputs.tf](terraform/outputs.tf)

---

## 4. CI/CD on AWS

### AWS Native Pipeline
- **CodeBuild**: Serverless build/test runner (`buildspec.yml`) — runs Docker builds, unit tests, Terraform plans.
- **CodeDeploy**: Automated deployments to EC2, ASG, ECS, and Lambda supporting:
  - **In-place** (Rolling)
  - **Blue/Green** (spin up new fleet, switch ALB target group traffic, instant rollback)
  - **Canary / Linear** (shift 10% traffic for 5 mins, then 100%)
- **CodePipeline**: Orchestrates `Source (GitHub/CodeConnections) -> Build (CodeBuild) -> Deploy (CodeDeploy/CloudFormation)`.

### Modern GitHub Actions -> AWS via OIDC (Zero Static Keys!)

Instead of pasting `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` into GitHub Secrets:
1. Create an **IAM OIDC Identity Provider** (`token.actions.githubusercontent.com`) in AWS.
2. Create an **IAM Role** trusting only your specific GitHub repo & branch (`repo:Singhkunall/AWS:ref:refs/heads/main`).
3. GitHub Actions uses `aws-actions/configure-aws-credentials@v4` to receive short-lived STS tokens automatically.

See ready-to-use workflow: [github-actions/aws-oidc-deploy.yml](github-actions/aws-oidc-deploy.yml).
