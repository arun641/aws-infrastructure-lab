#!/usr/bin/env bash
#
# account_report.sh — quick inventory of an AWS account (EC2 / S3 / IAM).
# Read-only. Useful as a daily/weekly snapshot.
#
set -euo pipefail
command -v aws >/dev/null || { echo "aws CLI not found" >&2; exit 1; }

echo "=== AWS account report @ $(date '+%Y-%m-%d %H:%M') ==="
echo "identity:"
aws sts get-caller-identity --query '{Account:Account,Arn:Arn}' --output table

echo; echo "--- EC2 instances ---"
aws ec2 describe-instances \
    --query 'Reservations[].Instances[].{ID:InstanceId,Type:InstanceType,State:State.Name,Name:Tags[?Key==`Name`]|[0].Value}' \
    --output table

echo; echo "--- S3 buckets ---"
aws s3api list-buckets --query 'Buckets[].Name' --output table

echo; echo "--- IAM users ---"
aws iam list-users --query 'Users[].{User:UserName,Created:CreateDate}' --output table

echo "=== end of report ==="
