# 🏗️ CCD Week 10 Interactive Lab: DevOps & Infrastructure as Code (Terraform on AWS)
**Cloud Computing Development (CRN 17561) · Level 6**  
**The British College Nepal (Leeds Beckett University) · Sudan Pudasaini**

```
Progress: [████████████░░░░░░] Step 2 of 3 (In Progress)
```

---

## 🎉 Step 1 Complete! Now Define the EC2 Web Server Resource & Outputs

---

## 📝 Step 2: Add `aws_instance` (`user_data.sh`) & Terraform Outputs

1. Pull `main` and create your Step 2 branch:
   ```bash
   git pull origin main
   git checkout -b feature/step2-ec2-instance
   ```
2. Open [`terraform/main.tf`](terraform/main.tf) and append the `aws_instance` resource:
   ```hcl
   resource "aws_instance" "web_server" {
     ami                    = data.aws_ami.ubuntu.id
     instance_type          = var.instance_type
     vpc_security_group_ids = [aws_security_group.web_sg.id]
     user_data              = file("${path.module}/user_data.sh")

     tags = {
       Name = "${var.student_name}-ccd-week10-web"
     }
   }
   ```
3. Open [`terraform/outputs.tf`](terraform/outputs.tf) and define the 3 required outputs:
   ```hcl
   output "instance_id" {
     value = aws_instance.web_server.id
   }

   output "public_ip" {
     value = aws_instance.web_server.public_ip
   }

   output "website_url" {
     value = "http://${aws_instance.web_server.public_ip}"
   }
   ```
4. **Format & Validate locally:**
   ```bash
   terraform -chdir=terraform fmt
   terraform -chdir=terraform validate
   python3 tests/check_terraform.py --step 2
   ```
5. **Commit, Merge to `main` & Push:**
   ```bash
   git add terraform/main.tf terraform/outputs.tf
   git commit -m "feat(step2): define EC2 web_server resource and Terraform outputs"
   git checkout main
   git merge feature/step2-ec2-instance
   git push origin main
   ```
6. Pull `main` after Actions passes to unlock **Step 3 (Live `terraform apply` & `destroy`)**!
