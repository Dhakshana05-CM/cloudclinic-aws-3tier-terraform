# Test evidence checklist

Take a screenshot of each item and save it in `docs/screenshots/`.

- [ ] `01-vpc-resource-map.png`: VPC resource map (6 subnets, 2 AZs, IGW, NAT)
- [ ] `02-security-groups.png`: the five security groups and their sources
- [ ] `03-rds-private.png`: RDS details showing Publicly accessible = No
- [ ] `04-target-groups-healthy.png`: both target groups with all targets healthy
- [ ] `05-app-in-browser.png`: the working app with a booked appointment
- [ ] `06-failover-test.png`: terminal output of `scripts/test-failover.sh` (all HTTP 200)
- [ ] `07-asg-replacement.png`: ASG activity showing a replacement instance launched
- [ ] `08-scale-out.png`: ASG scaling after `scripts/load-test.sh`
- [ ] `09-cloudwatch-logs.png`: log groups with streams from several instances
- [ ] `10-cloudwatch-alarms.png`: the alarm list
- [ ] `11-cloudtrail-events.png`: CloudTrail event history
