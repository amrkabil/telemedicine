# ECE4307 Cloud Computing Final Project — Phase 0 Plan
**Case 11: National Telemedicine & Remote Monitoring Platform**
- **Target AWS Region:** `eu-central-1` (Frankfurt) — *Verified active on Account `994516184782` (`amrkabil`), user `kabil`.*
- **Budget:** `\$12.53 USD` remaining credits (Free Plan ends Apr 08, 2027) — *Alert set at `\$10.00 USD` (`50%`, `80%`, `100%`).*
- **Team Size:** 4 Case 11 Roles (assignable across 3–4 students)

---

## 1. Prompt vs. Guidelines PDF Alignment Check

| Item | Guidelines PDF (Source of Truth) | User Prompt | Status / Action |
|---|---|---|---|
| **Deliverable 1** | PowerPoint (`.pptx`), 12–15 slides, 10 min, Part A items 1–7 | Same + cover every cybersecurity domain in attached lectures | Aligned (8 security domains from Lectures 5–10 + Security Policies) |
| **Deliverable 2** | Word (`.docx`), concise step-by-step, screenshots for Steps 1–5 | Same + Terraform single-command destroy + OIDC + pod-kill test | Aligned; Overview table (p.1) explicitly requires failure-recovery & cleanup proof (matching Step 5) |
| **IAM & Keys** | Dedicated IAM Users/Groups, scoped policies, no root/hardcoded keys, budget alert | Same + MFA + GitHub OIDC (no stored AWS keys) | Aligned *(verify in Phase 1 if lab account permits IAM OIDC provider creation)* |
| **Jump Server** | Explicit requirement in Step 2 to reach DB & internal servers | EC2 jump server | Aligned (deploy `t3.micro` bastion in public subnet; restrict SSH/SSM) |
| **Compute Stack** | "practical cloud solution using IaaS or PaaS"; Case 11 card: "Auto-scaling Kubernetes pods" | Proposed: EKS + autoscaling pods (challenged for cost) | See Stack Challenge in Section 4 |
| **Bonus (Optional)** | Lambda + S3, Multi-Cloud IaC, Post-Quantum Decryption | Not required, optional | Can optionally add S3 + Lambda alert formatter if budget allows |

---

## 2. Requirements Checklist Mapped to the PDF

### Part A: PowerPoint Presentation (12–15 Slides, 10 Minutes)
- [ ] **A1. Cloud Value & Models:**
  - Business value for seasonal outbreak spikes (elasticity, OPEX vs CAPEX, rapid provisioning, global/regional availability).
  - Cloud Type: **Public Cloud** (AWS `eu-central-1` + Cloudflare Edge) *(note GDPR/EU data residency via `eu-central-1`)*.
  - Service Model: **PaaS** (Amazon EKS / managed RDS PostgreSQL / SNS) + supporting **IaaS** (VPC, EC2 Jump Server).
  - Virtualization / Container Layer: AWS Nitro / KVM Type-1 hypervisor (worker nodes/EC2) + Docker/containerd OS-level virtualization (Linux namespaces & cgroups) + Kubernetes (EKS) orchestration.
- [ ] **A2. Cloud Infrastructure Resources:**
  - Full architecture diagram.
  - **Network:** VPC, 2 Public Subnets + 2 Private Subnets across 2 AZs, Internet Gateway, NAT Gateway (or NAT instance), Route Tables, Security Groups, NACLs, Application Load Balancer (ALB), Cloudflare DNS/Edge.
  - **Compute:** EKS Managed Node Group (autoscaling worker VMs) + Kubernetes Pods with Horizontal Pod Autoscaler (HPA) + EC2 Jump Server.
  - **Datastore:** Encrypted RDS PostgreSQL (Private Subnets, EBS-backed), Amazon ECR (container images), Amazon S3 (optional static client assets / logs).
- [ ] **A3. Full Security Design (All 8 Domains from Lectures 5–10 + Policies):**
  1. **Identity & Access Management (IAM):** Least-privilege IAM Groups/Policies per role, MFA enforced, GitHub OIDC federation, Cloudflare Zero Trust Access (WARP agent).
  2. **Data Protection & Encryption:** Data classification (Restricted PHI vs Internal vs Public); At-rest AES-256 encryption (RDS, EBS, S3 via KMS); In-transit TLS 1.3 (Cloudflare -> ALB) + DTLS-SRTP (WebRTC); Automated RDS backups; Mock/masked test datasets.
  3. **Secret & Key Management:** AWS KMS (CMK/AWS-managed keys, CloudTrail audit), AWS Secrets Manager (DB credentials rotation), zero hardcoded secrets in Git/code.
  4. **Network Security & Isolation:** VPC segmentation (Public DMZ vs Private App/DB subnets), Security Groups (least-privilege ports), NACLs, North-South (Cloudflare + ALB) & East-West (SG + K8s NetworkPolicies) isolation, Cloudflare DDoS protection.
  5. **Vulnerability Management:** Trivy image & IaC scanning in GitHub Actions, AWS ECR scan-on-push, container/OS patch workflow.
  6. **Application Security:** Cloudflare Reverse Proxy & WAF (SQLi, XSS, CSRF protection), API rate limiting, CI/CD automated smoke tests.
  7. **Server Security:** Hardened EC2 Jump Server (minimal OS packages, restricted IP/SSM, SSH key-only), non-root minimal container images, EKS node hardening.
  8. **Threat Intelligence & Monitoring:** CloudWatch Metrics/Logs/Alarms, AWS CloudTrail, VPC Flow Logs, Cloudflare Security Analytics, SNS alert notifications.
  - *Governance/Policies (Lecture 5):* HIPAA/GDPR/BAA considerations, Vulnerability SLA, Incident Response workflow.
- [ ] **A4. On-Premises vs. Cloud & 3-Year CAPEX/OPEX Comparison:**
  - Qualitative comparison (cost, scaling speed, idle capacity, control, DR, maintenance).
  - 3-Year Cloud OPEX using **AWS Pricing Calculator** inputs (Section 4).
  - 3-Year On-Premises CAPEX + OPEX with explicit hardware/facility/staff assumptions & cited sources.
- [ ] **A5. Shared Responsibility Model:**
  - Clear table mapping Customer vs. AWS responsibilities for our **PaaS** components (EKS Control Plane, RDS, SNS) and **IaaS** components (EC2 Jump Server, EKS Worker Nodes OS/IAM/Data).
- [ ] **A6. Cloud-Native Design Principles:**
  - **Statelessness:** Pods store no local session state; state lives in RDS PostgreSQL.
  - **Loose Coupling:** Separate WebRTC/Consultation service, Wearable Telemetry API, and SNS alert topic communicating via REST/events.
  - **Horizontal Scaling:** Kubernetes HPA scales Consultation and Telemetry pods on CPU/request spikes.
  - **Design for Failure:** Multi-AZ subnets, Kubernetes ReplicaSets/liveness probes (auto-recreate killed pods), RDS automated backups.
- [ ] **A7. Cloud Application Lifecycle:**
  - Map Lecture 3's 8 stages (Plan -> Design -> Develop -> Test & Validate -> Deploy -> Operate & Monitor -> Scale & Improve -> Retire/Destroy) to our Terraform + GitHub Actions + CloudWatch + `terraform destroy` workflow.

### Part B: Word Implementation Guide (Concise, Step-by-Step)
- [ ] **Step 1 (IAM & Budget):** IAM users, groups, scoped policies, MFA, budget alert, permitted & denied CLI/Console test screenshots.
- [ ] **Step 2 (Architecture & Mock Apps):** Terraform VPC + EKS/Compute + RDS + Jump Server + Mock Client/Server/DB, architecture diagram, DB access *only* via Jump Server proof screenshots.
- [ ] **Step 3 (CI/CD):** GitHub Actions (`push` & PR merge), OIDC auth (no AWS keys), Trivy scan + smoke test before deploy, workflow screenshots.
- [ ] **Step 4 (Zero-Trust / Cloudflare):** WAF, DDoS protection, Zero Trust Access w/ Cloudflare WARP agent, origin-bypass blocked (SG restricted to Cloudflare IPs / custom origin check), active & blocked-attack screenshots.
- [ ] **Step 5 (Monitoring, Scaling, Recovery & Cleanup):** Safe test traffic, CloudWatch logs/metrics + SNS alert, HPA scale-out test, `kubectl delete pod` recovery screenshot, `terraform destroy` + AWS console/CLI zero-resource cleanup proof.

---

## 3. Proposed System Architecture

```mermaid
flowchart TB
    subgraph Users["End Users & Team"]
        P["Patient / Doctor Browser"]
        D["Wearable Simulator"]
        A["Admin / DBA (WARP + SSH Key)"]
    end

    subgraph CF["Cloudflare Edge (Zero Trust & Protection)"]
        WAF["Cloudflare DNS + WAF + DDoS"]
        ZT["Cloudflare Zero Trust Access\n(WARP Device Agent)"]
    end

    subgraph AWS["AWS Cloud (eu-central-1) - VPC 10.0.0.0/16"]
        subgraph Pub["Public Subnets (AZ-a, AZ-b)"]
            ALB["Application Load Balancer\n(TLS, SG allows Cloudflare IPs only)"]
            NAT["NAT Gateway / NAT Instance"]
            JMP["EC2 Jump Server (t3.micro)\n(Restricted SSH / SSM)"]
        end

        subgraph PrivApp["Private App Subnets (AZ-a, AZ-b)"]
            subgraph EKS["Amazon EKS Cluster (or ECS Fargate)"]
                UI["Client Web UI Pods\n(Nginx + HTML/JS)"]
                API1["Consultation & Records API\n(FastAPI + Mock WebRTC)"]
                API2["Wearable Telemetry API\n(FastAPI Vitals + HPA)"]
            end
        end

        subgraph PrivDB["Private DB Subnets (AZ-a, AZ-b)"]
            RDS[("Encrypted RDS PostgreSQL\n(KMS AES-256, Private Only)")]
        end

        subgraph SecOps["Managed AWS Security, CI/CD & Ops"]
            ECR["Amazon ECR\n(Image Scan on Push)"]
            SNS["Amazon SNS\n(Critical Vitals & Budget Alerts)"]
            CW["CloudWatch + CloudTrail\n(Metrics, Logs, Alarms)"]
            KMS["AWS KMS & Secrets Manager"]
        end
    end

    GHA["GitHub Actions CI/CD\n(OIDC Auth + Trivy + Smoke Tests)"]

    P --> WAF --> ALB
    D --> WAF
    A --> ZT --> JMP
    ALB --> UI
    ALB --> API1
    ALB --> API2
    API1 --> RDS
    API2 --> RDS
    API2 -->|HR > 130 or Glucose critical| SNS
    JMP -->|PostgreSQL 5432| RDS
    EKS -.->|Pull Images| ECR
    EKS -.->|Logs & Metrics| CW
    RDS -.->|Encrypted with| KMS
    GHA -->|OIDC Role Push| ECR
    GHA -->|Deploy Manifests| EKS
```

---

## 4. Challenging the Stack & Cost Estimate (`eu-central-1`)

### Why Challenge 24/7 EKS?
Running Amazon EKS continuously in `eu-central-1` consumes student credits quickly because of **fixed hourly infrastructure fees** even when idle:
- **EKS Control Plane:** `$0.10/hr` (~`$73.00/mo`)
- **2x EC2 `t3.medium` Worker Nodes:** `2 x $0.048/hr` (~`$70.08/mo`)
- **1x NAT Gateway (+ 1 IPv4):** `$0.052/hr + $0.005/hr` (~`$41.61/mo`)
- **1x ALB (+ 2 AZ IPv4s):** `$0.027/hr + 2 x $0.005/hr` (~`$27.01/mo`)
- **RDS PostgreSQL `db.t4g.micro` (Single-AZ, 20GB gp3):** `~$0.016/hr` + `$2.30/mo` (~`$13.98/mo`)
- **EC2 Jump Server `t3.micro` (+ IPv4):** `$0.0104/hr + $0.005/hr` (~`$11.24/mo`)
- **Estimated 24/7 EKS Total:** **~$237/month** *(if left running all month!)*

### Three Options for the Team to Choose From
| Option | Monthly 24/7 Est. | Ephemeral Lab Est. (e.g., 10 hrs total active) | Pros | Cons |
|---|---|---|---|---|
| **A. Ephemeral EKS (Recommended if Kubernetes is strictly required)** | ~$200–$240/mo | **[PLACEHOLDER: ~$3–$6 for 10 hrs]** *(verify in Calculator)* | Matches Case 11 ("Kubernetes pods") & Phase 5 (`kubectl delete pod`) 100%; managed PaaS control plane | Must run `terraform destroy` immediately after each session; 15–20 min cluster create/destroy time |
| **B. AWS ECS on Fargate (Cheaper Managed PaaS)** | ~$55–$85/mo | **[PLACEHOLDER: ~$1–$2 for 10 hrs]** *(verify in Calculator)* | **$0/hr control plane fee** (saves $73/mo); true serverless PaaS; supports task-kill recovery & autoscaling | Uses ECS Tasks instead of Kubernetes Pods (need to justify to instructor against Case 11 wording) |
| **C. Single-Node `k3s` on EC2 + `t3.micro` NAT Instance** | ~$65–$80/mo | **[PLACEHOLDER: ~$1–$2 for 10 hrs]** *(verify in Calculator)* | Real Kubernetes pods (`kubectl delete pod`) without $0.10/hr EKS fee | Self-managed IaaS Kubernetes, not AWS managed PaaS |

> **Cost-Saving Tips Regardless of Option:**
> 1. Replace NAT Gateway (`$0.052/hr`) with a `t3.micro` NAT instance (`$0.0104/hr`) or VPC endpoints only when needed.
> 2. Keep RDS Single-AZ `db.t4g.micro` for the student prototype (use Multi-AZ only in the **3-Year Pricing Calculator** for Part A!).
> 3. Use ECR **Basic** scanning (free) + Trivy in GitHub Actions (free), and Cloudflare **Free** + Zero Trust **Free** (up to 50 users).
> 4. Always run `terraform destroy` when done for the day!

---

## 5. Exact Inputs for 3-Year CAPEX vs. OPEX (Part A, Item 4)

> **Important:** Per project rules, exact final numbers will **NOT** be invented. Use the inputs below in the [AWS Pricing Calculator](https://calculator.aws/) (`eu-central-1`), and capture a screenshot/CSV export.

### A. AWS Pricing Calculator Inputs (Production 3-Year Sizing in `eu-central-1`)
1. **Amazon EKS:** `1` cluster (`$0.10/hr`), Standard support.
2. **Amazon EC2 (Worker Nodes):** `2` baseline `t3.medium` (2 vCPU, 4 GiB RAM) Linux On-Demand (or 3-Year Compute Savings Plan) + burst capacity assumption (e.g., `+2` nodes for 2 months/yr seasonal outbreak).
3. **Amazon EBS:** `2 x 30 GB` `gp3` root/node volumes.
4. **Amazon RDS for PostgreSQL:** `1` x `db.t4g.medium` (or `db.t4g.micro`), **Multi-AZ** deployment for production HA, `50 GB` `gp3` storage, `50 GB` automated backup storage.
5. **Application Load Balancer:** `1` ALB, estimated `1 LCU` average, `100 GB/month` processed.
6. **VPC NAT Gateway:** `2` NAT Gateways (HA across 2 AZs), `100 GB/month` data processed.
7. **EC2 Jump Server:** `1` x `t3.micro` (or `t4g.micro`), `20 GB` `gp3` EBS.
8. **Amazon ECR:** `5 GB` image storage.
9. **Amazon SNS:** `10,000` email/HTTP notifications/month (within free tier / minimal).
10. **Amazon CloudWatch:** `10 GB` log ingestion/month, `5` custom metrics, `5` alarms.
11. **Data Transfer Out:** `100 GB/month` internet egress.
- **[PLACEHOLDER — CAPTURE IN PHASE 6]:** Screenshot & CSV export of AWS Pricing Calculator showing Monthly Total, 12-Month Total, and **3-Year Total Cloud OPEX**.

### B. On-Premises 3-Year CAPEX + OPEX Assumptions (to document with sources)
- **Compute & Virtualization Hardware (CAPEX):** 2× redundant rack servers (e.g., Dell PowerEdge / HPE ProLiant, 16–32 cores, 64 GB RAM, RAID storage) + 1× dedicated DB server + network switch/firewall appliance + UPS battery backup — *Source: Dell/HPE public retail configurator quotes*.
- **Software Licensing (CAPEX/Annual):** Hypervisor licensing (VMware vSphere / Enterprise Linux) + WAF/Firewall subscription — *Source: Vendor public list pricing*.
- **Data Center Power & Cooling (OPEX):** Estimated kW draw × 24×7×365 × PUE (1.5–1.6) × local industrial electricity rate (€/kWh in Germany / `eu-central-1` benchmark, or Egypt commercial rate) — *Source: Uptime Institute / Eurostat / local utility tariff*.
- **Redundant Fiber Internet & Static IPs (OPEX):** Dual-ISP business fiber with DDoS scrubbing — *Source: Business ISP public pricing*.
- **IT/Security Administration & Maintenance (OPEX):** Fractional SysAdmin/DBA/SecOps labor (hardware patching, 24/7 on-call, backups) — *Source: Glassdoor/PayScale sysadmin median salary benchmark*.
- **Peak Over-Provisioning Factor:** Must buy hardware upfront for **seasonal outbreak peak** (sitting ~70% idle off-peak, per Lecture 1 Slide 17 & 19).

---

## 6. Team Task Split

### If 4 Students (1-to-1 with Case 11 Roles)
| Student / Role | AWS & Security Ownership | Application / Code Ownership | Deliverables Ownership |
|---|---|---|---|
| **1. WebRTC & Consultation Engineer** | ECR repo (`client`, `consultation-api`), EKS Consultation deployment + HPA | Mock Patient/Doctor Web UI, Appointment & Mock WebRTC Signaling API | Slides: Cloud Value/Models + App Architecture; Guide: Client/Consultation screenshots |
| **2. Wearable Telemetry Engineer** | ECR repo (`telemetry-api`), SNS Topic & Alert Subscriptions, CloudWatch Custom Metrics/Alarms | Mock Vital-Signs Ingestion API (HR/Glucose thresholds -> SNS) + Load/Scaling Generator | Slides: Cloud-Native Principles + Monitoring; Guide: Scaling & SNS alert screenshots |
| **3. Medical Records & Prescriptions (DBA)** | Private DB Subnets, Encrypted RDS PostgreSQL (KMS), Secrets Manager, EC2 Jump Server | DB Schema (patients, appointments, e-prescriptions, vitals) + Mock seeded fake data | Slides: Data Protection & Storage; Guide: Jump Server -> DB proof + IAM DBA test |
| **4. DevSecOps Engineer** | Terraform root stack, IAM Users/Groups/MFA/Budget, GitHub Actions OIDC + Trivy, Cloudflare WAF/DDoS/Zero Trust | CI/CD `.github/workflows`, Security Groups / origin blocking, `terraform destroy` | Slides: All 8 Security Domains, Shared Resp., CAPEX/OPEX, Lifecycle; Guide: IAM, CI/CD, Cloudflare, Cleanup |

### If 3 Students (Consolidated Split)
- **Student A (Consultation + Telemetry Apps):** Mock Client UI, Consultation API, Telemetry API, SNS alerts, HPA scaling test.
- **Student B (Data & Infrastructure / DBA):** VPC, Private Subnets, Encrypted RDS PostgreSQL, Secrets Manager, EC2 Jump Server, Data Protection & Shared Responsibility slides.
- **Student C (DevSecOps & Edge Security):** IAM/MFA/Budget, Terraform orchestration, GitHub Actions (OIDC + Trivy + Smoke Tests), Cloudflare (WAF/DDoS/Zero Trust), CloudWatch, CAPEX/OPEX & Security slides, cleanup proof.
