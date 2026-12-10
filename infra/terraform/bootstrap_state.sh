#!/usr/bin/env bash
# Creates the bucket that holds this root's Terraform state. Terraform cannot
# create the bucket its own backend lives in, so this one resource is made by
# script, once. Safe to re-run: it does nothing if the bucket exists.
# Usage: GTS_PROJECT=<project-id> infra/terraform/bootstrap_state.sh
set -euo pipefail
PROJECT=${GTS_PROJECT:?set GTS_PROJECT to the GCP project id}
BUCKET=$PROJECT-tfstate
if gcloud storage buckets describe "gs://$BUCKET" --project "$PROJECT" >/dev/null 2>&1; then
  echo "gs://$BUCKET exists"; exit 0
fi
gcloud storage buckets create "gs://$BUCKET" --project "$PROJECT" \
  --location us-central1 --uniform-bucket-level-access \
  --public-access-prevention --default-storage-class STANDARD
gcloud storage buckets update "gs://$BUCKET" --versioning \
  --update-labels=owner=gts,app=gts-site,managed-by=bootstrap-script,purpose=terraform-state
