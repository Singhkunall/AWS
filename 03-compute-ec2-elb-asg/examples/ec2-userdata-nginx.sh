#!/bin/bash
# EC2 User Data script for Amazon Linux 2023
# Installs Nginx and displays the instance ID & AZ via IMDSv2
dnf update -y
dnf install -y nginx

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)

cat <<EOF > /usr/share/nginx/html/index.html
<!DOCTYPE html>
<html>
<head><title>AWS Zero to Hero</title></head>
<body style="font-family: sans-serif; text-align: center; margin-top: 50px;">
  <h1>Hello from AWS EC2!</h1>
  <p><strong>Instance ID:</strong> ${INSTANCE_ID}</p>
  <p><strong>Availability Zone:</strong> ${AZ}</p>
</body>
</html>
EOF

systemctl enable --now nginx
