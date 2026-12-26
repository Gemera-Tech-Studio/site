#!/usr/bin/env bash
# Runs the Firebase CLI as GTS's deploy account, never as the person signed in here:
#   infra/firebase_as.sh hosting:channel:list --project gemera-core
# The CLI gets an empty config dir (so no `firebase login`) and, where there is a gcloud application-default
# login, credentials that impersonate DEPLOY_SA. Without one (the Devstation) the machine already is that account.
# The same file is in GTS/Oneboard (tool/firebase_as.sh).
set -euo pipefail
DEPLOY_SA=${DEPLOY_SA:-va-ds-whs@vral-altos.iam.gserviceaccount.com}
ADC=${GOOGLE_APPLICATION_CREDENTIALS:-$HOME/.config/gcloud/application_default_credentials.json}
CFG=$(mktemp -d); trap 'rm -rf "$CFG"' EXIT
if [ -f "$ADC" ]; then
  (umask 077; python3 - "$ADC" "$DEPLOY_SA" > "$CFG/adc.json" <<'PY'
import json, sys
adc, sa = json.load(open(sys.argv[1])), sys.argv[2]
source = adc.get("source_credentials", adc)
json.dump({"type": "impersonated_service_account", "delegates": [], "source_credentials": source,
           "service_account_impersonation_url":
           f"https://iamcredentials.googleapis.com/v1/projects/-/serviceAccounts/{sa}:generateAccessToken"}, sys.stdout)
PY
  )
  export GOOGLE_APPLICATION_CREDENTIALS=$CFG/adc.json
else
  unset GOOGLE_APPLICATION_CREDENTIALS
fi
export XDG_CONFIG_HOME=$CFG GOOGLE_CLOUD_QUOTA_PROJECT=${GOOGLE_CLOUD_QUOTA_PROJECT:-gemera-core}
firebase "$@"
