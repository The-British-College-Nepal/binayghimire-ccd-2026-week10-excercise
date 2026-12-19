# 🏗️ CCD Week 10 Interactive Lab: DevOps & Infrastructure as Code (Terraform on AWS)
**Cloud Computing Development (CRN 17561) · Level 6**  
**The British College Nepal (Leeds Beckett University) · Sudan Pudasaini**

```
Progress: [██████░░░░░░░░░░░░] Step 1 of 3 (In Progress)
```

---

> [!IMPORTANT]
> ### 🏷️ Repository Creation & Naming Convention
> 1. Click **"Use this template"** ➡️ **"Create a new repository"**.
> 2. **Owner:** **`The-British-College-Nepal`** (or your own GitHub account).
> 3. **Repository Name:**
>    ```text
>    <your-name>-ccd-2026-week10-exercise
>    ```
> 4. **Visibility:** **Public** → click **"Create repository"**, then clone:
>    ```bash
>    git clone https://github.com/The-British-College-Nepal/<your-name>-ccd-2026-week10-exercise.git
>    cd <your-name>-ccd-2026-week10-exercise
>    ```

---

## 🎯 Lab Overview
Instead of clicking AWS Console menus manually, in this **IaC (Infrastructure as Code)** lab you will define a **self-bootstrapping AWS EC2 Nginx web server** using **HashiCorp Terraform**, validate it in CI, provision it on AWS with one command, and tear it down cleanly with `terraform destroy`.

---

## 📝 Step 1: Configure AWS Provider, Ubuntu AMI Data Source & Security Group

1. Run `./start_exercise.sh` (or create branch `feature/step1-terraform-network`).
2. Open [`terraform/main.tf`](terraform/main.tf) and add:
   ```hcl
   provider "aws" {
     region = var.aws_region
   }

   data "aws_ami" "ubuntu" {
     most_recent = true
     owners      = ["099720109477"] # Canonical

     filter {
       name   = "name"
       values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
     }
   }

   resource "aws_security_group" "web_sg" {
     name        = "${var.student_name}-ccd-web-sg"
     description = "Allow SSH and HTTP inbound traffic"

     ingress {
       from_port   = 22
       to_port     = 22
       protocol    = "tcp"
       cidr_blocks = ["0.0.0.0/0"]
     }

     ingress {
       from_port   = 80
       to_port     = 80
       protocol    = "tcp"
       cidr_blocks = ["0.0.0.0/0"]
     }

     egress {
       from_port   = 0
       to_port     = 0
       protocol    = "-1"
       cidr_blocks = ["0.0.0.0/0"]
     }
   }
   ```
3. **Validate locally:**
   ```bash
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   python3 tests/check_terraform.py --step 1
   ```
4. **Commit, Merge to `main` & Push:**
   ```bash
   git add terraform/main.tf
   git commit -m "feat(step1): add AWS provider, Ubuntu AMI lookup, and security group"
   git checkout main
   git merge feature/step1-terraform-network
   git push origin main
   ```
5. Pull `main` after GitHub Actions passes to unlock **Step 2**!
