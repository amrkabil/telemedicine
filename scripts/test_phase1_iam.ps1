# Phase 1 IAM Verification Script (Allowed & Denied Access Tests)
# Prerequisites:
# 1. Configure AWS CLI profiles (using temporary MFA session credentials, NEVER root keys):
#    - student-webrtc
#    - student-telemetry
#    - student-dba
# 2. Run this script and capture screenshots of both ALLOWED and DENIED outputs for Step 1 of the Word Guide.

Write-Host "=== 1. WebRTC & Consultation Role Tests ===" -ForegroundColor Cyan
Write-Host "[ALLOWED] List EKS clusters:"
aws eks list-clusters --region eu-central-1 --profile student-webrtc

Write-Host "[DENIED] Try to describe RDS databases (should fail with AccessDenied):"
aws rds describe-db-instances --region eu-central-1 --profile student-webrtc

Write-Host "`n=== 2. Wearable Telemetry Role Tests ===" -ForegroundColor Cyan
Write-Host "[ALLOWED] List SNS topics:"
aws sns list-topics --region eu-central-1 --profile student-telemetry

Write-Host "[DENIED] Try to describe RDS databases (should fail with AccessDenied):"
aws rds describe-db-instances --region eu-central-1 --profile student-telemetry

Write-Host "`n=== 3. Medical Records DBA Role Tests ===" -ForegroundColor Cyan
Write-Host "[ALLOWED] Describe RDS instances:"
aws rds describe-db-instances --region eu-central-1 --profile student-dba

Write-Host "[DENIED] Try to list EKS clusters (should fail with AccessDenied):"
aws eks list-clusters --region eu-central-1 --profile student-dba
