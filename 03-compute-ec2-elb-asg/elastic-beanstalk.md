# AWS Elastic Beanstalk — Complete Guide & Demo

> **One-Line Summary**: **Elastic Beanstalk** is AWS's **PaaS** web hosting service—you just upload your code (`.zip` / `.jar` / Docker), and AWS automatically creates and manages the **EC2, Load Balancer, Auto Scaling, S3, and CloudWatch** for you!

---

## 1. What is AWS Elastic Beanstalk & PaaS?

- **PaaS (Platform as a Service)**: You focus 100% on writing application code; the cloud provider manages servers, OS updates, runtime installation, scaling, and load balancing.
- **Elastic Beanstalk** is **free as a service**—you only pay for the underlying AWS resources it provisions (EC2, EBS, ALB, RDS, S3).

### Elastic Beanstalk vs EC2 vs Lambda
| Approach | What You Manage | Best For |
| :--- | :--- | :--- |
| **Raw EC2** | OS, runtime, web server, scaling, patching | Full control over Linux/Windows |
| **Elastic Beanstalk (PaaS)** | **Just your code + config** (still can SSH/customize EC2 if needed!) | Web apps & APIs migrated quickly without writing Terraform/CFN |
| **AWS Lambda** | Individual stateless functions | Event-driven microservices |

---

## 2. Supported Web Hosting Platforms

Elastic Beanstalk natively supports deploying web apps in:
- **Python** (`Flask`, `Django`, `FastAPI`)
- **Node.js** (`Express`, `Next.js` server)
- **Java** (`Java SE`, `Tomcat`, `Spring Boot` `.jar`/`.war`)
- **.NET** (`ASP.NET Core`)
- **PHP** (`Laravel`, `WordPress`)
- **Ruby**, **Go**
- **Docker** (Single-container or Multi-container via ECS)

---

## 3. Features & Fundamentals

### Key Features
- **Zero-touch provisioning**: Auto-provisions VPC, EC2, Security Groups, ALB, and Auto Scaling.
- **Health Monitoring**: Built-in Enhanced Health dashboard (`Ok`, `Warning`, `Degraded`, `Severe`).
- **Deployment Strategies**:
  - *All at once* (fastest, brief downtime, good for dev)
  - *Rolling* / *Rolling with additional batch* (zero downtime)
  - *Immutable* (launches fresh instances in parallel, safest)
  - *Traffic Splitting (Canary)* / *Blue-Green* (swap environment URLs with zero downtime)
- **Full Underlying Access**: Unlike locked-down PaaS tools, you still own the EC2 instances and can customize them with `.ebextensions/` YAML files!

### Core Fundamentals (Terminology)
1. **Application**: A logical folder/container for your project (e.g., `MyShopApp`).
2. **Application Version**: A specific labeled code bundle (`v1.0.zip`, `v1.1.zip`) stored in S3.
3. **Environment**: The actual running AWS infrastructure for one version:
   - **Web Server Environment**: Serves HTTP traffic through a Load Balancer (`ALB` -> `EC2`).
   - **Worker Environment**: Reads background jobs from an **SQS Queue** (great for PDF generation, emails, video encoding).
4. **Environment Configuration / Saved Configuration**: Blueprint of settings (instance type, env vars, scaling rules).

---

## 4. Architecture of Elastic Beanstalk

```mermaid
flowchart TB
    User["End Users"] --> R53["Route 53 / *.elasticbeanstalk.com"]
    R53 --> ALB["Elastic Load Balancer (ALB)"]
    subgraph EBEnv["Elastic Beanstalk Environment"]
        subgraph ASG["Auto Scaling Group"]
            EC2A["EC2 + App Runtime + Host Manager (AZ A)"]
            EC2B["EC2 + App Runtime + Host Manager (AZ B)"]
        end
    end
    ALB --> EC2A
    ALB --> EC2B
    S3["S3 (App Versions & Logs)"] -.-> EC2A
    EC2A --> CW["CloudWatch (Metrics & Logs)"]
    EC2A --> RDS["Optional Amazon RDS"]
```

---

## 5. Demo: How to Deploy an Application Using Elastic Beanstalk

### Method A: AWS Console (Easiest, 5 Minutes)

1. **Prepare a tiny app bundle** (e.g., `app.py` + `requirements.txt` in a `.zip`, OR select AWS's built-in **Sample Application**):
   ```python
   # application.py (Elastic Beanstalk looks for 'application' object by default for Python)
   from flask import Flask
   application = Flask(__name__)

   @application.route("/")
   def home():
       return "<h1>Hello from AWS Elastic Beanstalk!</h1>"

   if __name__ == "__main__":
       application.run(host="0.0.0.0", port=5000)
   ```
2. Open **AWS Console -> Elastic Beanstalk -> Create application**.
3. **Step 1 — Configure environment**:
   - Environment tier: **Web server environment**
   - Application name: `hero-beanstalk-app`
   - Platform: **Python** (or **Node.js** / **Java**)
   - Application code: Choose **Sample application** (or upload your `.zip`)
   - Presets: **Single instance (Free Tier eligible)** for learning, or **High availability** for production with ALB + ASG.
4. **Step 2 — Configure service access**:
   - Create/select an IAM Service Role (`aws-elasticbeanstalk-service-role`) and EC2 Instance Profile (`aws-elasticbeanstalk-ec2-role`).
5. **Review & Submit**:
   - Wait ~3–5 minutes while Beanstalk builds the EC2, Security Group, S3 bucket, and URL.
   - Click the generated domain (`http://hero-beanstalk-app-env.eba-xxxx.ap-south-1.elasticbeanstalk.com`) to see your live app!

### Method B: Using the `eb` CLI
```bash
pip install awsebcli
eb init -p python-3.11 hero-beanstalk-app --region ap-south-1
eb create hero-dev-env
eb open          # Opens live URL in browser
eb status        # Shows Health, CNAME, Environment ID
eb deploy        # Deploys new local git commit
```

### Cleanup (Important!)
- Console: **Actions -> Terminate environment** (then delete Application).
- CLI: `eb terminate hero-dev-env`
