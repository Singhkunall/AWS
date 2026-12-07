# DevOps on AWS — CI/CD, CodePipeline, CodeBuild & CodeDeploy Demo

---

## 1. What is Continuous Integration & Continuous Delivery (CI/CD)?

Imagine baking a cake for customers:
- **Continuous Integration (CI)**: Every time a developer pushes code (`git push`), an automated server immediately compiles the code, runs unit tests, and checks for bugs—catching mistakes in minutes instead of weeks later.
- **Continuous Delivery / Deployment (CD)**: Once tests pass, the tested artifact is automatically packaged and deployed to Staging/Production without manual copy-pasting or downtime!

---

## 2. AWS DevOps Services Overview

| Service | Role in Pipeline | Key File / Note |
| :--- | :--- | :--- |
| **AWS CodeCommit** *(Legacy)* / **GitHub** | **Source**: Stores Git code repository | *Note: AWS discontinued new CodeCommit accounts in July 2024—use **GitHub / GitLab / Bitbucket via AWS CodeConnections** for new projects!* |
| **AWS CodeBuild** | **Build & Test**: Serverless runner that compiles code, runs tests, builds Docker images | Configured via **`buildspec.yml`** |
| **AWS CodeDeploy** | **Deploy**: Automates Rolling, Blue/Green, or Canary deployments to EC2, ECS, or Lambda | Configured via **`appspec.yml`** |
| **AWS CodePipeline** | **Orchestrator**: Connects Source -> Build -> Test -> Manual Approval -> Deploy end-to-end | Artifacts passed between stages via an **S3 Bucket** |

---

## 3. What is CodePipeline & CodePipeline Architecture?

**AWS CodePipeline** is the assembly line manager. Whenever you push code to GitHub (`main` branch), CodePipeline automatically wakes up, zips the code into S3, sends it to CodeBuild, waits for tests, and hands the output to CodeDeploy.

```mermaid
flowchart LR
    Dev["Developer (git push)"] --> Src["Source: GitHub (CodeConnections) / CodeCommit"]
    Src -->|"SourceArtifact.zip"| S3["S3 Artifact Bucket"]
    S3 --> Build["Build: AWS CodeBuild (buildspec.yml)"]
    Build -->|"BuildArtifact.zip / ECR Image"| S3
    S3 --> Approval["Optional Manual Approval (SNS Email)"]
    Approval --> Deploy["Deploy: AWS CodeDeploy (appspec.yml) / ECS / S3"]
    Deploy --> Target["Live EC2 / ECS / S3 Website"]
```

---

## 4. Demo: Deploying an Application Using AWS CodePipeline

This demo deploys a static/web app automatically whenever you push to GitHub (works with either an **S3 static site** in 3 minutes or **EC2 via CodeDeploy**).

### Starter Config Files Included
- Build instructions: [codepipeline/buildspec.yml](codepipeline/buildspec.yml)
- EC2 Deploy instructions: [codepipeline/appspec.yml](codepipeline/appspec.yml)

### Step-by-Step Walkthrough (S3 or EC2 Target)

1. **Prepare Your GitHub Repository**:
   - Ensure your repo has `index.html`, [buildspec.yml](codepipeline/buildspec.yml), and (if deploying to EC2) [appspec.yml](codepipeline/appspec.yml).
2. **Create a Destination (Choose Easy S3 or EC2)**:
   - *Easy option*: Create an S3 bucket `kunal-cicd-website-2026` (static website hosting enabled or behind CloudFront).
   - *EC2 option*: Launch an Amazon Linux EC2 instance with the **CodeDeploy Agent** installed + an IAM Role (`AmazonEC2RoleforAWSCodeDeploy` + `AmazonS3ReadOnlyAccess`), and create a CodeDeploy Application + Deployment Group targeting that EC2 tag.
3. **Create the Pipeline in AWS Console**:
   - Open **Developer Tools -> CodePipeline -> Create pipeline**.
   - Pipeline name: `hero-cicd-pipeline` -> Execution mode: **Queued** (or Superseded) -> Let AWS create a Service Role.
4. **Source Stage**:
   - Source provider: **GitHub (via GitHub App / CodeConnections)** -> Connect your GitHub account -> Pick repository & `main` branch.
5. **Build Stage**:
   - Build provider: **AWS CodeBuild -> Create project** -> Managed image (Amazon Linux / Ubuntu Standard) -> Uses `buildspec.yml` from repo root.
6. **Deploy Stage**:
   - *Easy option*: Deploy provider = **Amazon S3**, Bucket = `kunal-cicd-website-2026`, check **Extract file before deploy**.
   - *EC2 option*: Deploy provider = **AWS CodeDeploy**, select your Application & Deployment Group.
7. **Watch It Run!**:
   - Click **Create pipeline** -> Watch **Source -> Build -> Deploy** turn green!
   - Edit `index.html` locally -> `git push origin main` -> Within ~60 seconds, your live website updates automatically!

### Cleanup
- Delete the CodePipeline, CodeBuild project, S3 artifact bucket (`codepipeline-*`), and CodeDeploy app/EC2 instance.
