# AWS CloudFront (CDN) — Complete Guide & Demo

> **One-Line Summary**: **Amazon CloudFront** is AWS's global **Content Delivery Network (CDN)**—it caches your website, images, videos, and APIs at **450+ Edge Locations** worldwide so users load content from a server near their city in milliseconds instead of waiting for a distant origin server.

---

## 1. How AWS CloudFront Delivers Content

```mermaid
sequenceDiagram
    participant User as User (London)
    participant Edge as CloudFront Edge (London)
    participant S3 as Origin: S3 / ALB (Mumbai ap-south-1)

    User->>Edge: GET /poster.jpg (Request 1 - Cache MISS)
    Edge->>S3: Fetch /poster.jpg over AWS Private Backbone
    S3-->>Edge: Return poster.jpg (cached for TTL)
    Edge-->>User: Deliver poster.jpg

    User->>Edge: GET /poster.jpg (Request 2 - Cache HIT!)
    Edge-->>User: Delivered in ~10ms directly from Edge!
```

1. User requests `https://cdn.example.com/poster.jpg`.
2. DNS routes the user to the **nearest CloudFront Edge Location**.
3. **Cache Hit**: If cached and not expired (within **TTL**), CloudFront responds immediately!
4. **Cache Miss**: CloudFront fetches it from your **Origin** (S3, ALB, EC2, or custom HTTP server), caches a copy at the Edge, and serves the user.

---

## 2. CloudFront Applications & Key Features

### Common Applications
- **Static Websites & SPAs**: React/Next.js/HTML/CSS/JS hosted privately in S3 + served globally over HTTPS.
- **Media & Video Streaming**: Movies, trailers, live sports (HLS/DASH) with high throughput and low buffering.
- **Dynamic API Acceleration**: Even uncacheable API calls (`POST /checkout`) run faster because CloudFront terminates TLS near the user and keeps persistent connections over AWS's private fiber backbone to your ALB.
- **Security at the Edge**: Built-in **AWS Shield Standard** (DDoS protection) + **AWS WAF** + **Origin Access Control (OAC)** so your S3 bucket stays 100% private.

### Key Terms to Know
- **Origin**: Where the real files live (`S3 Bucket`, `ALB`, `EC2`).
- **Distribution**: Your CloudFront configuration (gives you a URL like `d111111abcdef8.cloudfront.net`).
- **Cache Behavior**: Rules by URL path (e.g., `/images/*` cached for 30 days; `/api/*` caching disabled).
- **Invalidation**: Force CloudFront to clear cached files early when you deploy urgent updates (first `1,000` paths/month are free!).
- **Geo-Restriction**: Whitelist or blacklist countries for licensing/compliance.

---

## 3. Demo: Create an AWS CloudFront Distribution (S3 + OAC)

1. **Create a Private S3 Bucket & Upload `index.html`**:
   - Create bucket `kunal-cf-origin-2026` with **Block all public access = ON**.
   - Upload a simple `index.html` (`<h1>Served via CloudFront Edge!</h1>`).
2. **Create CloudFront Distribution**:
   - Open **CloudFront -> Create distribution**.
   - **Origin domain**: Select `kunal-cf-origin-2026.s3.<region>.amazonaws.com`.
   - **Origin access**: Select **Origin access control settings (recommended)** -> **Create new OAC**.
   - **Viewer protocol policy**: **Redirect HTTP to HTTPS**.
   - **Web Application Firewall (WAF)**: Do not enable security protections (for free learning demo).
   - **Default root object**: Type `index.html` *(very important so `/` loads `index.html`!)*.
   - Click **Create distribution**.
3. **Apply the S3 Bucket Policy**:
   - CloudFront displays a yellow banner: **"The S3 bucket policy needs to be updated"** -> Click **Copy policy**.
   - Go to your S3 Bucket -> **Permissions -> Bucket policy -> Edit** -> Paste and Save.
4. **Test**:
   - Wait ~3–5 minutes until CloudFront status is **Enabled**.
   - Open `https://<your-id>.cloudfront.net` -> Your page loads over HTTPS!
   - Try opening the direct S3 URL -> **Access Denied** (proving S3 is 100% private and only CloudFront can read it!).
   - Inspect response headers (`curl -I https://<your-id>.cloudfront.net`): look for `X-Cache: Hit from cloudfront` on the 2nd request!
5. **Test Cache Invalidation**:
   - Update `index.html` in S3 -> CloudFront -> **Invalidations -> Create invalidation** -> `/index.html`.
6. **Cleanup**: Disable the distribution -> wait ~3 mins -> Delete distribution -> Empty & delete the S3 bucket.
