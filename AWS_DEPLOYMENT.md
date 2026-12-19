# Week 10 Terraform AWS EC2 Provisioning Evidence

Evidence for defining an EC2 Nginx web server in Terraform HCL, provisioning it live on AWS with `terraform plan` and `terraform apply`, verifying the website served through `user_data.sh`, and removing all resources with `terraform destroy`.

- **Student Name:** Binay Ghimire
- **Student ID:** c7576087
- **AWS Region:** ap-southeast-2
- **Terraform Output `instance_id`:** i-02170c62c13eebf94
- **Terraform Output `website_url`:** http://54.66.218.136
- **Cleanup Confirmed (`terraform destroy` Complete):** Yes
- **Public IP:** 54.66.218.136
- **Security Group ID:** sg-03c6888c6427ee919 (`binayghimire-ccd-web-sg`)
- **AMI:** ami-0f648da0ba12fabbf (Canonical Ubuntu 22.04 LTS, `ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*`)
- **Instance Type Applied:** t3.micro (see the Free Tier note in Reflection 1)

Two deliberate variable overrides were used instead of the file defaults. The region was set to `ap-southeast-2` because this AWS Academy account denies EC2 calls in `us-east-1` (proven by an `UnauthorizedOperation` explicit-deny response from `ec2:DescribeVpcs`), and `ap-southeast-2` is the account home region used in Weeks 8 and 9. The instance type was set to `t3.micro` for the Free Tier reason explained below. The Terraform code itself is unchanged from the lab specification.

## Reflection & Observations

### 1. `terraform plan` and `terraform apply` summary

The provisioning commands were run from the repository root:

```bash
terraform -chdir=terraform init
terraform -chdir=terraform plan -input=false -var="student_name=binayghimire" -var="aws_region=ap-southeast-2"
terraform -chdir=terraform apply -auto-approve -input=false -var="student_name=binayghimire" -var="aws_region=ap-southeast-2" -var="instance_type=t3.micro"
```

The first plan ended with `Plan: 2 to add, 0 to change, 0 to destroy.` — one `aws_security_group.web_sg` allowing inbound TCP 22 and 80 plus unrestricted egress, and one `aws_instance.web_server` using the Canonical Ubuntu AMI from the data source. The saved plan was applied with `terraform apply tfplan`. The security group was created successfully (`sg-03c6888c6427ee919`), but `RunInstances` then rejected the default `t2.micro` with `InvalidParameterCombination: The specified instance type is not eligible for Free Tier`. Checking `aws ec2 describe-instance-types` with `free-tier-eligible=true` for `ap-southeast-2` showed the eligible micro types were `t3.micro`, `t4g.micro`, `t8i.micro` and `t9g.micro`, so the apply was repeated with `-var="instance_type=t3.micro"` (`t3.micro` is x86_64, matching the amd64 AMI; the `t4g`/`t8i`/`t9g` types are ARM). The second plan showed `Plan: 1 to add, 0 to change, 0 to destroy.`, the instance was created in 17 seconds, and apply completed with `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.` Together the two applies created the same 2 resources the first plan promised.

Terraform printed these outputs after apply:

```text
instance_id = "i-02170c62c13eebf94"
public_ip = "54.66.218.136"
website_url = "http://54.66.218.136"
```

`terraform output -json` returned the same three values. Verification was by polling the site, since `user_data.sh` needs time to boot and install Nginx:

```bash
curl -s http://54.66.218.136/
```

The first connection attempts failed while the instance was still booting, then the request returned HTTP 200 with `<h1>Provisioned Automatically with Terraform on AWS EC2!</h1>`. `aws ec2 describe-instances` confirmed the instance was `running`, type `t3.micro`, AMI `ami-0f648da0ba12fabbf`, public IP `54.66.218.136`.

### 2. Role of `terraform.tfstate` and why it must never be committed

`terraform.tfstate` is Terraform's record of the real AWS resources it manages: each resource's ID (for example this instance and security group), attribute values, and dependencies, plus a serial number and lineage. On every run Terraform refreshes this state from AWS and compares it with the configuration, which is how `plan` can work out whether to add, change, or destroy anything. Without an intact state file Terraform loses track of what it created.

The state file must never be committed to GitHub for three reasons. It can contain sensitive attribute values and account or resource identifiers that should not be published, and Git history keeps committed content permanently even if it is deleted later. Sharing one state file through Git also causes conflicts when two people apply at once, since the serial number increments on every change. Finally, a stale or corrupted committed state would mislead the next `plan`. The repository `.gitignore` therefore excludes `*.tfstate`, `*.tfstate.*`, `.terraform/` and `*.tfvars`. For a team, the state would instead live in a remote backend such as an S3 bucket with locking, never in Git.

### 3. Why `user_data.sh` removed the need to SSH in and install Nginx manually

Terraform attaches the script with `user_data = file("${path.module}/user_data.sh")` on `aws_instance.web_server`. EC2 runs that script as root through cloud-init on first boot: it updates packages with `apt-get`, installs Nginx, writes `index.html` into `/var/www/html`, then enables and restarts the Nginx service. The server is therefore fully configured by the time it accepts traffic, with no SSH key pair, no interactive login, and no manual `apt` commands to repeat or mistype. Because the script lives in Git with the rest of the configuration, every fresh `terraform apply` after a destroy produces exactly the same working web server. In this run that is visible in the verification above: the site started failing connections while the script ran, then served the Terraform heading without anyone connecting to the instance.

### 4. Console clicks (Week 2) versus Terraform HCL (Week 10)

In Week 2 the EC2 web server was built by clicking through the AWS Console: choosing an AMI, instance type, key pair and security group ports in a visual wizard, then connecting over SSH to install software by hand. That works once, but nothing records the exact choices, a second server built the same way can drift, and tearing everything down means remembering to find and delete each item manually — an easy way to leave a forgotten security group or running instance billing quietly.

The Terraform version declares the desired end state in HCL instead: provider, AMI data source, security group rules, instance, `user_data`, and outputs are all text in Git. `terraform plan` shows a reviewable diff of 2 resources to add before anything is created, `terraform fmt` and `terraform validate` catch mistakes locally and in CI before any AWS call, and `terraform apply` / `terraform destroy` create or remove the whole stack in one command with the IDs returned as outputs. The trade-offs are that the learner must understand HCL, providers and the state file, and the default local backend suits one person rather than a team. For repeatability, review and clean teardown, the code approach is clearly stronger.

### 5. How `terraform destroy` removal was verified

Cleanup was one command with the same variables:

```bash
terraform -chdir=terraform destroy -auto-approve -input=false -var="student_name=binayghimire" -var="aws_region=ap-southeast-2" -var="instance_type=t3.micro"
```

Its plan showed `Plan: 0 to add, 0 to change, 2 to destroy.`, ending with `Destroy complete! Resources: 2 destroyed.` after terminating the instance and deleting the security group. Removal was then checked directly in AWS rather than trusted from the Terraform message: `aws ec2 describe-instances` for `i-02170c62c13eebf94` reported state `terminated`, `aws ec2 describe-security-groups` by ID `sg-03c6888c6427ee919` returned `InvalidGroup.NotFound` and a name filter for `binayghimire-ccd-web-sg` returned an empty list, `terraform state list` showed no managed resources, and `curl` to `http://54.66.218.136/` returned HTTP 000. Both resources therefore no longer exist and cannot incur further charges.
