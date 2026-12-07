# AWS Zero to Hero

A complete, structured, hands-on repository to master **Amazon Web Services (AWS)** from absolute cloud fundamentals (**Zero**) to production-grade Solutions Architecture, DevOps, Serverless, Security, and Infrastructure as Code (**Hero**).

---

## Learning Roadmap

```mermaid
flowchart LR
    A["00. Cloud Foundations"] --> B["01. IAM & Security Basics"]
    B --> C["02. Networking & VPC"]
    C --> D["03. Compute (EC2, ELB, ASG)"]
    D --> E["04. Storage (S3, EBS, EFS)"]
    E --> F["05. Databases & Analytics"]
    F --> G["06. Serverless & Containers"]
    G --> H["07. Monitoring & Governance"]
    H --> I["08. Advanced Security"]
    I --> J["09. DevOps, CI/CD & IaC"]
    J --> K["10. Architecture & Well-Architected"]
    K --> L["11. Hands-On Projects"]
    L --> M["12-13. Cheat Sheets, Certs & Interviews"]
```

---

## Repository Curriculum

| Module | Topic | Level | What You Will Master |
| :--- | :--- | :--- | :--- |
| **00** | [Cloud Foundations](00-cloud-foundations/README.md) | Beginner | Cloud models, AWS Global Infrastructure, Shared Responsibility, Billing Alarms & Free Tier safety |
| **01** | [IAM & Security Basics](01-iam-and-security-basics/README.md) | Beginner | Users, Groups, Roles, JSON Policies, Evaluation Logic, STS, MFA, Organizations & SCPs |
| **02** | [Networking & VPC](02-networking-and-vpc/README.md) | Beginner -> Intermediate | CIDR, Subnets, Route Tables, IGW, NAT, Security Groups vs NACLs, Peering, Transit Gateway, Route 53 |
| **03** | [Compute (EC2, ELB, ASG)](03-compute-ec2-elb-asg/README.md) | Beginner -> Intermediate | EC2 types & pricing, AMIs, User Data, IMDSv2, ALB/NLB/GWLB, Auto Scaling, SSM Session Manager |
| **04** | [Storage (S3, EBS, EFS)](04-storage-s3-ebs-efs/README.md) | Beginner -> Intermediate | S3 storage classes, lifecycle, encryption, pre-signed URLs, EBS volumes, EFS, FSx |
| **05** | [Databases & Analytics](05-databases-and-analytics/README.md) | Intermediate | RDS, Multi-AZ vs Read Replicas, Aurora, DynamoDB, ElastiCache, Redshift, Athena, Glue |
| **06** | [Serverless & Containers](06-serverless-and-containers/README.md) | Intermediate -> Advanced | Lambda, API Gateway, SQS, SNS, EventBridge, Step Functions, ECS, Fargate, EKS, ECR |
| **07** | [Monitoring & Governance](07-monitoring-observability-and-governance/README.md) | Intermediate | CloudWatch, CloudTrail, AWS Config, X-Ray, Systems Manager, Budgets & Cost Explorer |
| **08** | [Advanced Security](08-security-advanced-and-compliance/README.md) | Advanced | KMS, Secrets Manager, ACM, CloudFront + WAF + Shield, GuardDuty, Inspector, Macie, Cognito |
| **09** | [DevOps, CI/CD & IaC](09-devops-cicd-and-iac/README.md) | Advanced | CloudFormation, Terraform, CDK, CodePipeline, Blue/Green deploys, GitHub Actions OIDC |
| **10** | [Architecture & Well-Architected](10-architecture-patterns-and-well-architected/README.md) | Hero | 6 Well-Architected Pillars, Disaster Recovery (RPO/RTO), HA 3-tier, Event-Driven & Data Lakehouse |
| **11** | [Hands-On Projects](11-hands-on-projects/README.md) | All Levels | 5 real-world portfolio projects with code, IaC templates, and teardown checklists |
| **12** | [Cheat Sheets & CLI](12-cheat-sheets-and-cli/aws-cli-cheatsheet.md) | Reference | [AWS CLI Cheatsheet](12-cheat-sheets-and-cli/aws-cli-cheatsheet.md), [Service Comparisons](12-cheat-sheets-and-cli/aws-services-comparison.md), [Ports & Limits](12-cheat-sheets-and-cli/aws-ports-and-limits.md) |
| **13** | [Certs & Interview Prep](13-certifications-and-interview-prep/certification-roadmap.md) | Career | [Certification Roadmap](13-certifications-and-interview-prep/certification-roadmap.md) & [40+ Interview Questions](13-certifications-and-interview-prep/interview-questions.md) |

---

## Study Tracks

### Track 1: Absolute Beginner -> Cloud Practitioner (`CLF-C02`)
`00` -> `01` -> `02 (Basics)` -> `03` -> `04` -> `05 (Overview)` -> `07` -> `13 (Cert Roadmap)`

### Track 2: Solutions Architect (`SAA-C03` -> `SAP-C02`)
Complete **all modules `00` through `11`**, paying deep attention to `02`, `04`, `05`, `08`, `10`, and [Service Comparisons](12-cheat-sheets-and-cli/aws-services-comparison.md).

### Track 3: Cloud / DevOps / Platform Engineer
Focus heavily on `01`, `02`, `03`, `06`, `07`, `09` (Terraform, CloudFormation, GitHub Actions OIDC), and `11` (Projects 3, 4, 5).

---

## Golden Rules Before Creating Your First AWS Resource

1. **Never use the Root User** for daily work. Enable MFA on Root, create an Admin IAM User (or IAM Identity Center user), and lock Root away.
2. **Set a Billing Alarm & AWS Budget (`$1` / `$5` / `$10`) on Day 1** so you never get surprise bills.
3. **Never hardcode AWS Access Keys** (`AKIA...`) in code or push them to GitHub. Use IAM Roles, `aws sso login`, or GitHub OIDC.
4. **Always clean up** NAT Gateways (`~$32/mo`), RDS instances, Load Balancers, and unattached Elastic IPs after finishing a lab.

---

## Prerequisites & Local Tools

- **AWS Account** (Free Tier eligible)
- **AWS CLI v2** (`aws --version`)
- **Terraform** (`terraform --version`) for Module 09 & Projects
- **Python 3.11+** & `boto3` for Lambda & automation examples
- **Docker** (optional, for ECS/ECR container labs)

---

> Tip: Study **one module per 2–3 days**, run the CLI/IaC examples in a sandbox account, and always tear down billable resources when done.
