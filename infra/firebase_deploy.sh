#!/usr/bin/env bash
# Deploys Hosting and the Firestore rules as the gcloud application-default
# identity, not whatever account `firebase login` holds on this machine: the
# CLI is run with an empty config dir, so it has no stored login and falls
# back to Application Default Credentials (`gcloud auth application-default
# login`, or GOOGLE_APPLICATION_CREDENTIALS pointing at a service-account key).
# Usage: infra/firebase_deploy.sh [--only hosting|firestore|hosting,firestore]
set -euo pipefail
cd "$(dirname "$0")/.."
ADC=${GOOGLE_APPLICATION_CREDENTIALS:-$HOME/.config/gcloud/application_default_credentials.json}
[ -f "$ADC" ] || { echo "No ADC: run gcloud auth application-default login" >&2; exit 1; }
PROJECT=$(python3 -c "import json; print(json.load(open('.firebaserc'))['projects']['default'])")
CFG=$(mktemp -d); trap 'rm -rf "$CFG"' EXIT
export XDG_CONFIG_HOME=$CFG GOOGLE_APPLICATION_CREDENTIALS=$ADC GOOGLE_CLOUD_QUOTA_PROJECT=$PROJECT
firebase deploy --project "$PROJECT" --non-interactive "${@:---only=hosting,firestore}"
