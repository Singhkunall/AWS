# 03 — Compute: EC2, AMIs, Snapshots, Load Balancing & Auto Scaling

> **Simple Summary**: EC2 gives you virtual servers, **AMIs & Snapshots** back up/clone them, **Load Balancers** split traffic safely, and **Auto Scaling** adds/removes servers automatically.

---

## 1. What is an Instance & What is EC2?

- **Instance**: A single virtual computer (CPU, RAM, disk, network) running in the cloud.
- **Amazon EC2 (Elastic Compute Cloud)**: AWS's core compute service that lets you rent virtual instances on demand in seconds, resize them anytime, and pay per second/hour.

### EC2 Instance Family Naming (`c6i.xlarge`)
- `c` = **Family** (Compute optimized)
- `6` = **Generation** (Newer = faster & cheaper)
- `i` = **Processor / Capability** (`i` = Intel, `a` = AMD, `g` = AWS Graviton ARM, `n` = high network)
- `xlarge` = **Size** (`nano`, `micro`, `small`, `medium`, `large`, `xlarge`, `2xlarge`)

### Types of Instances
| Prefix | Category | Best For |
| :--- | :--- | :--- |
| **T** (`t3`, `t4g`) | Burstable General Purpose | Web apps, dev/test, Free Tier (`t2.micro` / `t3.micro`) |
| **M** (`m6i`, `m7g`) | Balanced General Purpose | App servers, mid-size databases |
| **C** (`c6i`, `c7g`) | Compute Optimized | High-RPS APIs, batch jobs, gaming, ML inference |
| **R** (`r6i`, `r7g`) | Memory Optimized | Redis/Memcached, large relational DBs, analytics |
| **I / D** (`i4i`, `d3`) | Storage Optimized | High-IOPS NoSQL DBs, data warehousing |
| **P / G** (`g5`, `p4d`) | Accelerated (GPU) | Deep learning training/inference, video rendering |

---

## 2. Instance Pricing Models

| Option | Savings | Commitment | Best Use Case |
| :--- | :--- | :--- | :--- |
| **On-Demand** | Baseline | None (per second) | Short-term, spiky, unpredictable workloads |
| **Savings Plans** | Up to 72% | 1 or 3 yr $/hr spend | Flexible across instance families & regions |
| **Reserved Instances** | Up to 72% | 1 or 3 yr specific config | Steady-state predictable servers (24/7 prod DBs) |
| **Spot Instances** | Up to 90% | None (**2-min reclaim warning**) | Batch processing, CI/CD workers, fault-tolerant jobs |
| **Dedicated Hosts** | Premium | Physical server isolation | Per-socket software licensing (Oracle/Windows), compliance |

---

## 3. Snapshots & AMIs (Backup & Cloning)

Beginners often confuse **EBS Snapshots** and **AMIs**:

| Feature | EBS Snapshot | AMI (Amazon Machine Image) |
| :--- | :--- | :--- |
| **What is it?** | Point-in-time **backup of a single EBS disk volume** stored in S3 | **Complete bootable server template** (OS + installed apps + EBS snapshot(s) + launch permissions) |
| **Incremental?** | Yes (only changed blocks are saved after first snapshot) | Backed by EBS snapshots |
| **Cross-Region?** | Can copy snapshot to another Region for DR | Can copy AMI to another Region to launch identical servers globally |
| **Use Case** | Back up a database disk before an upgrade | Launch 50 identical pre-configured web servers via Auto Scaling |

### Quick CLI: Create Snapshot & Custom AMI
```bash
# 1. Take a snapshot of an EBS volume
aws ec2 create-snapshot --volume-id vol-0123456789abcdef0 --description "Pre-upgrade backup"

# 2. Create a bootable AMI from a running/stopped EC2 instance
aws ec2 create-image --instance-id i-0123456789abcdef0 --name "my-nginx-golden-ami-v1" --no-reboot
```

---

## 4. User Data, IMDSv2 & SSM Session Manager

- **User Data**: Shell script run once as `root` on first boot (see [ec2-userdata-nginx.sh](examples/ec2-userdata-nginx.sh)).
- **IMDSv2**: Secure session-token metadata endpoint (`169.254.169.254`) protecting against SSRF attacks.
- **SSM Session Manager**: Open a shell on private EC2 instances via IAM + Console/CLI **with zero SSH ports (`22`) open and no `.pem` keys**.

---

## 5. What is a Load Balancer & Types of Load Balancers

A **Load Balancer (ELB)** distributes incoming user traffic across multiple healthy EC2/ECS targets across Availability Zones so one server never gets overwhelmed and users never hit a dead server.

| Feature | Application LB (ALB) | Network LB (NLB) | Gateway LB (GWLB) |
| :--- | :--- | :--- | :--- |
| **Layer** | Layer 7 (HTTP/HTTPS, WebSockets, gRPC) | Layer 4 (TCP, UDP, TLS) | Layer 3 (IP packets) |
| **Smart Routing** | Path (`/api/*`), Host (`api.site.com`), Headers | Port & IP only | Inline security inspection |
| **Static IP** | No (DNS only) | **Yes** (Static/Elastic IP per AZ) | No |
| **Targets** | EC2, ECS, IP, **Lambda** | EC2, IP, **ALB** | Firewalls / IDS appliances |

---

## 6. Why Auto Scaling? & Auto Scaling Groups (ASG)

**Why Auto Scaling?**
- **Availability**: Automatically replaces crashed/unhealthy instances.
- **Performance**: Adds servers (`scale out`) before traffic slows down your app.
- **Cost Savings**: Removes servers (`scale in`) at night so you don't pay for idle capacity.

**Scaling Policies**:
- **Target Tracking** *(recommended)*: *"Keep average CPU at 50%"*.
- **Step / Simple**: *"If CPU > 80%, add 2 instances"*.
- **Scheduled**: Scale up every weekday at 8:55 AM.
- **Predictive**: Uses ML to scale ahead of forecasted spikes.

---

## 7. Hands-On Walkthrough: AMI + ALB + Auto Scaling Group

1. **Launch & Configure 1 EC2 Instance**:
   - Use Amazon Linux 2023 (`t3.micro` / `t2.micro`) + paste [ec2-userdata-nginx.sh](examples/ec2-userdata-nginx.sh) into **User Data**.
   - Verify Nginx page works in your browser.
2. **Create a Golden AMI**:
   - EC2 Console -> Select instance -> **Actions -> Image and templates -> Create image** -> name `web-app-ami-v1`.
3. **Create a Launch Template**:
   - EC2 -> **Launch Templates -> Create launch template** -> pick `web-app-ami-v1`, `t3.micro`, attach a Security Group allowing HTTP (`80`) from `ALB-SG`.
4. **Create Target Group & ALB**:
   - **Target Groups -> Create**: Target type = `Instances`, HTTP port `80`, Health check path `/`.
   - **Load Balancers -> Create ALB**: Internet-facing, select >=2 Public Subnets, SG allowing HTTP (`80`) from `0.0.0.0/0`, forward to your Target Group.
5. **Create Auto Scaling Group**:
   - **Auto Scaling Groups -> Create**: Select Launch Template -> pick >=2 Subnets -> Attach to your ALB Target Group -> Enable **ELB Health Checks** -> Min `2`, Desired `2`, Max `4` -> Target Tracking CPU `50%`.
6. **Test High Availability**:
   - Open the ALB DNS URL and refresh—you will see alternating Instance IDs/AZs!
   - Terminate 1 EC2 instance -> ASG automatically launches a replacement to restore Desired = `2`.
7. **Cleanup**: Delete the ASG, ALB, Target Group, Deregister AMI, and delete its EBS Snapshot.

---

> Also see: [AWS Elastic Beanstalk Complete Guide & Demo](elastic-beanstalk.md) (if you want AWS to manage EC2 + ALB + ASG automatically via PaaS!).
