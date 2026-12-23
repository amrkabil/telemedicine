"""
Generates the two required ECE4307 Office deliverables:
  1. deliverables/ECE4307_Case11_Presentation.pptx (14 slides, 10 minutes)
  2. deliverables/ECE4307_Case11_Implementation_Guide.docx (Part B Steps 1-5)

Auto-embeds screenshots from deliverables/screenshots/ if present.

Run in AWS CloudShell (or any Python 3.9+ machine):
  pip install --user python-pptx python-docx
  python3 scripts/generate_deliverables.py
"""
from pathlib import Path
from pptx import Presentation
from pptx.util import Inches, Pt
from docx import Document

OUT = Path("deliverables")
SHOTS = OUT / "screenshots"
OUT.mkdir(exist_ok=True)

# ------------------------------------------------------------------------------
# 1. PowerPoint (.pptx) - 14 Slides covering Part A items 1-7 & all 8 domains
# ------------------------------------------------------------------------------
prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

SLIDES = [
    ("National Telemedicine & Remote Monitoring Platform", [
        "ECE4307: Cloud Computing — Final Project (Case 11)",
        "Instructor: Dr. Khaled Soliman | AWS Account: 994516184782 | Region: eu-central-1",
        "Roles: WebRTC/Consultation • Wearable Telemetry • Medical Records (DBA) • DevSecOps",
    ], None),
    ("1. Problem & Cloud Value (Part A.1)", [
        "Encrypted HD video consultations, scheduling, e-prescriptions, wearable HR/glucose monitoring",
        "Sharp demand spikes during seasonal outbreaks require elastic scaling",
        "Cloud Value: Scale out in seconds, scale in off-peak, pay-as-you-go OPEX, IaC agility",
    ], None),
    ("2. Cloud Type, Service Model & Virtualization (Part A.1)", [
        "Cloud Type: Public Cloud (AWS eu-central-1 Frankfurt + Cloudflare Edge) for EU/GDPR residency",
        "Service Model: PaaS (Amazon EKS, RDS PostgreSQL, SNS) + IaaS (VPC, EC2 Jump Server)",
        "Virtualization Layer: AWS Nitro / KVM Type-1 hypervisor + Docker/containerd (namespaces & cgroups) + Kubernetes",
    ], None),
    ("3. Cloud Infrastructure Resources (Part A.2)", [
        "[PLACEHOLDER: Insert Architecture Diagram from docs/phase0_plan.md]",
        "Network: VPC (10.0.0.0/16), 2 Public + 2 Private App + 2 Private DB subnets, IGW, NAT GW, SGs, Classic ELB",
        "Compute: EKS (telemedicine-eks, 2x t3.small Free-Tier nodes), Pods + HPA, EC2 Jump Server (t3.micro, IMDSv2)",
        "Datastore: KMS-encrypted RDS PostgreSQL (private, db.t4g.micro), EBS gp3, ECR (scan-on-push), Secrets Manager",
    ], None),
    ("4. Security Design — Domains 1 to 3 (Part A.3)", [
        "1. IAM: 4 least-privilege Groups/Users, TelemedicineForceMFA, OIDC/IRSA, Cloudflare Zero Trust (WARP)",
        "2. Data Protection: Restricted PHI classification, KMS AES-256 at rest, TLS 1.3 + WebRTC DTLS-SRTP, mock data",
        "3. Secret & Key Management: AWS KMS (auto key rotation) + Secrets Manager (zero hardcoded secrets)",
    ], None),
    ("5. Security Design — Domains 4 to 8 & Policies (Part A.3)", [
        "4. Network Security: Public DMZ vs Private App/DB subnets, SG origin lockdown, Cloudflare DDoS",
        "5. Vulnerability Management: ECR scan-on-push + Trivy scan in GitHub Actions",
        "6. Application Security: Cloudflare WAF (SQLi/XSS/CSRF) + automated FastAPI smoke tests",
        "7. Server Security: Hardened Jump Server (IMDSv2, restricted SSH), non-root containers",
        "8. Threat Intel & Monitoring: CloudWatch, CloudTrail, SNS alerts | Policies: HIPAA/GDPR/IR",
    ], None),
    ("6. On-Premises vs. Cloud Comparison (Part A.4)", [
        "On-Premises: High upfront CAPEX, sized for peak (~70% idle off-peak), slow procurement, 100% DR burden",
        "Cloud: Utility OPEX billing, elastic HPA scaling, managed Multi-AZ HA/DR, minutes to deploy via Terraform",
    ], None),
    ("7. 3-Year CAPEX vs. OPEX Inputs (Part A.4)", [
        "[PLACEHOLDER: Insert AWS Pricing Calculator screenshot & exact 3-year totals]",
        "AWS Inputs (eu-central-1): EKS, 2x t3.medium (+burst), Multi-AZ RDS db.t4g.medium, ALB, 2x NAT GW, t3.micro Jump, ECR, SNS, CloudWatch",
        "On-Prem Assumptions: 2x rack + 1x DB server + switch/UPS (Dell/HPE), licenses, power/cooling (PUE 1.5), dual-ISP, SysAdmin/DBA labor",
    ], None),
    ("8. Shared Responsibility Model (Part A.5)", [
        "AWS Manages (PaaS): Physical hardware, hypervisor, EKS control plane, RDS OS/patching, SNS availability",
        "Customer Manages: Mock apps, container images, K8s manifests, IAM/MFA/OIDC, data classification & encryption config, Cloudflare WAF",
        "IaaS Note (Jump Server / EC2 Nodes): Customer also manages guest OS hardening and patching",
    ], None),
    ("9. Cloud-Native Design Principles (Part A.6)", [
        "Statelessness: Pods store zero local session state; persistent records live in RDS PostgreSQL",
        "Loose Coupling: Separate Client UI, Consultation API, Telemetry API, and SNS event topic",
        "Horizontal Scaling: Kubernetes HPA scales telemetry-api pods (2 to 5, metrics-server live)",
        "Design for Failure: Killed both telemetry-api pods -> recreated 1/1 Running in 8 seconds",
    ], None),
    ("10. Cloud Application Lifecycle (Part A.7)", [
        "Plan -> Design -> Develop (Docker + FastAPI) -> Test & Validate (Smoke Tests + Trivy)",
        "Deploy (GitHub Actions OIDC -> ECR -> EKS) -> Operate & Monitor (CloudWatch + SNS)",
        "Scale & Improve (HPA autoscaling) -> Retire (terraform destroy: 43 resources destroyed)",
    ], None),
    ("11. Verified Live AWS Evidence — Phase 1 IAM", [
        "Account 994516184782 (eu-central-1) | Budget: $10.00/mo (50%/80% actual, 100% forecasted)",
        "ForceMFA: student-webrtc without MFA -> eks:ListClusters explicitDeny",
        "WebRTC role: eks:ListClusters ALLOWED | rds:DescribeDBInstances AccessDenied",
        "DBA role: rds:DescribeDBInstances ALLOWED | eks:ListClusters AccessDeniedException",
    ], "01_iam_groups_console.png"),
    ("12. Verified Live AWS Evidence — Phase 2, 5 & Cleanup", [
        "RDS port 5432 blocked publicly | DB init via Jump Server (3.121.208.188) only",
        "GET / -> 200 OK | GET /api/consultation/prescriptions/PAT-1001 -> 200 OK (RX-3001 Metformin)",
        "POST /api/telemetry/vitals (HR 152, Glucose 290) -> HTTP 201, sns_published: true",
        "Pod-kill recovery: 2 killed pods recreated in 8s | Cleanup: 43 destroyed, 0 running paid resources",
    ], "03_proof_of_cleanup.png"),
    ("13. Thank You & Q&A", [
        "All mock patient data is synthetic (no real PHI).",
        "Questions & Discussion — ECE4307 Case 11 Team",
    ], None),
]

for title_text, bullets, img_name in SLIDES:
    slide = prs.slides.add_slide(prs.slide_layouts[1])
    slide.shapes.title.text = title_text
    tf = slide.placeholders[1].text_frame
    tf.clear()
    for i, b in enumerate(bullets):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = b
        p.font.size = Pt(16 if img_name else 18)
    if img_name and (SHOTS / img_name).exists():
        slide.shapes.add_picture(str(SHOTS / img_name), Inches(1.2), Inches(4.0), width=Inches(10.8))

pptx_path = OUT / "ECE4307_Case11_Presentation.pptx"
prs.save(pptx_path)
print(f"Saved {pptx_path} ({len(prs.slides)} slides)")

# ------------------------------------------------------------------------------
# 2. Word (.docx) - Concise Implementation Guide (Part B Steps 1-5)
# ------------------------------------------------------------------------------
doc = Document()
doc.add_heading("ECE4307 Implementation Guide — Case 11", level=0)
doc.add_paragraph(
    "National Telemedicine & Remote Monitoring Platform | AWS Account: 994516184782 | Region: eu-central-1"
)

guide_md = (OUT / "Implementation_Guide.md").read_text(encoding="utf-8")
for line in guide_md.splitlines():
    if line.startswith("## "):
        doc.add_heading(line[3:].strip(), level=1)
    elif line.startswith("- "):
        doc.add_paragraph(line[2:].strip(), style="List Bullet")
    elif line.strip() and not line.startswith("# "):
        doc.add_paragraph(line.strip())

# Append verified screenshot images at the end of the Word document
doc.add_heading("Verified AWS Evidence Screenshots", level=1)
for caption, fname in [
    ("Step 1 — IAM Groups Console (4 Role Groups + admink)", "01_iam_groups_console.png"),
    ("Step 2 — Infra Summary, OIDC/IRSA, RDS Block PASS & Pods", "02_infra_summary_and_rds_block.png"),
    ("Step 5 — Proof of Cleanup (43 Resources Destroyed, 0 Running)", "03_proof_of_cleanup.png"),
]:
    img = SHOTS / fname
    if img.exists():
        doc.add_paragraph(caption)
        doc.add_picture(str(img), width=Inches(6.2))

docx_path = OUT / "ECE4307_Case11_Implementation_Guide.docx"
doc.save(docx_path)
print(f"Saved {docx_path}")
