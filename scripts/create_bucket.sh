#!/usr/bin/env bash
set -euo pipefail
REGION="us-east-1"
SUFFIX="-fp26" 

for ENV in dev staging prod; do
  B="heh-tfstate-${ENV}${SUFFIX}"
  aws s3api create-bucket --bucket "$B" --region "$REGION" || echo "$B existe deja"
  aws s3api put-public-access-block --bucket "$B" --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  aws s3api put-bucket-versioning --bucket "$B" --versioning-configuration Status=Enabled
  aws s3api put-bucket-encryption --bucket "$B" --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  echo "$B OK"
done
aws s3 ls