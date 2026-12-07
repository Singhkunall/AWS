# 00 — Cloud Foundations & AWS Setup

## 1. What is Cloud Computing?

Cloud computing is the on-demand delivery of IT resources (compute, storage, databases, networking, analytics) over the internet with **pay-as-you-go pricing**.

### Cloud Service Models

| Model | You Manage | Provider Manages | AWS Examples |
| :--- | :--- | :--- | :--- |
| **On-Premises** | Everything (Hardware -> App) | Nothing | Your own server rack |
| **IaaS** (Infrastructure as a Service) | OS, Runtime, Data, App | Physical servers, virtualization, network hardware | EC2, EBS, VPC |
| **PaaS** (Platform as a Service) | App code & configuration | OS patching, scaling, runtime | Elastic Beanstalk, RDS, App Runner |
| **SaaS** (Software as a Service) | User data & usage settings | Everything else | Amazon WorkSpaces, QuickSight, Chime |
| **Serverless / FaaS** | Function code & event triggers | Servers, OS, scaling to zero | AWS Lambda, Fargate, DynamoDB |

### Cloud Deployment Models
- **Public Cloud**: Resources run on AWS shared infrastructure (multi-tenant).
- **Private Cloud (On-Prem)**: Dedicated infrastructure in your own data center (e.g., AWS Outposts brings AWS hardware on-prem).
- **Hybrid Cloud**: Mix of on-premises + AWS connected via VPN or Direct Connect.

---

## 2. AWS Global Infrastructure

```mermaid
flowchart TB
    R["AWS Region (e.g., us-east-1, ap-south-1)"] --> AZ1["Availability Zone A (1+ Data Centers)"]
    R --> AZ2["Availability Zone B (1+ Data Centers)"]
    R --> AZ3["Availability Zone C (1+ Data Centers)"]
    Edge["Edge Locations / CloudFront POPs (450+)"] -.-> R
```

1. **Regions**: Geographical areas (e.g., `us-east-1` N. Virginia, `ap-south-1` Mumbai, `eu-west-1` Ireland).
   - How to choose a Region:
     1. **Compliance / Data Residency** (legal rules on where data lives)
     2. **Latency** (closeness to users)
     3. **Service Availability** (newer services launch in `us-east-1` / `us-west-2` first)
     4. **Pricing** (`us-east-1` is typically cheaper than `sa-east-1` or `ap-northeast-1`)
2. **Availability Zones (AZs)**: Isolated data centers (usually 3+ per Region) connected with ultra-low-latency (<2ms) redundant fiber, isolated from single failures (separate power, cooling, floodplains).
3. **Edge Locations (Points of Presence)**: Used by **Amazon CloudFront** (CDN), **Route 53**, and **AWS WAF/Shield** to cache content close to end users globally.
4. **Local Zones & Wavelength**:
   - **Local Zones**: Extend an AWS Region closer to specific metro cities for single-digit millisecond latency.
   - **Wavelength**: Embeds AWS compute/storage inside 5G telecom networks.

---

## 3. Shared Responsibility Model (Crucial!)

AWS operates on **Security OF the Cloud** vs **Security IN the Cloud**:

| Layer | Responsibility |
| :--- | :--- |
| **Customer Data** | Customer |
| **Platform, Applications, IAM Configuration** | Customer |
| **OS, Network & Firewall Config (Security Groups, NACLs)** | Customer |
| **Client-side & Server-side Encryption Config** | Customer |
| **Compute / Storage / Database / Networking Virtualization** | **AWS** |
| **Physical Hardware, Regions, AZs, Edge Locations** | **AWS** |

> Rule of thumb: If you configure it (IAM policies, S3 bucket permissions, EC2 OS updates, SG rules), **you** are responsible. For managed services like RDS or Lambda, AWS takes over OS patching, while you still own data, IAM, and network rules.

---

## 4. AWS Pricing Models

1. **Pay-As-You-Go**: Pay only for what you use with no long-term commitments.
2. **Save When You Commit**: Reserved Instances (1 or 3 years) & Savings Plans (up to 72% discount).
3. **Pay Less by Using More**: Volume-tiered discounts (e.g., S3 storage per GB drops at 50 TB and 500 TB).
4. **Free Tier**:
   - **Always Free**: Lambda (1M requests/mo), DynamoDB (25 GB), CloudWatch (10 metrics).
   - **12 Months Free** (for new accounts): 750 hrs/mo `t2.micro` or `t3.micro` EC2, 5 GB S3 Standard, 750 hrs/mo RDS `db.t3.micro`.
   - **Trials**: Short-term free trials (e.g., Macie, GuardDuty, Inspector).

---

## 5. Day-1 Account Setup Checklist

Do these **immediately** on any new AWS account:

1. **Enable MFA on Root User** (Virtual authenticator app or hardware FIDO2 key).
2. **Enable IAM Access to Billing**: Root Console -> Account -> *IAM User and Role Access to Billing Information* -> Activate.
3. **Create a Non-Root Admin User** (or enable **IAM Identity Center**):
   - Never generate Root Access Keys!
4. **Create a Zero-Spend / Monthly Budget**:
   - Billing & Cost Management -> Budgets -> Create Budget -> Zero-Spend Budget (or `$5` Monthly Cost Budget) -> email alerts at 80% and 100%.
5. **Enable CloudWatch Billing Alarm** (must be created in **`us-east-1`**, where billing metrics live).
6. **Configure AWS CLI v2 locally**:

```bash
aws configure
# Enter Access Key ID, Secret Access Key, default region (e.g. ap-south-1), output (json)

# Verify your identity
aws sts get-caller-identity
```

---

## Practice Check
- Why does a multi-AZ deployment protect against a data center outage, while multi-Region protects against a regional disaster?
- Who is responsible for patching the guest OS on an EC2 instance vs an RDS instance?
- Which region hosts global AWS billing metrics? (`us-east-1`)
