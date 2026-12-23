# ECE4307 Implementation Guide (Word Document Draft)
**Case 11: National Telemedicine & Remote Monitoring Platform (AWS `eu-central-1`)**
- **AWS Account ID:** `994516184782` (`amrkabil`) | **Active Region:** `eu-central-1` (Frankfurt)
- **Credits Available:** `$12.53 USD` (Free Plan ends Apr 08, 2027) | **Budget Alert:** `$10.00 USD/month`

---

## Step 1: Role-Based Permissions & Least-Privilege IAM *(VERIFIED LIVE ON AWS — $0.00)*
1. Installed Terraform `v1.9.8` in AWS CloudShell (`~/bin/terraform`) and applied `~/telemed/phase1_iam` (**30 resources added, 0 destroyed**).
2. Created **4 IAM Groups** & **4 IAM Users** (no root credentials, no hardcoded access keys):
   - `telemedicine-webrtc-consultation` → `student-webrtc`
   - `telemedicine-wearable-telemetry` → `student-telemetry`
   - `telemedicine-medical-records-dba` → `student-dba`
   - `telemedicine-devsecops` → `student-devsecops`
3. Attached `TelemedicineForceMFA` ONLY to the 4 project groups (denies all API calls except MFA self-enrollment until MFA is active).
4. Configured AWS Budget `ece4307-telemedicine-monthly-budget` (`$10.00 USD` monthly; alerts at `50%` actual, `80%` actual, `100%` forecasted).
5. **Verified Real Allowed & Denied Outputs (Observed in CloudShell):**
   - `ForceMFA` simulation (`student-webrtc`, no MFA): `eks:ListClusters` → `explicitDeny`
   - `telemedicine-test-webrtc-role` (`sts:AssumeRole`):
     - `aws eks list-clusters --region eu-central-1` → `{"clusters": []}` (**ALLOWED**)
     - `aws rds describe-db-instances --region eu-central-1` → `AccessDenied` (**DENIED**)
   - `telemedicine-test-dba-role` (`sts:AssumeRole`):
     - `aws rds describe-db-instances --region eu-central-1` → `{"DBInstances": []}` (**ALLOWED**)
     - `aws eks list-clusters --region eu-central-1` → `AccessDeniedException` (**DENIED**)
- **Evidence Screenshots:** `IAM Users (5)` & `IAM Groups (5)` verified (`final_step_64.png`).
- **[PLACEHOLDER — SCREENSHOT 1B]:** Crop AWS Budgets console showing `ece4307-telemedicine-monthly-budget` (`$10` / 50% / 80% / 100%).

## Step 2: Cloud Architecture & Mock Applications *(VERIFIED LIVE ON AWS)*
1. Applied `~/telemed/phase2_infra` in `eu-central-1` (switched EKS worker nodes from `t3.medium` to Free-Tier-eligible `t3.small` after account rejected `t3.medium`).
2. **Exact Verified Terraform Outputs:**
   - **EKS Cluster:** `telemedicine-eks` | Nodegroup: `telemedicine-workers-v2` (2× `t3.small`, `Ready`, `v1.37.4-eks-8332631`)
   - **LoadBalancer URL:** `http://aedf4d4f6e80245729439e49f14d74bd-1637930191.eu-central-1.elb.amazonaws.com`
   - **Private Encrypted RDS PostgreSQL:** `telemedicine-postgres.cj8qkg2sa6c9.eu-central-1.rds.amazonaws.com:5432` (`PubliclyAccessible: false`, KMS encrypted, SG `sg-0c1e89d29a6485aaa`)
   - **EC2 Jump Server:** `3.121.208.188` (`t3.micro`, IMDSv2 required, SG `sg-09cb1e9bd9f2edbc0`)
   - **Secrets Manager:** `arn:aws:secretsmanager:eu-central-1:994516184782:secret:telemedicine/db/credentials-2VIRLY`
   - **SNS Topic:** `arn:aws:sns:eu-central-1:994516184782:telemedicine-vitals-alerts`
   - **ECR Repos (tags `v1`, `latest`):** `telemedicine-client`, `telemedicine-consultation`, `telemedicine-telemetry`
3. **Database Reachability Proof:**
   - Direct from CloudShell: `PASS: RDS port 5432 blocked from public internet`.
   - Via Jump Server (`3.121.208.188`): Installed `postgresql15`, created `patients`, `appointments`, `prescriptions`, `vital_readings`, inserted mock rows (`PAT-1001` Alice Johnson / `RX-3001` Metformin, `PAT-1002` Marcus Weber / `RX-3002` Lisinopril).
4. **Live API Proof via ELB:**
   - `GET /` → `HTTP/1.1 200 OK` (`nginx/1.31.11`)
   - `GET /api/consultation/prescriptions/PAT-1001` → `HTTP 200` (`RX-3001`, `Metformin 500mg`, `"source": "private-rds-postgresql"`)
- **Evidence Screenshots:** `step_20_shot_1_db_init_verified.png`, `step_41_shot_1_k8s_pods_svc_hpa.png`, `step_43_shot_1_live_api_responses.png`, `step_50_shot_1_infra_summary_clean.png`.

## Step 3: CI/CD Deployment (GitHub Actions + OIDC) *(OIDC/IRSA LIVE; REPO WORKFLOW READY)*
1. **Live IAM OIDC Provider:** `arn:aws:iam::994516184782:oidc-provider/oidc.eks.eu-central-1.amazonaws.com/id/2FF2CF9428A812E12EBF247671F0DA38`
2. **Live IRSA Role (`telemetry-api-sa`):** `arn:aws:iam::994516184782:role/telemedicine-telemetry-sns-role`
3. **GitHub Actions Workflow:** `.github/workflows/ci-cd.yml` runs on `push` to `main` and merged PRs → FastAPI smoke tests → OIDC login (no stored AWS keys) → Docker build → Trivy scan → ECR push → EKS deploy.
- **[PLACEHOLDER — SCREENSHOT 3A]:** Connect your GitHub repo (`terraform/phase3_oidc`), set `AWS_OIDC_ROLE_ARN` secret, push to `main`, and capture the green workflow run.

## Step 4: Zero-Trust Protections (Cloudflare) *(READY TO CONFIGURE)*
1. Add your domain to Cloudflare (Free plan), proxy `aedf4d4f6e80245729439e49f14d74bd-1637930191.eu-central-1.elb.amazonaws.com`, and enable **WAF managed rules + SQLi/XSS**, **DDoS protection**, and **Zero Trust Access (WARP device agent)**.
2. Run `.\scripts\test_phase4_cloudflare.ps1 -Domain "https://YOUR_DOMAIN" -AlbDns "http://aedf4d4f6e80245729439e49f14d74bd-1637930191.eu-central-1.elb.amazonaws.com"`.
- **[PLACEHOLDER — SCREENSHOT 4A]:** Cloudflare Dashboard showing WAF, DDoS, and Zero Trust Access (WARP) active.
- **[PLACEHOLDER — SCREENSHOT 4B]:** Test output showing `200 OK` via Cloudflare, `403 Forbidden` on SQLi test, and timeout/blocked on direct AWS origin.

## Step 5: Monitoring, Scaling, Failure-Recovery & Clean Up *(VERIFIED LIVE & CLEANED UP)*
1. **SNS Critical Vitals Alert (`POST /api/telemetry/vitals` with `HR 152, Glucose 290`):**
   - Returned `HTTP 201`, `"alert_triggered": true`, `"sns_published": true`, `"sns_message_id": "467c9ef6-a3d8-5514-9a02-fd508fdf421f"`.
2. **Horizontal Pod Autoscaler (`metrics-server` installed):**
   - `telemetry-api-hpa`: `cpu: 2%/60%`, `MINPODS 2`, `MAXPODS 5`, `REPLICAS 2`.
3. **Pod-Kill Failure-Recovery Test (Observed):**
   - Deleted `telemetry-api-76df8899f6-d6wlk` and `telemetry-api-76df8899f6-mqg9k`.
   - After 8 seconds, Kubernetes automatically created replacement pods `telemetry-api-76df8899f6-856p8` and `telemetry-api-76df8899f6-smfwr` (`1/1 Running`, `0` restarts).
   - `kubectl rollout status deployment/telemetry-api` → `successfully rolled out`.
4. **Cleanup & Proof of Cleanup (Observed):**
   - Deleted K8s `LoadBalancer` service, Phase 3 IRSA role & OIDC provider, and ran `terraform destroy -auto-approve` in `~/telemed/phase2_infra`: **`Destroy complete! Resources: 43 destroyed.`**
   - Verified in `eu-central-1`: `EKS clusters: []`, `RDS instances: 0`, `EC2 running/pending: 0`, `NAT Gateways: 0`, `ELB/ELBv2: 0`, `EIPs: 0`, `KeyPairs: 0`, `ECR: 0`, `OIDC: 0`, `IRSA: DELETED`, `NonDefaultVPCs: 0`, `Secrets: 0`, `SNS(telemed): 0`.
   - Preserved free `$0.00` Phase 1 IAM users: `kabil student-dba student-devsecops student-telemetry student-webrtc`.
- **Evidence Screenshots:** `step_45_shot_1_pod_kill_recovery.png`, `step_108.png`, `step_112_shot_1_proof_of_cleanup.png` (`final_step_112.png`).
