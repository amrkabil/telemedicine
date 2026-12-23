output "vpc_id" {
  value = aws_vpc.main.id
}

output "jump_server_public_ip" {
  value = aws_instance.jump_server.public_ip
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "eks_cluster_name" {
  value = aws_eks_cluster.main.name
}

output "sns_topic_arn" {
  value = aws_sns_topic.vitals_alerts.arn
}

output "ecr_repository_urls" {
  value = { for k, r in aws_ecr_repository.repos : k => r.repository_url }
}
