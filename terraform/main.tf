# TODO (Step 1): Add:
# 1. provider "aws" { region = var.aws_region }
# 2. data "aws_ami" "ubuntu" { ... } (Canonical Ubuntu 22.04 LTS HVM EBS)
# 3. resource "aws_security_group" "web_sg" { ... } (ingress TCP 22 & 80, egress all)

# TODO (Step 2): Add:
# 4. resource "aws_instance" "web_server" { ... } referencing var.instance_type,
#    data.aws_ami.ubuntu.id, aws_security_group.web_sg.id, and file("user_data.sh").
