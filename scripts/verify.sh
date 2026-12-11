#!/bin/bash
# Verification commands used to test the CDN. Run in AWS CloudShell or any terminal.
# Usage: ./verify.sh d1234abcd.cloudfront.net images/hero.png YOUR-BUCKET-NAME

DOMAIN="${1:?CloudFront domain, e.g. d1234abcd.cloudfront.net}"
IMAGE="${2:?image path, e.g. images/hero.png}"
BUCKET="${3:?bucket name}"

echo "== 1. Edge caching: run twice, expect Miss then Hit =="
for i in 1 2; do
  curl -sI "https://$DOMAIN/index.html" | grep -i -E "^(HTTP|x-cache|x-amz-cf-pop|age)"
  echo "--"
done

echo "== 2. HTTP to HTTPS redirect: expect 301 and Location: https://... =="
curl -sI "http://$DOMAIN/index.html" | grep -i -E "^(HTTP|location|x-cache)"

echo "== 3. Latency from CloudFront (3 runs) =="
for i in 1 2 3; do
  curl -o /dev/null -s -w "CloudFront run $i: %{time_total}s\n" "https://$DOMAIN/$IMAGE"
done

echo "== 4. Latency from S3 directly (presigned URL, bucket stays private) =="
URL=$(aws s3 presign "s3://$BUCKET/$IMAGE" --expires-in 300)
curl -o /dev/null -s -w "S3 direct: %{time_total}s\n" "$URL"

echo "== 5. Direct S3 object URL without credentials: expect 403 AccessDenied =="
curl -s -o /dev/null -w "HTTP status: %{http_code}\n" "https://$BUCKET.s3.amazonaws.com/$IMAGE"
