#!/usr/bin/env bash
# Builds the enquiries image with Cloud Build, pins it by digest in
# images.auto.tfvars, and applies. The digest — not a tag — is what Terraform
# deploys, so an apply always runs exactly the image that was built.
# Usage: GTS_PROJECT=<project-id> infra/terraform/deploy_enquiries.sh
set -euo pipefail
cd "$(dirname "$0")"
PROJECT=${GTS_PROJECT:?set GTS_PROJECT to the GCP project id}
IMAGE=us-central1-docker.pkg.dev/$PROJECT/services/enquiries
TAG=$(date -u +%Y%m%d-%H%M%S)

gcloud builds submit ../../backend/enquiries \
  --project "$PROJECT" --region us-central1 --tag "$IMAGE:$TAG" --quiet

DIGEST=$(gcloud artifacts docker images describe "$IMAGE:$TAG" \
  --project "$PROJECT" --format='value(image_summary.digest)')
echo "enquiries_image = \"$IMAGE@$DIGEST\"" > images.auto.tfvars
echo "pinned $IMAGE@$DIGEST"

terraform apply -input=false -auto-approve
