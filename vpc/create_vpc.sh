#!/usr/bin/env bash
#
# create_vpc.sh — create a VPC with one public subnet, IGW, and route table.
#
#   create_vpc.sh --cidr 10.20.0.0/16 --name lab [--az ap-south-1a]
#
set -euo pipefail
command -v aws >/dev/null || { echo "aws CLI not found" >&2; exit 1; }

CIDR="10.20.0.0/16"; NAME="lab"; AZ=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --cidr) CIDR="$2"; shift 2 ;;
        --name) NAME="$2"; shift 2 ;;
        --az)   AZ="$2"; shift 2 ;;
        *) echo "unknown arg: $1" >&2; exit 1 ;;
    esac
done
SUBNET_CIDR="${CIDR%.*.*}.1.0/24"

tag() { echo "ResourceType=$1,Tags=[{Key=Name,Value=${NAME}-$2}]"; }

echo "creating VPC ${CIDR}..."
VPC_ID=$(aws ec2 create-vpc --cidr-block "$CIDR" \
    --tag-specifications "$(tag vpc vpc)" \
    --query 'Vpc.VpcId' --output text)
aws ec2 modify-vpc-attribute --vpc-id "$VPC_ID" --enable-dns-hostnames

echo "creating internet gateway..."
IGW_ID=$(aws ec2 create-internet-gateway \
    --tag-specifications "$(tag internet-gateway igw)" \
    --query 'InternetGateway.InternetGatewayId' --output text)
aws ec2 attach-internet-gateway --vpc-id "$VPC_ID" --internet-gateway-id "$IGW_ID"

echo "creating public subnet ${SUBNET_CIDR}..."
SUBNET_ID=$(aws ec2 create-subnet --vpc-id "$VPC_ID" --cidr-block "$SUBNET_CIDR" \
    ${AZ:+--availability-zone "$AZ"} \
    --tag-specifications "$(tag subnet public)" \
    --query 'Subnet.SubnetId' --output text)
aws ec2 modify-subnet-attribute --subnet-id "$SUBNET_ID" --map-public-ip-on-launch

echo "creating route table + default route..."
RT_ID=$(aws ec2 create-route-table --vpc-id "$VPC_ID" \
    --tag-specifications "$(tag route-table public)" \
    --query 'RouteTable.RouteTableId' --output text)
aws ec2 create-route --route-table-id "$RT_ID" \
    --destination-cidr-block 0.0.0.0/0 --gateway-id "$IGW_ID" >/dev/null
aws ec2 associate-route-table --route-table-id "$RT_ID" --subnet-id "$SUBNET_ID" >/dev/null

echo "done:"
echo "  VPC    : $VPC_ID"
echo "  Subnet : $SUBNET_ID"
echo "  IGW    : $IGW_ID"
