# ECE4307 Final Project Presentation (14 Slides | 10 Minutes)
**Case 11: National Telemedicine & Remote Monitoring Platform**

---

### Slide 1: Title Slide (~30s)
- **Title:** National Telemedicine & Remote Monitoring Platform
- **Subtitle:** ECE4307 Cloud Computing — Final Project (Case 11)
- **Team & Roles:** WebRTC/Consultation | Wearable Telemetry | Medical Records (DBA) | DevSecOps
- **Instructor:** Dr. Khaled Soliman

### Slide 2: Problem & Cloud Value (~45s) — *Part A.1*
- **Scenario:** Encrypted HD video consultations, e-prescriptions, and wearable HR/glucose monitoring with sharp seasonal outbreak spikes.
- **Cloud Value:** Elasticity (scale out during outbreaks, scale in off-peak), OPEX utility billing, rapid IaC provisioning, high availability.

### Slide 3: Cloud Type, Service Model & Virtualization (~45s) — *Part A.1*
- **Cloud Type:** Public Cloud (AWS `eu-central-1` Frankfurt + Cloudflare Edge) for EU/GDPR residency.
- **Service Model:** **PaaS** (Amazon EKS, RDS PostgreSQL, SNS) + **IaaS** (VPC, EC2 Jump Server).
- **Virtualization / Container Layer:** AWS Nitro / KVM Type-1 hypervisor + Docker/containerd OS-level virtualization (Linux namespaces & cgroups) + Kubernetes orchestration.

### Slide 4: Cloud Infrastructure Architecture (~60s) — *Part A.2*
- **[PLACEHOLDER — INSERT ARCHITECTURE DIAGRAM FROM `docs/phase0_plan.md`]**
- **Network:** VPC (`10.0.0.0/16`), Public Subnets (ALB, NAT, Jump Server), Private App Subnets (EKS), Private DB Subnets (RDS), Cloudflare Edge.
- **Compute:** EKS Managed Nodes (`t3.medium`), Kubernetes Pods + HPA, EC2 Jump Server (`t3.micro`).
- **Datastore:** KMS-encrypted RDS PostgreSQL, EBS (`gp3`), Amazon ECR, S3.

### Slide 5: Full Security Design — Identity, Data & Keys (~60s) — *Part A.3 (Domains 1–3)*
1. **IAM:** Least-privilege IAM Groups/Users per role, mandatory MFA (`TelemedicineForceMFA`), GitHub OIDC (no static keys), Cloudflare Zero Trust (WARP).
2. **Data Protection & Encryption:** Data classification (Restricted PHI vs. Public), AES-256 KMS at rest (RDS/EBS), TLS 1.3 + WebRTC DTLS-SRTP in transit, automated backups, mock/masked data.
3. **Secret & Key Management:** AWS KMS (key rotation) + Secrets Manager for DB credentials.

### Slide 6: Full Security Design — Network, Vuln, App, Server & Monitoring (~60s) — *Part A.3 (Domains 4–8 + Policies)*
4. **Network Security & Isolation:** Public DMZ vs. Private App/DB subnets, Security Groups (ALB allows Cloudflare IPs only; RDS allows Private App + Jump Server only), DDoS protection.
5. **Vulnerability Management:** ECR scan-on-push + Trivy in GitHub Actions.
6. **Application Security:** Cloudflare WAF (SQLi/XSS/CSRF) + automated smoke tests.
7. **Server Security:** Hardened Jump Server (IMDSv2, restricted SSH), non-root containers.
8. **Threat Intelligence & Monitoring:** CloudWatch Logs/Metrics/Alarms, CloudTrail, SNS alerts.
- **Governance (Lecture 5):** HIPAA/GDPR/BAA alignment & Incident Response.

### Slide 7: On-Premises vs. Cloud Comparison (~45s) — *Part A.4*
- **On-Premises:** High upfront CAPEX, sized for outbreak peak (~70% idle off-peak), slow hardware procurement, 100% physical/DR burden.
- **Cloud:** Pay-as-you-go OPEX, elastic auto-scaling in seconds, managed Multi-AZ DR, global/regional agility.

### Slide 8: 3-Year CAPEX vs. OPEX Cost Analysis (~45s) — *Part A.4*
- **[PLACEHOLDER — INSERT AWS PRICING CALCULATOR SCREENSHOT & 3-YEAR OPEX TOTAL]**
- **AWS Inputs (`eu-central-1`):** EKS cluster, 2× `t3.medium` (+seasonal burst), Multi-AZ RDS `db.t4g.medium`, ALB, 2× NAT GW, `t3.micro` Jump, ECR, SNS, CloudWatch.
- **On-Premises Assumptions (3-Year CAPEX + OPEX):** 2× rack servers + 1× DB server + switch/UPS (Dell/HPE), hypervisor/FW licenses, power/cooling (PUE 1.5), dual-ISP fiber, fractional SysAdmin/DBA labor.

### Slide 9: Shared Responsibility Model (~40s) — *Part A.5*
- Table contrasting **AWS** vs. **Customer** across **PaaS** (EKS Control Plane, RDS, SNS) and **IaaS** (EC2 Jump Server, Worker Node OS/IAM/Data) — Customer always owns Data, Access, and App Logic (Lecture 2).

### Slide 10: Cloud-Native Design Principles (~45s) — *Part A.6*
- **Statelessness:** Pods hold zero local session state; state lives in RDS PostgreSQL.
- **Loose Coupling:** Separate Client, Consultation API, Telemetry API, and SNS event topic.
- **Horizontal Scaling:** Kubernetes HPA scales pods on CPU spikes during outbreaks.
- **Design for Failure:** Liveness probes + ReplicaSets auto-recreate killed pods; Multi-AZ subnets.

### Slide 11: Cloud Application Lifecycle (~40s) — *Part A.7*
- Maps Lecture 3's 8 stages: **Plan → Design → Develop → Test & Validate** (GitHub Actions smoke + Trivy) **→ Deploy** (OIDC + EKS) **→ Operate & Monitor** (CloudWatch + SNS) **→ Scale & Improve** (HPA) **→ Retire** (`terraform destroy`).

### Slide 12: Live Demo & Verification Highlights (~45s)
- **[PLACEHOLDER — INSERT 2–3 KEY SCREENSHOTS: Cloudflare WAF 403 block, HPA scaling / Pod-kill recovery, SNS Critical Vitals Alert]**

### Slide 13: Cost Optimization & Cleanup (~30s)
- Ephemeral Terraform deployment (`terraform destroy` single command) + AWS Budget alerts (50%/80%/100%) + free-tier ECR Basic/Trivy/Cloudflare.

### Slide 14: Conclusion & Q&A (~20s)
- Summary of Case 11 outcomes + Thank You / Questions.
