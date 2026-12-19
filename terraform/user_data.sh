#!/bin/bash
set -e
apt-get update -y
apt-get install -y nginx
cat <<'HTML' > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>CCD Week 10 · Terraform on AWS EC2</title>
</head>
<body style="font-family: sans-serif; background: #0f172a; color: #f8fafc; padding: 40px;">
  <h1>Provisioned Automatically with Terraform on AWS EC2!</h1>
  <p>Cloud Computing Development (CRN 17561) · Week 10 IaC Lab</p>
</body>
</html>
HTML
systemctl enable nginx
systemctl restart nginx
