# 🏗️ CCD Week 10 Interactive Lab: DevOps & Infrastructure as Code (Terraform on AWS)
**Cloud Computing Development (CRN 17561) · Level 6**  
**The British College Nepal (Leeds Beckett University) · Sudan Pudasaini**

```
Progress: [██████████████████] Step 3 of 3 (Final Step)
```

---

## 🚀 Step 3: Provision Live on AWS with Terraform (`plan` → `apply` → `destroy`)

### 1. Provision the Infrastructure
Make sure your AWS CLI credentials are configured (`aws configure` or `aws sts get-caller-identity`):
```bash
cd terraform
terraform init
terraform plan -var="student_name=<your-name>"
terraform apply -var="student_name=<your-name>"
```
Type `yes` when prompted. Copy the `instance_id` and `website_url` printed by Terraform!

### 2. Verify Live Web Server
Wait ~60 seconds for `user_data.sh` to install Nginx, then open `http://<public_ip>` in your browser (or `curl http://<public_ip>`). You should see **"Provisioned Automatically with Terraform on AWS EC2!"**.

### 3. Clean Up in One Command
```bash
terraform destroy -var="student_name=<your-name>"
```
Type `yes` to destroy the EC2 instance and security group completely. *(Never commit `terraform.tfstate` or `.terraform/`!)*

### 4. Record Evidence & Push
1. Fill out every `TODO` in [`AWS_DEPLOYMENT.md`](AWS_DEPLOYMENT.md).
2. Commit and push to `main`:
   ```bash
   git add AWS_DEPLOYMENT.md
   git commit -m "docs(step3): record Week 10 Terraform AWS apply/destroy evidence"
   git push origin main
   ```
3. Pull `main` when Actions completes!
