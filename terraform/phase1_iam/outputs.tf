output "iam_groups" {
  value = [
    aws_iam_group.webrtc_consultation.name,
    aws_iam_group.wearable_telemetry.name,
    aws_iam_group.medical_records_dba.name,
    aws_iam_group.devsecops.name,
  ]
}

output "iam_users" {
  value = [
    aws_iam_user.webrtc_user.name,
    aws_iam_user.telemetry_user.name,
    aws_iam_user.dba_user.name,
    aws_iam_user.devsecops_user.name,
  ]
}

output "budget_name" {
  value = aws_budgets_budget.lab_credit_guard.name
}
