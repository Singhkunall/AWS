# 09 — DevOps, CI/CD & Infrastructure as Code (IaC)

Never click through the AWS Console for production environments! Define every resource in version-controlled code and deploy via automated pipelines.

---

## 1. IaC Comparison: CloudFormation vs CDK vs Terraform

| Feature | AWS CloudFormation | AWS CDK | Terraform (HashiCorp) |
| :--- | :--- | :--- | :--- |
| **Language** | YAML / JSON | TypeScript, Python, Java, Go, C# | HCL (HashiCorp Config Language) |
| **Cloud Support** | AWS only | AWS only (compiles to CloudFormation) | **Multi-cloud** (AWS, GCP, Azure, Cloudflare, GitHub) |
| **State Management** | Managed automatically inside AWS Stacks | Managed via CloudFormation | State file (`terraform.tfstate` stored in **S3**) |
| **Change Preview** | Change Sets | `cdk diff` | `terraform plan` |

---

## 2. Get Started in AWS CloudFormation (Step-by-Step)

**CloudFormation** turns a YAML/JSON blueprint into live AWS resources (**a Stack**) and lets you update or delete everything cleanly in one click.

- **Template Sections**: `AWSTemplateFormatVersion`, `Parameters`, `Mappings`, `Conditions`, `Resources` *(only required section)*, `Outputs`.
- **Intrinsic Functions**: `!Ref`, `!GetAtt`, `!Sub`, `!Select`, `!GetAZs`.
- **StackSets**: Deploy one template across multiple AWS accounts and regions at once.
- **Drift Detection**: Detect if someone manually edited resources in the AWS Console outside CloudFormation.

### Hands-On: Deploy Your First CloudFormation Stack
Using [cloudformation/s3-and-vpc.yaml](cloudformation/s3-and-vpc.yaml):

```bash
# 1. Validate template syntax
aws cloudformation validate-template \
  --template-body file://09-devops-cicd-and-iac/cloudformation/s3-and-vpc.yaml

# 2. Deploy the Stack (creates VPC + Subnet + IGW + Encrypted S3 Bucket)
aws cloudformation deploy \
  --template-file 09-devops-cicd-and-iac/cloudformation/s3-and-vpc.yaml \
  --stack-name hero-starter-stack \
  --parameter-overrides EnvironmentName=dev

# 3. View Outputs
aws cloudformation describe-stacks \
  --stack-name hero-starter-stack \
  --query "Stacks[0].Outputs" --output table

# 4. Cleanup (deletes ALL resources created by the stack!)
aws cloudformation delete-stack --stack-name hero-starter-stack
```

*(Console alternative: **CloudFormation -> Create stack -> Upload a template file** -> pick `s3-and-vpc.yaml` -> Next -> Submit.)*

---

## 3. Terraform on AWS Best Practices

1. Store remote state in **encrypted S3** with versioning enabled.
2. Never hardcode AWS credentials in `.tf` files — use `aws sso login`, IAM roles, or GitHub OIDC.
3. Always run `terraform fmt`, `terraform validate`, and `terraform plan` before `terraform apply`.

See working Terraform starter in [terraform/](terraform/):
- [main.tf](terraform/main.tf)
- [variables.tf](terraform/variables.tf)
- [outputs.tf](terraform/outputs.tf)

---

## 4. CI/CD on AWS (CodePipeline, CodeBuild, CodeDeploy, GitHub OIDC)

- **Complete AWS DevOps & CodePipeline Architecture + Demo**: See [codepipeline-demo.md](codepipeline-demo.md) (includes `CodeCommit` vs GitHub, `CodeBuild`, `CodeDeploy`, `buildspec.yml`, and `appspec.yml`).
- **Modern GitHub Actions -> AWS via OIDC (Zero Static Keys)**: See [github-actions/aws-oidc-deploy.yml](github-actions/aws-oidc-deploy.yml).
