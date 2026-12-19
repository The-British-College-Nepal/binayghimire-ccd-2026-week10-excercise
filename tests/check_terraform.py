import argparse
from pathlib import Path
import re
import sys

TF_DIR = Path(__file__).resolve().parent.parent / "terraform"


def read_tf(name: str) -> str:
    path = TF_DIR / name
    if not path.is_file():
        print(f"❌ Missing file: terraform/{name}")
        sys.exit(1)
    return path.read_text(encoding="utf-8")


def check_step1(main_tf: str) -> list[str]:
    errors = []
    if not re.search(r'provider\s+"aws"', main_tf):
        errors.append('Missing `provider "aws"` block in terraform/main.tf')
    if not re.search(r'data\s+"aws_ami"\s+"ubuntu"', main_tf):
        errors.append('Missing `data "aws_ami" "ubuntu"` block in terraform/main.tf')
    if not re.search(r'resource\s+"aws_security_group"\s+"', main_tf):
        errors.append('Missing `resource "aws_security_group"` block in terraform/main.tf')
    if "22" not in main_tf or "80" not in main_tf:
        errors.append("Security group must allow inbound ports 22 (SSH) and 80 (HTTP)")
    return errors


def check_step2(main_tf: str, outputs_tf: str) -> list[str]:
    errors = check_step1(main_tf)
    if not re.search(r'resource\s+"aws_instance"\s+"', main_tf):
        errors.append('Missing `resource "aws_instance"` block in terraform/main.tf')
    if "user_data" not in main_tf:
        errors.append("aws_instance must attach user_data (e.g. file(\"${path.module}/user_data.sh\"))")
    for out_name in ("instance_id", "public_ip", "website_url"):
        if not re.search(rf'output\s+"{out_name}"', outputs_tf):
            errors.append(f'Missing `output "{out_name}"` in terraform/outputs.tf')
    return errors


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--step", type=int, choices=[1, 2], required=True)
    args = parser.parse_args()

    main_tf = read_tf("main.tf")
    outputs_tf = read_tf("outputs.tf")
    errors = check_step1(main_tf) if args.step == 1 else check_step2(main_tf, outputs_tf)

    if errors:
        for err in errors:
            print(f"❌ {err}")
        sys.exit(1)

    print(f"✅ Terraform Step {args.step} structural checks passed!")


if __name__ == "__main__":
    main()
