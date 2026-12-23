#!/usr/bin/env bash
# Single-command Phase 2 + 5 helper for AWS CloudShell (eu-central-1)
# WARNING: Creates paid AWS resources (EKS, RDS, NAT GW, EC2 Jump Server).
# Run scripts/destroy_all.sh immediately after capturing screenshots to protect your $12.53 credits!
set -euo pipefail

REGION="eu-central-1"
export PATH="$HOME/bin:$PATH"

if ! command -v terraform >/dev/null 2>&1; then
  echo "[1/6] Installing Terraform 1.9.8 into ~/bin..."
  mkdir -p "$HOME/bin"
  curl -sL https://releases.hashicorp.com/terraform/1.9.8/terraform_1.9.8_linux_amd64.zip -o /tmp/tf.zip
  unzip -o /tmp/tf.zip -d "$HOME/bin" >/dev/null
  rm -f /tmp/tf.zip
fi

echo "[2/6] Generating ephemeral SSH key & detecting CloudShell IP..."
if [ ! -f "$HOME/.ssh/telemed_jump" ]; then
  ssh-keygen -t rsa -b 2048 -f "$HOME/.ssh/telemed_jump" -N "" -q
fi
MY_IP="$(curl -s https://checkip.amazonaws.com)/32"
echo "CloudShell IP: $MY_IP"

echo "[3/6] Uploading Jump Server public key (if not already present)..."
aws ec2 import-key-pair \
  --region "$REGION" \
  --key-name telemedicine-jump-key \
  --public-key-material "fileb://$HOME/.ssh/telemed_jump.pub" 2>/dev/null || echo "Key pair already exists."

echo "[4/6] Applying Terraform Phase 2 Infrastructure (takes ~12-15 minutes)..."
cd terraform/phase2_infra
terraform init
terraform apply -auto-approve -var="admin_cidr=$MY_IP" -var="ssh_key_name=telemedicine-jump-key"

RDS_ENDPOINT="$(terraform output -raw rds_endpoint)"
JUMP_IP="$(terraform output -raw jump_server_public_ip)"
EKS_NAME="$(terraform output -raw eks_cluster_name)"
SNS_ARN="$(terraform output -raw sns_topic_arn)"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
ECR_URL="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
cd ../..

echo "[5/6] Verifying RDS is NOT publicly reachable from CloudShell..."
if timeout 4 bash -c "</dev/tcp/${RDS_ENDPOINT}/5432" 2>/dev/null; then
  echo "WARNING: RDS was reachable directly!"
else
  echo "PASS: RDS port 5432 is blocked from public internet (timeout)."
fi

echo "[6/6] Building & pushing Docker images to ECR and deploying to EKS..."
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$ECR_URL"
docker build -t "$ECR_URL/telemedicine-client:latest" apps/client
docker build -t "$ECR_URL/telemedicine-consultation:latest" apps/consultation-api
docker build -t "$ECR_URL/telemedicine-telemetry:latest" apps/telemetry-api
docker push "$ECR_URL/telemedicine-client:latest"
docker push "$ECR_URL/telemedicine-consultation:latest"
docker push "$ECR_URL/telemedicine-telemetry:latest"

aws eks update-kubeconfig --name "$EKS_NAME" --region "$REGION"

# Fetch DB credentials from Secrets Manager WITHOUT printing the password
DB_USER="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id telemedicine/db/credentials --query SecretString --output text | python3 -c 'import sys,json; print(json.load(sys.stdin)["username"])')"
DB_PASS="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id telemedicine/db/credentials --query SecretString --output text | python3 -c 'import sys,json; print(json.load(sys.stdin)["password"])')"
DB_NAME="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id telemedicine/db/credentials --query SecretString --output text | python3 -c 'import sys,json; print(json.load(sys.stdin)["dbname"])')"

kubectl create secret generic db-creds \
  --from-literal=DB_HOST="$RDS_ENDPOINT" \
  --from-literal=DB_NAME="$DB_NAME" \
  --from-literal=DB_USER="$DB_USER" \
  --from-literal=DB_PASS="$DB_PASS" \
  --dry-run=client -o yaml | kubectl apply -f -
unset DB_PASS

sed -e "s|<ECR_URL>|$ECR_URL|g" -e "s|<SNS_TOPIC_ARN>|$SNS_ARN|g" k8s/telemedicine.yaml | kubectl apply -f -

echo ""
echo "=== DONE! Next Steps ==="
echo "1. Initialize mock DB via Jump Server ONLY:"
echo "   scp -i ~/.ssh/telemed_jump apps/db/init.sql ec2-user@${JUMP_IP}:~/"
echo "   ssh -i ~/.ssh/telemed_jump ec2-user@${JUMP_IP} 'sudo dnf install -y postgresql15 && psql -h ${RDS_ENDPOINT} -U ${DB_USER} -d ${DB_NAME} -f ~/init.sql'"
echo "2. Check LoadBalancer URL: kubectl get svc telemedicine-client"
echo "3. Run pod-kill test: kubectl delete pod -l app=telemetry-api --wait=false && sleep 5 && kubectl get pods"
echo "4. Destroy EVERYTHING when done: bash scripts/destroy_all.sh"
