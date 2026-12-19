#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
STEP_FILE="$REPO_ROOT/.github/current_step.txt"
STEPS_DIR="$REPO_ROOT/.github/steps"
README_FILE="$REPO_ROOT/README.md"

cd "$REPO_ROOT"

CURRENT_STEP="1"
if [ -f "$STEP_FILE" ]; then
  CURRENT_STEP=$(tr -d '[:space:]' < "$STEP_FILE")
fi

BRANCH_NAME="${GITHUB_REF_NAME:-$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)}"

echo "============================================================"
echo "🤖 CCD Week 10 Evaluator — Terraform IaC on AWS EC2"
echo "   Current Step: $CURRENT_STEP | Branch: $BRANCH_NAME"
echo "============================================================"

ADVANCED=false
NEXT_STEP=""

if [ "$CURRENT_STEP" = "1" ]; then
  echo "🔍 Evaluating Step 1: Provider, AMI Lookup & Security Group..."
  terraform -chdir=terraform init -backend=false -input=false
  terraform -chdir=terraform validate
  python3 tests/check_terraform.py --step 1
  echo "✅ Step 1 passed!"
  if [ "$BRANCH_NAME" = "main" ]; then
    echo "2" > "$STEP_FILE"
    cp "$STEPS_DIR/step-2.md" "$README_FILE"
    ADVANCED=true
    NEXT_STEP="Step 2: EC2 Instance & Outputs"
  else
    echo "ℹ️  Passed on '$BRANCH_NAME'. Merge into 'main' and push to unlock Step 2."
  fi

elif [ "$CURRENT_STEP" = "2" ]; then
  echo "🔍 Evaluating Step 2: EC2 Resource, Outputs & Formatting..."
  terraform -chdir=terraform fmt -check
  terraform -chdir=terraform init -backend=false -input=false
  terraform -chdir=terraform validate
  python3 tests/check_terraform.py --step 2
  echo "✅ Step 2 passed!"
  if [ "$BRANCH_NAME" = "main" ]; then
    echo "3" > "$STEP_FILE"
    cp "$STEPS_DIR/step-3.md" "$README_FILE"
    ADVANCED=true
    NEXT_STEP="Step 3: Live Terraform Apply & Destroy"
  else
    echo "ℹ️  Passed on '$BRANCH_NAME'. Merge into 'main' and push to unlock Step 3."
  fi

elif [ "$CURRENT_STEP" = "3" ]; then
  echo "🔍 Evaluating Step 3: AWS Terraform Evidence..."
  terraform -chdir=terraform fmt -check
  terraform -chdir=terraform init -backend=false -input=false
  terraform -chdir=terraform validate
  python3 tests/check_terraform.py --step 2
  if [ ! -f "AWS_DEPLOYMENT.md" ] || grep -qi "TODO" AWS_DEPLOYMENT.md; then
    echo "❌ Please replace all TODO placeholders in AWS_DEPLOYMENT.md."
    exit 1
  fi
  if [ "$(wc -l < AWS_DEPLOYMENT.md)" -lt 12 ]; then
    echo "❌ AWS_DEPLOYMENT.md looks incomplete."
    exit 1
  fi
  echo "✅ Step 3 verified!"
  if [ "$BRANCH_NAME" = "main" ]; then
    echo "completed" > "$STEP_FILE"
    cp "$STEPS_DIR/completed.md" "$README_FILE"
    ADVANCED=true
    NEXT_STEP="Exercise Completed"
  fi

else
  echo "🎉 Lab already completed. Running full validation..."
  terraform -chdir=terraform fmt -check
  terraform -chdir=terraform init -backend=false -input=false
  terraform -chdir=terraform validate
  python3 tests/check_terraform.py --step 2
fi

if [ "$ADVANCED" = "true" ]; then
  git config user.name "github-actions[bot]"
  git config user.email "github-actions[bot]@users.noreply.github.com"
  git add "$README_FILE" "$STEP_FILE"
  git commit -m "🤖 [CCD Lab] Advance to $NEXT_STEP [skip ci]"
  git push origin main
  echo "✅ Advanced to: $NEXT_STEP"
fi
