#!/usr/bin/env bash
# Burns CPU on the app instances via SSM Run Command so the Auto Scaling policy scales out.
set -euo pipefail
cd "$(dirname "$0")/../terraform"
REGION=$(terraform output -raw region)
APP_ASG=$(terraform output -raw app_asg_name)

IDS=$(aws ec2 describe-instances --region "$REGION" \
  --filters "Name=tag:aws:autoscaling:groupName,Values=$APP_ASG" "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].InstanceId' --output text)
[ -n "$IDS" ] || { echo "No running app instances found"; exit 1; }

PARAMS=$(mktemp)
cat > "$PARAMS" <<'JSON'
{"commands":["timeout 600 sh -c 'for i in 1 2; do (while :; do :; done) & done; wait'"]}
JSON

echo "Starting 10 minutes of CPU load on: $IDS"
aws ssm send-command --region "$REGION" --document-name AWS-RunShellScript \
  --instance-ids $IDS --parameters "file://$PARAMS" > /dev/null

echo "Watching the ASG (scale-out usually appears after 3-5 minutes). Ctrl+C to stop watching."
for _ in $(seq 1 30); do
  n=$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$APP_ASG" --region "$REGION" \
      --query 'AutoScalingGroups[0].DesiredCapacity' --output text)
  echo "$(date +%T)  desired capacity: $n"
  sleep 30
done
