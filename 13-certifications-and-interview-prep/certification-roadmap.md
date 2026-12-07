# AWS Certification Roadmap (Zero to Hero)

```mermaid
flowchart LR
    CLF["Foundational: Cloud Practitioner (CLF-C02)"] --> SAA["Associate: Solutions Architect (SAA-C03)"]
    SAA --> DVA["Associate: Developer (DVA-C02)"]
    SAA --> SOA["Associate: SysOps Admin (SOA-C02)"]
    SAA --> SAP["Professional: Solutions Architect Pro (SAP-C02)"]
    DVA --> DOP["Professional: DevOps Engineer Pro (DOP-C02)"]
    SOA --> DOP
    SAP --> SCS["Specialty: Security (SCS-C02) / Networking (ANS-C01)"]
```

---

## Certification Breakdown

| Code | Exam Name | Level | Passing Score | Recommended Experience & Focus |
| :--- | :--- | :--- | :--- | :--- |
| **`CLF-C02`** | Certified Cloud Practitioner | Foundational | 700 / 1000 | Cloud concepts, billing, Shared Responsibility, core services (Modules `00–05`, `07`) |
| **`SAA-C03`** | Solutions Architect — Associate | Associate | 720 / 1000 | **Most valuable first cert.** Designing HA, cost-optimized, secure architectures (All Modules `00–12`) |
| **`DVA-C02`** | Developer — Associate | Associate | 720 / 1000 | Lambda, API Gateway, DynamoDB, Cognito, CI/CD, SAM, X-Ray, KMS (`05`, `06`, `08`, `09`) |
| **`SOA-C02`** | SysOps Administrator — Associate | Associate | 720 / 1000 | CloudWatch, Config, SSM, VPC troubleshooting, Backup, Cost Optimization (`02`, `03`, `04`, `07`) |
| **`SAP-C02`** | Solutions Architect — Professional | Professional | 750 / 1000 | Complex multi-account Organizations, hybrid networking (DX/TGW), migrations, DR at enterprise scale |
| **`DOP-C02`** | DevOps Engineer — Professional | Professional | 750 / 1000 | Enterprise CI/CD, Blue/Green, CloudFormation StackSets, Config auto-remediation, GuardDuty/Security Hub |
| **`SCS-C02`** | Security — Specialty | Specialty | 750 / 1000 | Deep IAM/SCPs, KMS Key Policies, Incident Response, CloudTrail, Macie, GuardDuty, WAF (`01`, `07`, `08`) |

---

## Exam Strategy & Elimination Rules

1. **Read the constraint keywords**:
   - *"Most cost-effective"* -> Look for S3 Lifecycle, Spot, Graviton, DynamoDB On-Demand (for spiky), Gateway Endpoint instead of NAT Gateway.
   - *"Least operational overhead"* -> Prefer **Managed / Serverless** (Fargate over EC2, Aurora Serverless/RDS over DB on EC2, Cognito over custom auth).
   - *"Highest availability / resilience"* -> Multi-AZ, Auto Scaling across >=2 AZs, SQS decoupling, Route 53 failover.
   - *"Most secure / zero long-term credentials"* -> IAM Roles, STS, Secrets Manager (with rotation), SSM Session Manager (no SSH), VPC Endpoints (no internet).
2. **Watch out for trap distractors**:
   - *"SSH into EC2 using Bastion"* when SSM Session Manager is an option -> usually wrong if *"least operational overhead / no open ports"* is asked.
   - *"Use NAT Gateway to access S3 privately"* -> trap! Use **S3 Gateway VPC Endpoint** (free + private!).
   - *"Create ACM certificate in `ap-south-1` for CloudFront"* -> trap! CloudFront requires ACM in **`us-east-1`**.
   - *"Store 100 GB static files on EFS for a single EC2"* or *"S3 for database files"* -> mismatch of storage paradigm!
