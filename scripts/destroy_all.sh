#!/usr/bin/env bash
# Single-command destroy script for ALL Terraform stacks + proof of cleanup.
set -euo pipefail
REGION="eu-central-1"
export PATH="$HOME/bin:$PATH"

echo "=== Destroying Kubernetes LoadBalancer service first (prevents lingering ELB) ==="
kubectl delete -f k8s/telemedicine.yaml --ignore-not-found=true || true

if [ -d "terraform/phase2_infra" ]; then
  echo "=== Destroying Phase 2 Infrastructure (EKS, RDS, NAT, Jump Server, VPC, ECR, SNS) ==="
  (cd terraform/phase2_infra && terraform destroy -auto-approve)
fi

if [ -d "terraform/phase3_oidc" ]; then
  echo "=== Destroying Phase 3 GitHub OIDC ==="
  (cd terraform/phase3_oidc && terraform destroy -auto-approve || true)
fi

echo "=== Removing Jump Server EC2 Key Pair ==="
aws ec2 delete-key-pair --region "$REGION" --key-name telemedicine-jump-key 2>/dev/null || true

if [ "${DESTROY_PHASE1_IAM:-false}" = "true" ] && [ -d "terraform/phase1_iam" ]; then
  echo "=== Destroying Phase 1 IAM & Budget ==="
  (cd terraform/phase1_iam && terraform destroy -auto-approve)
fi

echo ""
echo "=== PROOF OF CLEANUP (ALL SHOULD BE EMPTY) ==="
aws eks list-clusters --region "$REGION"
aws rds describe-db-instances --region "$REGION" --query 'DBInstances[*].[DBInstanceIdentifier,DBInstanceStatus]' --output table
aws ec2 describe-instances --region "$REGION" --filters Name=instance-state-name,Values=running,pending --query 'Reservations[*].Instances[*].[InstanceId,InstanceType]' --output table
aws ec2 describe-nat-gateways --region "$REGION" --filter Name=state,Values=available,pending --query 'NatGateways[*].[NatGatewayId,State]' --output table
