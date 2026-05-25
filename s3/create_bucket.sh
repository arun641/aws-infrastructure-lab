#!/usr/bin/env bash
#
# create_bucket.sh — create a private, versioned, encrypted S3 bucket
# with public access fully blocked.
#
#   create_bucket.sh <bucket-name> [region]
#
set -euo pipefail
command -v aws >/dev/null || { echo "aws CLI not found" >&2; exit 1; }

BUCKET="${1:?usage: $0 <bucket-name> [region]}"
REGION="${2:-$(aws configure get region)}"
: "${REGION:=us-east-1}"

echo "creating bucket ${BUCKET} in ${REGION}..."
if [[ "$REGION" == "us-east-1" ]]; then
    aws s3api create-bucket --bucket "$BUCKET"
else
    aws s3api create-bucket --bucket "$BUCKET" \
        --create-bucket-configuration "LocationConstraint=${REGION}"
fi

echo "blocking all public access..."
aws s3api put-public-access-block --bucket "$BUCKET" \
    --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo "enabling versioning..."
aws s3api put-bucket-versioning --bucket "$BUCKET" \
    --versioning-configuration Status=Enabled

echo "enabling default encryption (SSE-S3)..."
aws s3api put-bucket-encryption --bucket "$BUCKET" \
    --server-side-encryption-configuration \
    '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

echo "bucket ${BUCKET} ready (private, versioned, encrypted)."
