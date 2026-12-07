# Amazon Redshift — Data Warehouse Guide & Demo

> **One-Line Summary**: **Amazon Redshift** is AWS's petabyte-scale **OLAP Data Warehouse**—built to run fast SQL analytics over billions of rows (sales trends, BI dashboards), not single-user checkout transactions.

---

## 1. OLTP (RDS) vs OLAP (Redshift)

| Feature | Amazon RDS / Aurora (OLTP) | Amazon Redshift (OLAP) |
| :--- | :--- | :--- |
| **Purpose** | Day-to-day app transactions (*"Insert 1 order"*) | Historical analytics (*"Total revenue by country over 5 years"*) |
| **Storage Layout** | Row-oriented (fast reading/writing 1 full row) | **Columnar** (only reads the 2–3 columns you `SELECT`!) |
| **Query Speed on Billions of Rows** | Slow (scans whole rows) | **Blazing fast** (MPP parallel processing + compression) |

---

## 2. Redshift Architecture

```mermaid
flowchart LR
    BI["BI Tools (QuickSight, Tableau, SQL Client)"] --> Leader["Leader Node (SQL Parsing & Query Plan)"]
    Leader --> C1["Compute Node 1 (Slices + Local SSD/S3)"]
    Leader --> C2["Compute Node 2 (Slices + Local SSD/S3)"]
    S3["Amazon S3 (Data Lake)"] -->|"COPY / Redshift Spectrum"| C1
    S3 -->|"COPY / Redshift Spectrum"| C2
```

- **Leader Node**: Receives SQL queries from your app/BI tool, builds the execution plan, and merges final results.
- **Compute Nodes**: Store data in columnar slices and run aggregations in parallel (**MPP — Massively Parallel Processing**).
- **Redshift Serverless** *(Recommended for beginners/spiky analytics)*: No clusters or nodes to size—pay only per second of RPU compute when queries run!
- **Redshift Spectrum**: Query Parquet/CSV files sitting directly inside **Amazon S3** without loading them into Redshift tables first.

---

## 3. Demo: Setting Up a Redshift Data Warehouse & Loading Data from S3

> **Cost Note**: Redshift Serverless offers a **$300 Free Trial credit** for new users (check Billing first), and charges only when queries run. **Always delete your Workgroup/Namespace after the demo!**

### Step 1: Prepare Sample CSV Data in S3
Create a file `sales.csv`:
```csv
order_id,product,category,amount,region
1,Laptop,Electronics,1200.50,APAC
2,Headphones,Electronics,150.00,US
3,Desk Chair,Furniture,320.00,EU
4,Monitor,Electronics,450.00,APAC
```
Upload it to a private S3 bucket:
```bash
aws s3 mb s3://kunal-redshift-demo-2026 --region ap-south-1
aws s3 cp sales.csv s3://kunal-redshift-demo-2026/raw/sales.csv
```

### Step 2: Create an IAM Role for Redshift to Read S3
1. Open **IAM -> Roles -> Create role**.
2. Trusted entity: **AWS service** -> Use case: **Redshift -> Redshift - Customizable**.
3. Attach policy: `AmazonS3ReadOnlyAccess` (for demo; scope to your specific bucket in production).
4. Name it `RedshiftS3ReadRole` and copy its ARN.

### Step 3: Launch Redshift Serverless Warehouse
1. Open **AWS Console -> Amazon Redshift -> Redshift Serverless**.
2. Click **Create workgroup** (or **Use default settings**):
   - Namespace name: `hero-namespace`
   - Workgroup name: `hero-workgroup`
   - Associate IAM Role: select `RedshiftS3ReadRole` (set as default).
3. Wait ~2–3 minutes until status is **Available**.

### Step 4: Run SQL in Redshift Query Editor v2
Click **Query data** -> Connect to `hero-workgroup` -> `dev` database, and run:

```sql
-- 1. Create the analytics table
CREATE TABLE sales_orders (
    order_id   INT,
    product    VARCHAR(100),
    category   VARCHAR(50),
    amount     DECIMAL(10, 2),
    region     VARCHAR(20)
);

-- 2. Bulk load parallel data from S3 using COPY (much faster than INSERT!)
COPY sales_orders
FROM 's3://kunal-redshift-demo-2026/raw/sales.csv'
IAM_ROLE default
FORMAT AS CSV
IGNOREHEADER 1;

-- 3. Run an OLAP analytical query
SELECT region, category, COUNT(*) AS total_orders, SUM(amount) AS total_revenue
FROM sales_orders
GROUP BY region, category
ORDER BY total_revenue DESC;
```

### Step 5: Cleanup (Crucial!)
1. Redshift Serverless -> Delete `hero-workgroup` -> Delete `hero-namespace`.
2. Empty & delete `s3://kunal-redshift-demo-2026`.
3. Delete `RedshiftS3ReadRole` in IAM.
