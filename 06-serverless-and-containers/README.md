# 06 — Serverless, AWS SDKs, Messaging & Containers

> **One-Line Summary**: Serverless lets you run code (**Lambda**) and connect microservices (**API Gateway, SQS, SNS, EventBridge**) without managing servers—or run Docker containers without servers using **ECS Fargate**.

---

## 1. AWS Lambda & Why AWS Lambda?

**AWS Lambda** runs your code automatically in response to events (HTTP requests, S3 uploads, SQS messages, schedules) and bills you only for the **exact milliseconds** your code runs.

### Why AWS Lambda?
1. **Zero Server Administration**: No OS patching, no SSH, no EC2 capacity planning.
2. **Pay-Per-Use (Scale to Zero)**: 1,000,000 free requests/month; `$0` when idle!
3. **Automatic Scaling**: Scales from 1 to 1,000+ parallel executions in seconds.
4. **Native Event Triggers**: Connects directly to 200+ AWS services (S3, API Gateway, DynamoDB, SQS, EventBridge).

### AWS Compute Domains Overview
| Compute Service | Model | Best For |
| :--- | :--- | :--- |
| **EC2** | Virtual Machines (IaaS) | Full OS control, long-running 24/7 apps |
| **Elastic Beanstalk** | PaaS Web Hosting | Deploy web apps quickly without infra setup |
| **ECS / EKS (Fargate)** | Containers | Microservices packaged in Docker |
| **AWS Lambda** | Serverless Functions (FaaS) | Event-driven code, APIs, automation (<15 min) |

### Key Limits & Specs
- **Memory**: `128 MB` to `10,240 MB` (`1,769 MB` = 1 full vCPU).
- **Max Timeout**: **15 minutes** (900 seconds).
- **Concurrency**: Default 1,000 concurrent executions/region. Use **Provisioned Concurrency** to eliminate **Cold Starts**.

See Python S3 trigger example: [lambda_s3_trigger.py](examples/lambda_s3_trigger.py) and [sam-template.yaml](examples/sam-template.yaml).

---

## 2. AWS SDKs (Calling AWS From Your Code)

An **AWS SDK (Software Development Kit)** lets your application talk to AWS services (upload to S3, query DynamoDB, send SQS messages) using native code instead of writing raw HTTP requests and SigV4 signatures.

| Language | Official AWS SDK | Install Command |
| :--- | :--- | :--- |
| **Python** | `boto3` | `pip install boto3` |
| **JavaScript / Node.js** | AWS SDK for JS v3 (`@aws-sdk/client-s3`) | `npm install @aws-sdk/client-s3` |
| **Java** | AWS SDK for Java 2.x (`software.amazon.awssdk`) | Maven / Gradle |

### Quick Example (Python `boto3` — List S3 Buckets)
```python
import boto3

s3 = boto3.client("s3")
for bucket in s3.list_buckets()["Buckets"]:
    print(bucket["Name"])
```

---

## 3. Using AWS Lambda with Eclipse (Java) — Step-by-Step Demo

Java developers often use **Eclipse IDE** with Maven (or the **AWS Toolkit for Eclipse**) to build and deploy Lambda functions:

1. **Setup in Eclipse**:
   - Install **Eclipse IDE for Enterprise Java** + **Maven** (or install *AWS Toolkit for Eclipse* via *Help -> Eclipse Marketplace*).
2. **Create a Maven Project**:
   - *File -> New -> Maven Project* -> Add dependency `com.amazonaws:aws-lambda-java-core:1.2.3` in `pom.xml`.
3. **Write the Java Handler**:
   - Implement `RequestHandler<Map<String, Object>, String>` — see complete ready-to-use code in [HelloLambda.java](examples/HelloLambda.java).
4. **Build a Fat/Uber JAR**:
   - Run `mvn clean package` (using `maven-shade-plugin`) to produce `target/hello-lambda-1.0.jar`.
5. **Deploy & Test in AWS Lambda Console**:
   - AWS Console -> **Lambda -> Create function** -> Runtime: **Java 21** (or Java 17).
   - Under **Code source -> Upload from -> .zip or .jar file**, upload `hello-lambda-1.0.jar`.
   - Edit **Handler** to match your package/class: `com.example.lambda.HelloLambda::handleRequest`.
   - Click **Test** with event JSON `{"name": "Kunal"}` -> Output: `"Hello from Java Lambda, Kunal! RequestId=..."`.

---

## 4. Amazon API Gateway

Managed front door for REST, HTTP, and WebSocket APIs.
- **HTTP API**: ~70% cheaper, lowest latency, supports JWT/Cognito/IAM auth.
- **REST API**: Full enterprise features (API Keys + Usage Plans, caching, WAF integration, request validation).

---

## 5. Messaging & Decoupling: SQS vs SNS vs EventBridge

```mermaid
flowchart LR
    OrderSvc["Order Service"] --> SNS["SNS Topic (Pub/Sub)"]
    SNS --> SQS1["SQS: Inventory Queue"]
    SNS --> SQS2["SQS: Email Queue"]
    SQS1 --> W1["Worker Lambda / ECS"]
    SQS1 -. "After max retries" .-> DLQ["Dead-Letter Queue (DLQ)"]
```

| Service | Pattern | Key Characteristics |
| :--- | :--- | :--- |
| **Amazon SQS** | Pull Queue | **Standard** (best-effort order, unlimited TPS) vs **FIFO** (`.fifo`, strict order, exactly-once). Supports **Long Polling (`20s`)** & **DLQ**. |
| **Amazon SNS** | Push Pub/Sub Fan-out | 1 message pushed to many subscribers (SQS, Lambda, Email, SMS). |
| **Amazon EventBridge** | Event Bus (JSON Rules) | Formerly *CloudWatch Events* — routes AWS/SaaS/custom events by JSON rules + cron schedules. |
| **AWS Step Functions** | Workflow Orchestration | Visual state machine (`Task`, `Choice`, `Parallel`, `Retry/Catch`). |

---

## 6. Containers on AWS: ECR, ECS, EKS, App Runner

- **Amazon ECR**: Private Docker container registry with vulnerability scanning.
- **Amazon ECS (with AWS Fargate)**: Serverless container orchestration—define CPU/RAM per task, no EC2 servers to manage!
- **Amazon EKS**: Managed **Kubernetes** control plane across AZs.
- **AWS App Runner**: Simplest container PaaS—point at GitHub/ECR and get an auto-scaled HTTPS service.
