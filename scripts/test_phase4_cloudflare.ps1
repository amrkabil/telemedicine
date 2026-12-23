# Phase 4: Cloudflare Zero-Trust, WAF, DDoS & Origin-Block Safe Test Script
# Replace $DOMAIN with your Cloudflare-proxied domain and $ALB_DNS with your AWS ALB DNS name.

param(
    [string]$Domain = "https://telemed.example.com",
    [string]$AlbDns = "http://your-alb-dns.eu-central-1.elb.amazonaws.com"
)

Write-Host "=== 1. Normal Traffic via Cloudflare Edge (Expected: 200 OK) ===" -ForegroundColor Cyan
curl.exe -s -o NUL -w "HTTP Status: %{http_code}`n" "$Domain/"

Write-Host "`n=== 2. WAF SQLi Safe Test via Cloudflare (Expected: 403 Forbidden) ===" -ForegroundColor Cyan
curl.exe -s -o NUL -w "HTTP Status: %{http_code}`n" "$Domain/?id=1%27%20OR%201%3D1--"

Write-Host "`n=== 3. Direct AWS Origin Access Test (Expected: Timeout / Blocked by ALB SG) ===" -ForegroundColor Cyan
curl.exe -m 5 -s -o NUL -w "HTTP Status: %{http_code}`n" "$AlbDns/"
