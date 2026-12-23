variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "admin_cidr" {
  description = "Your public IP CIDR (e.g. 1.2.3.4/32) for Jump Server SSH"
  type        = string
  default     = "127.0.0.1/32"
}

variable "ssh_key_name" {
  description = "Existing EC2 Key Pair name for Jump Server"
  type        = string
  default     = "telemedicine-jump-key"
}

variable "alert_email" {
  type    = string
  default = "student-team@example.com"
}

variable "cloudflare_ipv4_cidrs" {
  description = "Cloudflare IPv4 ranges to block direct AWS origin access"
  type        = list(string)
  default = [
    "173.245.48.0/20", "103.21.244.0/22", "103.22.200.0/22", "103.31.4.0/22",
    "141.101.64.0/18", "108.162.192.0/18", "190.93.240.0/20", "188.114.96.0/20",
    "197.234.240.0/22", "198.41.128.0/17", "162.158.0.0/15", "104.16.0.0/13",
    "104.24.0.0/14", "172.64.0.0/13", "131.0.72.0/22"
  ]
}
