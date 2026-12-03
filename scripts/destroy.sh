#!/usr/bin/env bash
# Delete everything to stop charges (NAT Gateway, ALBs, RDS and EC2 bill hourly).
set -euo pipefail
cd "$(dirname "$0")/../terraform"
terraform destroy
