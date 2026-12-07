# 00 — Cloud Foundations & Introduction to AWS

> **Goal**: Understand *why* the cloud exists, how it works in plain English, how AWS compares to other providers, and how to set up your AWS account safely on Day 1.

---

## 1. Before Cloud Computing (The Old Way)

Imagine you wanted to launch a food-delivery app in 2005 before cloud computing:
1. You had to **guess** how many users you might get in 3 years and **buy physical servers upfront** (huge **CapEx** — Capital Expenditure).
2. Waiting for hardware delivery, racking cables, installing OS, and setting up cooling/electricity took **weeks or months**.
3. If traffic spiked on Friday night, your site **crashed** because you couldn't buy new servers in 5 minutes.
4. On Tuesday morning when traffic was low, **80% of your expensive servers sat idle** wasting money.

### Why Cloud? (Before vs After)

| Problem Before Cloud | How Cloud Solves It |
| :--- | :--- |
| Huge upfront hardware cost (**CapEx**) | Pay only for what you use monthly (**OpEx** — Operational Expenditure) |
| Weeks/months to buy & set up servers | Provision 1 or 1,000 servers in **seconds** |
| Guessing peak capacity | **Auto-scale** up during spikes, scale down when quiet |
| Managing physical data centers, power, cooling | Cloud provider handles hardware & data centers |
| Hard to serve global users fast | Deploy in **multiple countries** with a few clicks |

---

## 2. What is Cloud Computing?

**Cloud Computing** is the **on-demand delivery of IT resources** (servers, storage, databases, networking, software, AI) over the internet with **pay-as-you-go pricing**.

Think of it like **electricity from a power grid**: you don't build a power plant in your backyard—you plug into the wall and pay only for the units you consume.

---

## 3. Cloud Service Models (Pizza Analogy!)

| Model | What You Manage | What Provider Manages | AWS Examples |
| :--- | :--- | :--- | :--- |
| **On-Premises** | Everything (Hardware -> App) | Nothing | Your own server room |
| **IaaS** *(Infrastructure as a Service)* | OS, Runtime, Data, App | Physical servers, virtualization, network | **EC2**, **EBS**, **VPC** |
| **PaaS** *(Platform as a Service)* | Only your App code & config | OS patching, runtime, scaling, servers | **Elastic Beanstalk**, **RDS**, **App Runner** |
| **SaaS** *(Software as a Service)* | Just use the software & your data | Everything | **Amazon WorkSpaces**, **QuickSight**, Gmail |
| **Serverless / FaaS** | Function code & event triggers | Servers, OS, scaling to zero | **AWS Lambda**, **Fargate**, **DynamoDB** |

---

## 4. Cloud Deployment Models

- **Public Cloud**: Resources run on shared cloud hardware owned by AWS/Azure/GCP (fastest, lowest cost, infinitely scalable).
- **Private Cloud (On-Premises)**: Dedicated cloud infrastructure hosted inside your own data center (e.g., **AWS Outposts**, VMware). Used when strict regulations forbid leaving your building.
- **Hybrid Cloud**: Combines **On-Premises + Public Cloud** connected via VPN or Direct Connect (e.g., keep sensitive HR database on-prem, burst web traffic to AWS).

---

## 5. Major Cloud Providers Comparison

| Feature / Area | **AWS** (Amazon Web Services) | **Microsoft Azure** | **GCP** (Google Cloud Platform) |
| :--- | :--- | :--- | :--- |
| **Launched** | 2006 (First & largest market share ~31%) | 2010 (~20–25% market share) | 2008 (~11% market share) |
| **Biggest Strength** | Broadest services (200+), maturity, ecosystem | Enterprise Windows, Active Directory, M365 | Kubernetes (GKE), Big Data (BigQuery), AI/TPUs |
| **Virtual Servers** | Amazon EC2 | Azure Virtual Machines | Compute Engine |
| **Object Storage** | Amazon S3 | Azure Blob Storage | Cloud Storage |
| **Serverless Functions** | AWS Lambda | Azure Functions | Cloud Run Functions |
| **Managed Kubernetes** | Amazon EKS | Azure AKS | Google GKE |

---

## 6. Introduction to AWS

**Amazon Web Services (AWS)** is the world's most comprehensive and widely adopted cloud platform, offering **200+ fully featured services** from data centers globally.

### 6 Core Advantages of AWS
1. **Trade Fixed Expense (CapEx) for Variable Expense (OpEx)**: Pay only when you consume compute/storage.
2. **Benefit from Massive Economies of Scale**: Amazon buys hardware for millions of customers and passes price drops to you.
3. **Stop Guessing Capacity**: Scale up or down automatically in minutes.
4. **Increase Speed & Agility**: Launch experiments in minutes instead of waiting months for hardware.
5. **Stop Spending Money Running Data Centers**: Focus engineers on your product, not racking servers.
6. **Go Global in Minutes**: Deploy across Tokyo, Mumbai, Frankfurt, and Virginia with 1 template.

### Common AWS Use-Cases
- **Web & Mobile Apps**: Netflix, Airbnb, Zomato running scalable APIs and static frontends.
- **Backup, Storage & Disaster Recovery**: Storing petabytes safely in S3 with 11 nines durability.
- **Big Data & Analytics**: Processing clickstreams and business intelligence with Kinesis, Athena, and Redshift.
- **AI & Machine Learning**: Amazon Bedrock (GenAI), SageMaker, Rekognition.
- **Enterprise IT & DevOps**: Migrating legacy SAP/Windows workloads and automating CI/CD.

---

## 7. AWS Architecture & Domains of AWS

### AWS Global Infrastructure

```mermaid
flowchart TB
    R["AWS Region (e.g., us-east-1, ap-south-1)"] --> AZ1["Availability Zone A (1+ Data Centers)"]
    R --> AZ2["Availability Zone B (1+ Data Centers)"]
    R --> AZ3["Availability Zone C (1+ Data Centers)"]
    Edge["Edge Locations / CloudFront POPs (450+)"] -.-> R
```

1. **Regions**: Geographical areas (`us-east-1` N. Virginia, `ap-south-1` Mumbai, `eu-west-1` Ireland). Choose based on **Compliance**, **Latency**, **Service Availability**, and **Cost**.
2. **Availability Zones (AZs)**: 3+ physically isolated data centers per Region connected by ultra-low-latency (<2ms) fiber.
3. **Edge Locations**: 450+ global caches used by **CloudFront**, **Route 53**, and **WAF** to serve users at millisecond speed.
4. **Local Zones & Wavelength**: Extend AWS into specific metro cities or 5G telecom towers for single-digit ms latency.

### Domains of AWS (The Big Picture Map)

| Domain | Key AWS Services | Plain-English Role |
| :--- | :--- | :--- |
| **Compute** | EC2, Lambda, Elastic Beanstalk, ECS, EKS | Running your code and applications |
| **Storage** | S3, EBS, EFS, FSx, Storage Gateway | Storing files, disks, objects, backups |
| **Databases** | RDS, Aurora, DynamoDB, ElastiCache, Redshift | Storing structured, NoSQL, cached & warehouse data |
| **Networking & Content Delivery** | VPC, Route 53, CloudFront, ELB, Direct Connect | Connecting systems securely and speeding up delivery |
| **Security, Identity & Compliance** | IAM, KMS, WAF, Shield, GuardDuty, Secrets Manager | Protecting users, keys, data, and networks |
| **Management & Governance** | CloudWatch, CloudTrail, CloudFormation, Config, SSM | Monitoring, auditing, automation, and cost control |
| **DevOps / Developer Tools** | CodePipeline, CodeBuild, CodeDeploy, CDK, SAM | Automating builds, tests, and deployments |
| **Analytics & Big Data** | Athena, Glue, Kinesis, EMR, QuickSight | Turning raw data into insights and dashboards |
| **Application Integration** | SQS, SNS, EventBridge, Step Functions | Passing messages and coordinating microservices |
| **Machine Learning & GenAI** | Bedrock, SageMaker, Rekognition, Comprehend | Building and calling AI models |

---

## 8. Shared Responsibility Model

AWS secures **OF** the Cloud; You secure **IN** the Cloud:

| Layer | Responsibility |
| :--- | :--- |
| Customer Data, IAM, Encryption Config, OS/Firewall Rules | **Customer (You)** |
| Physical Data Centers, Hardware, Virtualization, Regions/AZs | **AWS** |

---

## 9. Day-1 Account Setup Checklist

1. **Enable MFA on Root User** immediately and never create Root Access Keys.
2. **Create a Non-Root Admin User** (or IAM Identity Center user) for daily work.
3. **Enable IAM Access to Billing** in Root Account Settings.
4. **Create a Zero-Spend / Monthly Budget** (`$5` alert) in AWS Budgets + CloudWatch Billing Alarm in **`us-east-1`**.
5. **Configure AWS CLI v2**:
   ```bash
   aws configure
   aws sts get-caller-identity
   ```
