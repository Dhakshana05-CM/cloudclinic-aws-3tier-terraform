# CloudClinic: Highly Available 3-Tier Web Application on AWS

An appointment-booking web app deployed on a highly available, secure 3-tier architecture in AWS, defined entirely as Terraform code.

## Architecture

```mermaid
flowchart TD
  U[Users] --> R53[Route 53 - optional]
  R53 --> PALB[Public ALB<br/>public subnets, 2 AZs]
  U --> PALB
  PALB --> WEB[Web tier: Nginx<br/>Auto Scaling Group, private subnets]
  WEB --> IALB[Internal ALB]
  IALB --> APP[App tier: Tomcat 9 + Java 17<br/>Auto Scaling Group, private subnets]
  APP --> RDS[(RDS MySQL<br/>private DB subnets)]
  APP -.-> SSM[SSM Parameter Store<br/>DB password]
  WEB -.-> CW[CloudWatch Logs + Alarms]
  APP -.-> CW
  NAT[NAT Gateway] -.-> IGW[Internet Gateway]
```

| Layer | Details |
|---|---|
| Network | VPC `10.0.0.0/16`, 2 AZs, 2 public + 2 private app + 2 private DB subnets, IGW, NAT Gateway, S3 gateway endpoint |
| Web tier | Nginx reverse proxy on EC2, Auto Scaling (min 2, max 4), behind a public ALB |
| App tier | Tomcat 9 on EC2, Auto Scaling (min 2, max 4), behind an internal ALB, CPU target tracking at 60% |
| Data tier | RDS MySQL 8.0 in private subnets, encrypted, not publicly accessible (Multi-AZ optional) |
| Security | Chained security groups (each tier only accepts traffic from the tier in front), IAM role with least privilege, DB password in SSM Parameter Store, IMDSv2 only, no SSH (Session Manager instead) |
| Monitoring | CloudWatch agent log shipping, 6 CloudWatch alarms to SNS email, optional CloudTrail |

The web and app instances share the two private "app" subnets and are separated by security groups.

## Prerequisites
1. An AWS account and an IAM user with permissions to create the resources above.
2. [Terraform](https://developer.hashicorp.com/terraform/install) 1.5 or newer and the [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), with credentials configured (`aws configure`).
3. Region defaults to `ap-south-1` (Mumbai).

## Deploy
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set alert_email
terraform init
terraform apply
```
Or run `scripts/deploy.sh`. It takes about 10 to 15 minutes. Open the `app_url` output, allowing 3 to 5 minutes for instances to pass health checks.

If you chose an `alert_email`, confirm the SNS subscription email, or alarms will not be delivered.

## Cost warning
The NAT Gateway, two ALBs, four EC2 instances and RDS all bill by the hour. Expect roughly a few dollars per day (check current AWS pricing). Build, test, collect screenshots, then run `scripts/destroy.sh`.

## Test it
| Test | How | Expected |
|---|---|---|
| Works end to end | Open `app_url`, book an appointment | Appointment appears in the list |
| Load balancing | Refresh the page several times | "Served by app instance" changes |
| Instance failure | `scripts/test-failover.sh` | HTTP 200 throughout, ASGs launch replacements |
| AZ resilience | Stop all instances in one AZ in the EC2 console | Site stays up on the other AZ |
| Auto scaling | `scripts/load-test.sh` | App ASG desired capacity rises above 2 |
| DB is private | RDS console: Publicly accessible = No; `db-sg` only allows `app-sg` | No internet path to the database |
| Logging | CloudWatch Logs: `/cloudclinic/tomcat`, `/cloudclinic/nginx-access` | Logs from all instances |
| Audit | CloudTrail event history | Your API calls are listed |

Save screenshots in `docs/screenshots/` (see `docs/test-evidence.md`).

## Optional settings
- `db_multi_az = true` for a standby database in the second AZ.
- `create_cloudtrail = true` to create a trail (skip if you made one in the console).
- `domain_name` and `hosted_zone_id` for a Route 53 alias record.

## Troubleshooting
- **Targets unhealthy in the ALB:** check `/var/log/user-data.log` on an instance (connect with Session Manager) and `journalctl -u tomcat` or `systemctl status nginx`.
- **Terraform error saying a service or instance type is not allowed:** some accounts (for example the AWS Free Plan) restrict services. Keep `db_multi_az = false` and `instance_type = "t3.micro"`, or upgrade the account plan.
- **Page shows "Database unavailable":** the app tier cannot reach RDS. Check `db-sg` allows 3306 from `app-sg`, and that RDS has finished creating.

## Production improvements (not included, good talking points)
HTTPS with ACM and a redirect on the ALB, WAF on the public ALB, one NAT Gateway per AZ, Multi-AZ RDS with longer backups, remote Terraform state in S3 with locking, a CI/CD pipeline (Jenkins) that deploys the app instead of S3 sync at boot.

## Cleanup
```bash
cd terraform && terraform destroy
```
