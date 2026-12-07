# 06 — Serverless, Messaging & Containers

Modern cloud applications decouple services using **events, queues, serverless functions, and containers**.

---

## 1. AWS Lambda (Serverless Compute)

Run code without provisioning or managing servers. Pay per **request + millisecond of execution**.

### Key Limits & Specs
- **Memory**: `128 MB` to `10,240 MB` (10 GB) — CPU & network scale **proportionally** with memory (`1,769 MB` = 1 full vCPU).
- **Max Timeout**: **15 minutes** (900 seconds).
- **Ephemeral `/tmp` storage**: `512 MB` up to `10,240 MB`.
- **Deployment Package**: 50 MB zipped / 250 MB unzipped (or up to **10 GB Docker container image** via ECR).
- **Concurrency**: Default regional burst/account limit = 1,000 concurrent executions (soft limit).
  - **Reserved Concurrency**: Guarantees max concurrency for a function (and caps it so it doesn't overwhelm a DB).
  - **Provisioned Concurrency**: Keeps environments warm -> eliminates **Cold Starts**.

### Invocation Models
1. **Synchronous**: API Gateway, ALB, SDK direct invoke -> waits for response.
2. **Asynchronous**: S3 events, SNS, EventBridge -> Lambda queues internally, retries **2 times**, sends failures to **DLQ** or **Lambda Destinations**.
3. **Event Source Mapping (Polling)**: SQS, Kinesis, DynamoDB Streams -> Lambda service polls & invokes in batches.

See working Python handler: [lambda_s3_trigger.py](examples/lambda_s3_trigger.py) and SAM template: [sam-template.yaml](examples/sam-template.yaml).

---

## 2. Amazon API Gateway

Managed front door for REST, HTTP, and WebSocket APIs.

| Feature | HTTP API | REST API |
| :--- | :--- | :--- |
| **Cost & Latency** | **~70% cheaper**, lower latency | Higher cost, full enterprise features |
| **Auth** | JWT (Cognito/OIDC), IAM, Lambda Authorizer | Cognito, IAM, Lambda Authorizer, **API Keys + Usage Plans** |
| **Features** | Basic routing + CORS + throttling | Request validation, caching, WAF integration, VTL mapping, private APIs |

---

## 3. Messaging & Decoupling: SQS vs SNS vs EventBridge

```mermaid
flowchart LR
    OrderSvc["Order Service"] --> SNS["SNS Topic (Pub/Sub)"]
    SNS --> SQS1["SQS: Inventory Queue"]
    SNS --> SQS2["SQS: Email Queue"]
    SNS --> SQS3["SQS: Analytics Queue"]
    SQS1 --> W1["Worker Lambda / ECS"]
    SQS1 -. "After max retries" .-> DLQ["Dead-Letter Queue (DLQ)"]
```

| Service | Pattern | Key Characteristics |
| :--- | :--- | :--- |
| **Amazon SQS** | Point-to-Point Queue (Pull) | **Standard** (at-least-once, best-effort order, unlimited TPS) vs **FIFO** (`.fifo`, strictly ordered, exactly-once processing, 300–3,000+ TPS). Supports **Visibility Timeout** & **Long Polling (`20s`)**. |
| **Amazon SNS** | Pub/Sub (Push Fan-out) | 1 publisher -> millions of subscribers (SQS, Lambda, HTTP, Email, SMS). Use **SNS + SQS Fan-out** for resilient parallel processing! |
| **Amazon EventBridge** | Event Bus (Routing by JSON rules) | Routes events between AWS services, SaaS (Stripe, Datadog), and custom apps using content-filtering rules + schema registry + scheduled cron jobs. |
| **AWS Step Functions** | Serverless Workflow Orchestration | Visual state machine (`Task`, `Choice`, `Parallel`, `Wait`, `Retry/Catch`). Standard (up to 1 year) vs Express (high volume, <5 min). |

---

## 4. Containers on AWS: ECR, ECS, EKS, App Runner

### Amazon ECR (Elastic Container Registry)
Private managed Docker/OCI container registry with vulnerability scanning (Inspector) and lifecycle policies.

### Amazon ECS (Elastic Container Service)
AWS-native container orchestrator (simpler than Kubernetes, tightly integrated with IAM, ALB, CloudWatch).
- **Launch Types**:
  1. **AWS Fargate (Serverless Containers)**: No EC2 servers to manage or patch. Pay per vCPU & GB RAM per second. **Recommended default.**
  2. **EC2 Launch Type**: Manage underlying EC2 cluster (useful for GPUs, Spot fleet fine-tuning, or DaemonSets).
- **IAM Roles for Tasks (`TaskRole`)**: Assigns least-privilege IAM permissions per microservice container!

### Amazon EKS (Elastic Kubernetes Service)
Managed **Kubernetes** control plane across multiple AZs.
- Data plane options: **Managed Node Groups (EC2)**, **AWS Fargate**, or **Karpenter** (fast intelligent node autoscaler).
- Choose EKS when you have existing Kubernetes expertise, Helm charts, or multi-cloud portability requirements.

### AWS App Runner
Simplest PaaS for containers/source code: point to GitHub or ECR -> builds, deploys behind HTTPS load balancer, and auto-scales automatically.
