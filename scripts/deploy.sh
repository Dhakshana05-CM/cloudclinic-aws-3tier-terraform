#!/usr/bin/env bash
# Build everything. Takes roughly 10-15 minutes (RDS is the slow part).
set -euo pipefail
cd "$(dirname "$0")/../terraform"
[ -f terraform.tfvars ] || cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
echo
echo "Open this URL (give instances 3-5 minutes to pass health checks):"
terraform output -raw app_url; echo
