09/12/26 [FEAT] `dev-pro-large` Set up the GTS site as a standard Vral Altos project under the GTS domain: standard project files, skills, agent settings; remote Gemera-Tech-Studio/site.
- A AGENTS.md
- A CLAUDE.md
- A CURRENT_TASK.md
- A CURRENT_RELEASE.md
- A DECISIONS.md
- A DECISIONS_NEEDED.md

11/12/26 00:01 [FEAT] (e037055, a574b89, be1405a, f432a7e) `dev-pro-large` Built GTS site v1 from director-gts's brief, modelled on the Citadel site and the v1 home reference: Flutter web app (Titillium Web, exact colour tokens, responsive, reveal motion) with home (nav, hero rays, problem pillars, dashboard video panel, plans, email capture), /pricing, /contact (form, ?plan=), /about, /solutions, unknown → /; all copy in content.dart with TODO(operator) placeholders and no prices; enquiries backend for gts-home/gts-contact (earlier commit ebcc688); Firebase Hosting config, deny-all Firestore rules, Terraform for APIs/Firestore/Artifact Registry/Cloud Run/domains with project id as a variable; README with DEPLOY steps. Not deployed: no cloud resources created. 29 widget tests, backend 14 tests, terraform validate, desktop/phone screenshots and local browser E2E all pass.
- A lib/main.dart
- A lib/src/content.dart
- A lib/src/router.dart
- A lib/src/site_controller.dart
- A lib/src/enquiry_client.dart
- A lib/src/design/
- A lib/src/sections/
- A lib/src/pages/
- A web/index.html
- A firebase.json
- A .firebaserc
- A firestore.rules
- A infra/terraform/
- M README.md
- M .gitignore

11/12/26 11:10 [FEAT] (b488f91, 08ce62a) `dev-pro-large` Deployed the GTS site to GCP project gemera-core (brief from director-gts): state bucket via bootstrap script; Terraform applied APIs (+firebaserules, iam), Firestore (default) us-central1, Artifact Registry, enquiries SA, and a new dedicated Cloud Build `builder` SA (Compute default SA doesn't exist without the Compute API); enquiries image built by Cloud Build with Cloud-Logging-only config, pinned by digest, Cloud Run min 0/max 2; Hosting + Firestore rules deployed through a new ADC-based Firebase deploy script (machine's firebase login is another account). Prod E2E: curl email + contact via hosted rewrite → 201 and in Firestore, browser UI email capture → success, invalid inputs 400, limiter 429; test docs deleted. Found that the public Cloud Run URL lets a spoofed X-Forwarded-For bypass the rate limiter (O7). Live: https://gemera-core.web.app.
- M .firebaserc
- M .gitignore
- A infra/firebase_deploy.sh
- A infra/terraform/cloudbuild_enquiries.yaml
- M infra/terraform/deploy_enquiries.sh
- A infra/terraform/images.auto.tfvars
- M infra/terraform/main.tf
- A infra/terraform/terraform.tfvars
- M README.md
- M DECISIONS.md
- M DECISIONS_NEEDED.md
- M AGENTS.md

26/12/26 14:00 [FEAT] `director-gts` The Firebase deploy runs as the deploy account va-ds-whs, not as whoever is signed in. Reads tried live; no deployment made.
- A infra/firebase_as.sh
- M infra/firebase_deploy.sh
- M README.md
