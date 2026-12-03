#!/usr/bin/env bash
# Terminates one web and one app instance, then watches the site stay up
# while the Auto Scaling groups replace them.
set -euo pipefail
cd "$(dirname "$0")/../terraform"
URL=$(terraform output -raw app_url)
REGION=$(terraform output -raw region)
WEB_ASG=$(terraform output -raw web_asg_name)
APP_ASG=$(terraform output -raw app_asg_name)

kill_one() {
  local id
  id=$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$1" --region "$REGION" \
        --query 'AutoScalingGroups[0].Instances[?LifecycleState==`InService`].InstanceId | [0]' --output text)
  echo "Terminating $id from $1"
  aws ec2 terminate-instances --instance-ids "$id" --region "$REGION" > /dev/null
}

kill_one "$WEB_ASG"
kill_one "$APP_ASG"

echo "Requesting $URL every 10s for 6 minutes (expect 200 throughout):"
for _ in $(seq 1 36); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "$URL" || echo "ERR")
  echo "$(date +%T)  HTTP $code"
  sleep 10
done
echo "Now check the EC2 console: the ASGs should have launched replacement instances."
