# AWS Services Quick Comparison Cheat Sheet

## 1. Compute
| Service | Abstraction | Scaling | Max Execution | Best For |
| :--- | :--- | :--- | :--- | :--- |
| **EC2** | VM (IaaS) | Manual / ASG | Unlimited | Full OS control, legacy apps, GPUs |
| **ECS Fargate** | Serverless Containers | Auto (Task count) | Unlimited | Microservices, Docker apps without server ops |
| **EKS** | Managed Kubernetes | HPA + Karpenter | Unlimited | K8s ecosystems, Helm, multi-cloud portability |
| **Lambda** | Serverless Functions | Instant per request | **15 minutes** | Event-driven APIs, cron jobs, stream/file processing |
| **App Runner** | Container PaaS | Auto | Unlimited | Quick web apps / APIs straight from GitHub or ECR |

## 2. Messaging & Streaming
| Service | Delivery Model | Ordering | Retention | Best For |
| :--- | :--- | :--- | :--- | :--- |
| **SQS** | Pull Queue | FIFO: Strict / Std: Best-effort | Up to 14 days | Decoupling workers, buffering traffic spikes |
| **SNS** | Push Pub/Sub | FIFO: Strict / Std: None | None (push) | Fan-out to multiple SQS/Lambdas, alerts |
| **EventBridge** | Event Bus (Rule routing) | Best-effort | 24h replay/archive | Cross-service & SaaS event routing, schedules |
| **Kinesis Data Streams** | Real-time Shard Stream | Per Partition Key | 1–365 days | Real-time analytics, clickstreams, IoT telemetry |

## 3. Load Balancing
| Service | Layer | Target Types | Static IP? | Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **ALB** | Layer 7 (HTTP/S) | EC2, IP, Lambda | No | Web apps, path/host routing, WebSockets |
| **NLB** | Layer 4 (TCP/UDP) | EC2, IP, ALB | **Yes** | Ultra-low latency, static IP, millions RPS |
| **GWLB** | Layer 3 (GENEVE) | Virtual Appliances | No | Inline firewalls, IDS/IPS inspection |

## 4. Storage
| Service | Protocol / Access | Scope | Best For |
| :--- | :--- | :--- | :--- |
| **S3** | HTTP/HTTPS Object API | Regional (3+ AZs) | Objects, backups, static websites, data lakes |
| **EBS** | Block (NVMe/iSCSI) | **Single AZ** | EC2 boot disks & transactional DB volumes |
| **EFS** | NFSv4 File System | Regional Multi-AZ | Shared Linux files across EC2/ECS/Lambda |
| **FSx for Windows** | SMB File System | Single/Multi-AZ | Windows file shares + Active Directory integration |
| **FSx for Lustre** | POSIX High-Perf FS | Single/Multi-AZ | HPC, ML training synced directly with S3 |
