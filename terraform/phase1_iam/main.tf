terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "ECE4307-Telemedicine"
      Case        = "Case-11"
      ManagedBy   = "Terraform"
      Environment = "student-lab"
    }
  }
}

data "aws_caller_identity" "current" {}

# ------------------------------------------------------------------------------
# 1. IAM Groups (One per Case 11 Role)
# ------------------------------------------------------------------------------
resource "aws_iam_group" "webrtc_consultation" {
  name = "telemedicine-webrtc-consultation"
}

resource "aws_iam_group" "wearable_telemetry" {
  name = "telemedicine-wearable-telemetry"
}

resource "aws_iam_group" "medical_records_dba" {
  name = "telemedicine-medical-records-dba"
}

resource "aws_iam_group" "devsecops" {
  name = "telemedicine-devsecops"
}

# ------------------------------------------------------------------------------
# 2. IAM Users & Group Memberships (No hardcoded keys; console/MFA login)
# ------------------------------------------------------------------------------
resource "aws_iam_user" "webrtc_user" {
  name = "student-webrtc"
}

resource "aws_iam_user" "telemetry_user" {
  name = "student-telemetry"
}

resource "aws_iam_user" "dba_user" {
  name = "student-dba"
}

resource "aws_iam_user" "devsecops_user" {
  name = "student-devsecops"
}

resource "aws_iam_user_group_membership" "webrtc_mem" {
  user   = aws_iam_user.webrtc_user.name
  groups = [aws_iam_group.webrtc_consultation.name]
}

resource "aws_iam_user_group_membership" "telemetry_mem" {
  user   = aws_iam_user.telemetry_user.name
  groups = [aws_iam_group.wearable_telemetry.name]
}

resource "aws_iam_user_group_membership" "dba_mem" {
  user   = aws_iam_user.dba_user.name
  groups = [aws_iam_group.medical_records_dba.name]
}

resource "aws_iam_user_group_membership" "devsecops_mem" {
  user   = aws_iam_user.devsecops_user.name
  groups = [aws_iam_group.devsecops.name]
}

# ------------------------------------------------------------------------------
# 3. MFA Enforcement Policy (Applies to all 4 groups)
# ------------------------------------------------------------------------------
resource "aws_iam_policy" "force_mfa" {
  name        = "TelemedicineForceMFA"
  description = "Denies all AWS actions except MFA self-setup when MFA is not present."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowViewAccountInfo"
        Effect = "Allow"
        Action = [
          "iam:GetAccountPasswordPolicy",
          "iam:ListVirtualMFADevices"
        ]
        Resource = "*"
      },
      {
        Sid    = "AllowManageOwnVirtualMFADevice"
        Effect = "Allow"
        Action = [
          "iam:CreateVirtualMFADevice",
          "iam:DeleteVirtualMFADevice"
        ]
        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:mfa/*"
      },
      {
        Sid    = "AllowManageOwnUserMFA"
        Effect = "Allow"
        Action = [
          "iam:DeactivateMFADevice",
          "iam:EnableMFADevice",
          "iam:GetUser",
          "iam:ListMFADevices",
          "iam:ResyncMFADevice"
        ]
        Resource = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/$${aws:username}"
      },
      {
        Sid    = "DenyAllExceptListedIfNoMFA"
        Effect = "Deny"
        NotAction = [
          "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice",
          "iam:GetUser",
          "iam:ListMFADevices",
          "iam:ListVirtualMFADevices",
          "iam:ResyncMFADevice",
          "sts:GetSessionToken"
        ]
        Resource = "*"
        Condition = {
          BoolIfExists = {
            "aws:MultiFactorAuthPresent" = "false"
          }
        }
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "mfa_webrtc" {
  group      = aws_iam_group.webrtc_consultation.name
  policy_arn = aws_iam_policy.force_mfa.arn
}

resource "aws_iam_group_policy_attachment" "mfa_telemetry" {
  group      = aws_iam_group.wearable_telemetry.name
  policy_arn = aws_iam_policy.force_mfa.arn
}

resource "aws_iam_group_policy_attachment" "mfa_dba" {
  group      = aws_iam_group.medical_records_dba.name
  policy_arn = aws_iam_policy.force_mfa.arn
}

resource "aws_iam_group_policy_attachment" "mfa_devsecops" {
  group      = aws_iam_group.devsecops.name
  policy_arn = aws_iam_policy.force_mfa.arn
}

# ------------------------------------------------------------------------------
# 4. Least-Privilege Policies per Role
# ------------------------------------------------------------------------------

# Role 1: WebRTC & Consultation (Frontend + Consultation API + EKS read/deploy)
resource "aws_iam_policy" "webrtc_policy" {
  name        = "TelemedicineWebRTCConsultationPolicy"
  description = "Least-privilege access to client/consultation ECR repos, S3 assets, and EKS describe."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ECRAuth"
        Effect = "Allow"
        Action = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Sid    = "ECRConsultationRepos"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:DescribeImages"
        ]
        Resource = [
          "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/telemedicine-client",
          "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/telemedicine-consultation"
        ]
      },
      {
        Sid    = "EKSDescribe"
        Effect = "Allow"
        Action = [
          "eks:DescribeCluster",
          "eks:ListClusters"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3StaticAssets"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::telemedicine-assets-*",
          "arn:aws:s3:::telemedicine-assets-*/*"
        ]
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "webrtc_attach" {
  group      = aws_iam_group.webrtc_consultation.name
  policy_arn = aws_iam_policy.webrtc_policy.arn
}

# Role 2: Wearable Telemetry (Telemetry ECR + SNS Vitals Alerts + CloudWatch)
resource "aws_iam_policy" "telemetry_policy" {
  name        = "TelemedicineWearableTelemetryPolicy"
  description = "Least-privilege access to telemetry ECR repo, SNS vital-sign alerts, and CloudWatch."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ECRAuth"
        Effect = "Allow"
        Action = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Sid    = "ECRTelemetryRepo"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:DescribeImages"
        ]
        Resource = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/telemedicine-telemetry"
      },
      {
        Sid    = "SNSVitalsAlerts"
        Effect = "Allow"
        Action = [
          "sns:Publish",
          "sns:GetTopicAttributes",
          "sns:ListTopics"
        ]
        Resource = "arn:aws:sns:${var.aws_region}:${data.aws_caller_identity.current.account_id}:telemedicine-vitals-*"
      },
      {
        Sid    = "CloudWatchTelemetry"
        Effect = "Allow"
        Action = [
          "cloudwatch:GetMetricData",
          "cloudwatch:ListMetrics",
          "cloudwatch:PutMetricData",
          "logs:DescribeLogGroups",
          "logs:GetLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "telemetry_attach" {
  group      = aws_iam_group.wearable_telemetry.name
  policy_arn = aws_iam_policy.telemetry_policy.arn
}

# Role 3: Medical Records & Prescriptions DBA (RDS + Jump Server + DB Secrets)
resource "aws_iam_policy" "dba_policy" {
  name        = "TelemedicineMedicalRecordsDBAPolicy"
  description = "Least-privilege access to RDS PostgreSQL, Jump Server EC2/SSM, and DB Secrets."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RDSMedicalRecords"
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBSnapshots",
          "rds:CreateDBSnapshot",
          "rds:ModifyDBInstance"
        ]
        Resource = "arn:aws:rds:${var.aws_region}:${data.aws_caller_identity.current.account_id}:db:telemedicine-*"
      },
      {
        Sid    = "JumpServerAccess"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ssm:StartSession",
          "ec2-instance-connect:SendSSHPublicKey"
        ]
        Resource = "*"
        Condition = {
          StringEqualsIfExists = {
            "aws:ResourceTag/Role" = "jump-server"
          }
        }
      },
      {
        Sid    = "DBSecretsRead"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:telemedicine/db/*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "dba_attach" {
  group      = aws_iam_group.medical_records_dba.name
  policy_arn = aws_iam_policy.dba_policy.arn
}

# Role 4: DevSecOps (Security, CI/CD, Budgets, CloudWatch, Infrastructure)
resource "aws_iam_policy" "devsecops_policy" {
  name        = "TelemedicineDevSecOpsPolicy"
  description = "Scoped DevSecOps permissions for security, budgets, CloudWatch, and infra."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DevSecOpsCore"
        Effect = "Allow"
        Action = [
          "budgets:*",
          "cloudwatch:*",
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "ecr:DescribeRepositories",
          "ecr:DescribeImageScanFindings",
          "ecr:GetLifecyclePolicy",
          "eks:*",
          "ec2:*",
          "iam:Get*",
          "iam:List*"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "devsecops_attach" {
  group      = aws_iam_group.devsecops.name
  policy_arn = aws_iam_policy.devsecops_policy.arn
}

# ------------------------------------------------------------------------------
# 5. AWS Budget Alert (Protects Student Lab Credits)
# ------------------------------------------------------------------------------
resource "aws_budgets_budget" "lab_credit_guard" {
  name         = "ece4307-telemedicine-monthly-budget"
  budget_type  = "COST"
  limit_amount = tostring(var.budget_limit_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.alert_email]
  }
}
