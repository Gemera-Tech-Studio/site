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
