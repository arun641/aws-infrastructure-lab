# aws-infrastructure-lab

Hands-on AWS labs and helper scripts built while transitioning into cloud
infrastructure work. Covers **AWS CLI v2 setup (with PGP verification), IAM
credential auditing, and EC2/VPC/S3 provisioning**, plus simple reporting.

Everything uses the AWS CLI v2 and standard Bash — no extra dependencies.

## Layout

```
setup/
  install_awscli_v2.sh   # download + GPG-verify + install AWS CLI v2
iam/
  audit_iam_credentials.sh  # flag old keys, no-MFA users, unused credentials
ec2/
  launch_instance.sh     # launch a tagged instance in a chosen subnet
vpc/
  create_vpc.sh          # VPC + public subnet + IGW + route table
s3/
  create_bucket.sh       # private, versioned, encrypted bucket
reports/
  account_report.sh      # quick inventory across EC2 / S3 / IAM
```

## Prerequisites

- An AWS account and credentials configured (`aws configure`) with least
  privilege for the actions you run.
- `bash`, `curl`, `gpg`, and `unzip`.

## Quick start

```bash
./setup/install_awscli_v2.sh          # verifies the download signature
aws configure                         # set key, secret, region
./iam/audit_iam_credentials.sh
./vpc/create_vpc.sh --cidr 10.20.0.0/16 --name lab
./ec2/launch_instance.sh --name web --type t3.micro --subnet subnet-xxxx
./s3/create_bucket.sh my-unique-lab-bucket
./reports/account_report.sh
```

> These are lab scripts — review them before running against a real account,
> and always operate under an IAM role/user scoped to what you actually need.

## License

MIT
