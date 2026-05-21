#!/usr/bin/env bash
#
# launch_instance.sh — launch a tagged EC2 instance into a subnet.
# Resolves the latest Ubuntu 24.04 AMI via SSM public parameters.
#
#   launch_instance.sh --name web --type t3.micro --subnet subnet-xxxx [--key mykey]
#
set -euo pipefail
command -v aws >/dev/null || { echo "aws CLI not found" >&2; exit 1; }

NAME="lab-instance"; TYPE="t3.micro"; SUBNET=""; KEY=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --name)   NAME="$2"; shift 2 ;;
        --type)   TYPE="$2"; shift 2 ;;
        --subnet) SUBNET="$2"; shift 2 ;;
        --key)    KEY="$2"; shift 2 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done
[[ -z "$SUBNET" ]] && { echo "--subnet is required" >&2; exit 1; }

echo "resolving latest Ubuntu 24.04 AMI..."
AMI=$(aws ssm get-parameters \
    --names /aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
    --query 'Parameters[0].Value' --output text)
echo "  AMI: $AMI"

echo "launching ${TYPE} '${NAME}'..."
IID=$(aws ec2 run-instances \
    --image-id "$AMI" --instance-type "$TYPE" --subnet-id "$SUBNET" \
    ${KEY:+--key-name "$KEY"} \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=${NAME}}]" \
    --query 'Instances[0].InstanceId' --output text)

echo "waiting for instance to run..."
aws ec2 wait instance-running --instance-ids "$IID"
IP=$(aws ec2 describe-instances --instance-ids "$IID" \
    --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

echo "launched: $IID  (public IP: ${IP:-none})"
