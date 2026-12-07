# AWS Important Ports, Limits & Numbers to Memorize

## Common Network Ports
| Port | Protocol | Service |
| :--- | :--- | :--- |
| `22` | TCP | SSH / SFTP *(prefer SSM Session Manager instead!)* |
| `53` | TCP/UDP | DNS (Route 53) |
| `80` | TCP | HTTP |
| `443` | TCP | HTTPS / TLS |
| `1433` | TCP | Microsoft SQL Server |
| `1521` | TCP | Oracle Database |
| `2049` | TCP | NFS (**Amazon EFS**) |
| `3306` | TCP | MySQL / MariaDB / Aurora MySQL |
| `3389` | TCP | Windows RDP |
| `5432` | TCP | PostgreSQL / Aurora PostgreSQL |
| `6379` | TCP | Redis (ElastiCache) |
| `11211` | TCP | Memcached (ElastiCache) |

## Key AWS Service Numbers & Quotas
- **VPC**: Max CIDR `/16` (65,536 IPs); Min CIDR `/28` (16 IPs); **5 IPs reserved** per subnet.
- **S3**: Max single object = **5 TB**; Single PUT max = **5 GB** (use Multipart Upload > 100 MB, required > 5 GB); Durability = **11 nines (99.999999999%)**.
- **Lambda**: Timeout max = **15 minutes (900s)**; Memory = **128 MB – 10,240 MB**; Default concurrency = **1,000**; Zip limit = **50 MB** (250 MB unzipped), Container image = **10 GB**.
- **SQS**: Message size max = **256 KB** (use S3 Extended Client for up to 2 GB); Long polling max = **20 seconds**; Retention = **1 min – 14 days** (default 4 days); Visibility timeout = **0s – 12 hours** (default 30s).
- **DynamoDB**: Max item size = **400 KB**; LSI max = **5** (creation time only); GSI max = **20**; 1 RCU = 4 KB; 1 WCU = 1 KB.
- **IAM**: Max managed policies per Role/User = **10** (soft limit up to 20); STS `AssumeRole` session = **15 min – 12 hours**.
- **EC2 Spot**: Reclaim interruption notice = **2 minutes**.
- **CloudWatch**: Standard metric resolution = **1 min**; High-resolution = **1 sec**; Billing metrics live only in **`us-east-1`**.
- **ACM Certificates for CloudFront**: Must be requested in **`us-east-1`**.
