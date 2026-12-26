#!/usr/bin/env bash
# Deploys Hosting and the Firestore rules as GTS's deploy account (firebase_as.sh),
# not as whoever is signed in on this machine.
# Usage: infra/firebase_deploy.sh [--only hosting|firestore|hosting,firestore]
set -euo pipefail
cd "$(dirname "$0")/.."
PROJECT=$(python3 -c "import json; print(json.load(open('.firebaserc'))['projects']['default'])")
infra/firebase_as.sh deploy --project "$PROJECT" --non-interactive "${@:---only=hosting,firestore}"
