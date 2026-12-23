# Phase 5: Monitoring, HPA Scaling, Pod-Kill Recovery & Terraform Cleanup Script

Write-Host "=== 1. Baseline Pods & HPA ===" -ForegroundColor Cyan
kubectl get pods
kubectl get hpa

Write-Host "`n=== 2. Failure-Recovery Test: Kill a Pod & Watch Auto-Recovery ===" -ForegroundColor Cyan
$pod = kubectl get pods -l app=telemetry-api -o jsonpath="{.items[0].metadata.name}"
Write-Host "Deleting pod: $pod"
kubectl delete pod $pod
Start-Sleep -Seconds 5
kubectl get pods -l app=telemetry-api

Write-Host "`n=== 3. Horizontal Scaling Test (Load Generator) ===" -ForegroundColor Cyan
Write-Host "Run: kubectl run load-gen --rm -i --tty --image=busybox -- /bin/sh -c 'while true; do wget -q -O- http://telemetry-api:8001/health; done'"
Write-Host "Then watch HPA scale out: kubectl get hpa -w"

Write-Host "`n=== 4. Single-Command Cleanup (Run after capturing all screenshots!) ===" -ForegroundColor Yellow
Write-Host "cd terraform\phase2_infra; terraform destroy -auto-approve"
Write-Host "cd ..\phase3_oidc; terraform destroy -auto-approve"
Write-Host "cd ..\phase1_iam; terraform destroy -auto-approve"
Write-Host "`n=== 5. Proof of Cleanup ===" -ForegroundColor Cyan
Write-Host "aws eks list-clusters --region eu-central-1"
Write-Host "aws rds describe-db-instances --region eu-central-1"
Write-Host "aws ec2 describe-instances --region eu-central-1 --filters Name=instance-state-name,Values=running"
