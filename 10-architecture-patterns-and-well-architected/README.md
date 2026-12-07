# 10 — Architecture Patterns & AWS Well-Architected Framework

---

## 1. The 6 Pillars of the AWS Well-Architected Framework

1. **Operational Excellence**: Automate changes via IaC, runbooks as code, frequent small reversible deployments, observability.
2. **Security**: Strong identity foundation (least privilege, no static keys), traceability (CloudTrail), security at all layers, encrypt in transit & at rest.
3. **Reliability**: Automatic recovery from failure, scale horizontally, stop guessing capacity, Multi-AZ / Multi-Region design.
4. **Performance Efficiency**: Democratize advanced tech (managed ML/DBs), go global in minutes, use serverless & Graviton, experiment often.
5. **Cost Optimization**: Cloud Financial Management, right-sizing, Savings Plans/Spot, adopt consumption model, measure overall efficiency.
6. **Sustainability**: Maximize utilization, choose energy-efficient hardware (Graviton), use managed services, reduce unnecessary data storage/transfers.

---

## 2. Disaster Recovery (DR): RPO vs RTO

- **RPO (Recovery Point Objective)**: Maximum acceptable **data loss** measured in time (e.g., *"Can we lose 1 hour of transactions, or 0 seconds?"*).
- **RTO (Recovery Time Objective)**: Maximum acceptable **downtime** before recovery (e.g., *"Must be back online within 15 minutes"*).

| Strategy | RPO / RTO | Cost | How It Works |
| :--- | :--- | :--- | :--- |
| **Backup & Restore** | Hours | `$` | Nightly S3/EBS/RDS snapshots + IaC to rebuild in DR region |
| **Pilot Light** | Minutes–Tens of mins | `$$` | Core DB replicated live (Aurora Global / DynamoDB Global); compute scaled to 0 until disaster |
| **Warm Standby** | Minutes | `$$$` | Scaled-down copy of full stack always running in DR region; scale up + Route 53 failover |
| **Multi-Site Active-Active** | ~Zero (Real-time) | `$$$$` | Full production traffic served simultaneously from 2+ regions via Route 53 |

---

## 3. Pattern 1: Production Highly Available 3-Tier Web App

```mermaid
flowchart TB
    Users["Global Users"] --> R53["Route 53 + ACM"]
    R53 --> CF["CloudFront + WAF"]
    CF --> S3Static["S3 (Static Frontend)"]
    CF --> ALB["Application Load Balancer (Public Subnets)"]
    ALB --> ASG["EC2 / ECS Fargate Auto Scaling (Private Subnets, 2+ AZs)"]
    ASG --> Cache["ElastiCache Redis (Private)"]
    ASG --> RDS["RDS / Aurora Multi-AZ (Isolated DB Subnets)"]
```

**Why it is Well-Architected**:
- Edge caching & DDoS/WAF protection at CloudFront.
- App servers & databases have **zero public IPs**.
- Auto Scaling across >=2 AZs eliminates single points of failure.
- ElastiCache absorbs hot reads; RDS Multi-AZ handles automatic failover.

---

## 4. Pattern 2: Event-Driven Serverless Microservices

```mermaid
flowchart LR
    Client["Client App"] --> APIGW["API Gateway"]
    APIGW --> OrderFn["Lambda: CreateOrder"]
    OrderFn --> DDB["DynamoDB (Orders)"]
    DDB -->|"DynamoDB Streams"| EB["EventBridge Bus"]
    EB --> InvQueue["SQS: Inventory"]
    EB --> PayQueue["SQS: Payments"]
    InvQueue --> InvFn["Lambda: ReserveStock"]
    PayQueue --> StepFn["Step Functions: Payment Saga"]
```

**Why it is Well-Architected**:
- Zero idle server cost; scales from 0 to thousands of RPS automatically.
- Queues (`SQS`) absorb traffic spikes and protect downstream systems with DLQs.
- `Step Functions` coordinates multi-step payment retries & compensating rollbacks.

---

## 5. Pattern 3: Modern Serverless Data Lakehouse

```mermaid
flowchart LR
    Apps["Apps / Clickstream"] --> Firehose["Kinesis Data Firehose"]
    RDS["Prod Databases"] --> DMS["AWS DMS (CDC)"]
    Firehose --> Raw["S3: Bronze (Raw JSON)"]
    DMS --> Raw
    Raw --> Glue["AWS Glue ETL -> Parquet"]
    Glue --> Curated["S3: Silver/Gold (Partitioned Parquet)"]
    Curated --> Athena["Athena (Ad-hoc SQL)"]
    Curated --> Redshift["Redshift Serverless (BI)"]
    Athena --> QuickSight["Amazon QuickSight"]
    Redshift --> QuickSight
```
