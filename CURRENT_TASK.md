# Current task

## 11/12/26 — Deploy to gemera-core (done, live)

Brief from director-gts: deploy site + enquiries backend to `gemera-core`.

- [x] Project id in `.firebaserc`, `terraform.tfvars` (committed), AGENTS.md; O2 → DECISIONS.md.
- [x] State bucket `gemera-core-tfstate`; Terraform: APIs, Firestore `(default)` us-central1, Artifact Registry `services`, SAs `enquiries` + `builder`.
- [x] Enquiries on Cloud Run (min 0 / max 2, 1 vCPU / 256 MiB), image pinned by digest.
- [x] Hosting + Firestore rules via `infra/firebase_deploy.sh` (gcloud ADC, not `firebase login`).
- [x] Prod E2E: email + contact POSTs via hosted rewrite → 201 and in Firestore; UI email capture in browser → "Thanks"; invalid input → 400 (bad email, unknown source, missing name, non-JSON); rate limit → 429. Test docs deleted. Screenshots `_dev/screenshots/prod-*.png`.
- [ ] **Operator:** answer DECISIONS_NEEDED.md (prices, copy, video, domain, limiter bypass O7).

### Definition of done
- [x] Live on https://gemera-core.web.app, both forms store to Firestore through the rewrite.
- [x] `terraform validate`/`fmt` ok, plan shows no drift; reproducible from README → DEPLOY.
- [x] Pushed to main.

### Next
Fill operator copy/prices (O3–O5) and redeploy (README → DEPLOY steps 4–5);
decide O7 (direct Cloud Run URL bypasses the rate limiter).

## Earlier

### 11/12/26 — GTS home page + site, ready to deploy (done, not deployed)

Brief from director-gts: build the GTS site modelled on the Citadel site, home
page per `_dev/reference/GTS v1 home.pdf`, enquiries backend, hosting config;
do NOT create cloud resources.

- [x] Flutter web app: home (nav, hero with rays, problem pillars, dashboard video panel, plans, email capture), `/pricing`, `/contact`, `/about`, `/solutions`; unknown → `/`.
- [x] All copy in `lib/src/content.dart`; placeholders marked `TODO(operator)`; no prices.
- [x] Titillium Web; exact colour tokens; responsive (compact < 900 px); reveal/hover motion.
- [x] `backend/enquiries` (Dart shelf, Dockerfile, Firestore) — sources `gts-home`, `gts-contact`; kinds email/contact.
- [x] `firebase.json`, `.firebaserc` (placeholder id), `firestore.rules`, `infra/terraform` (validated), README DEPLOY.
- [x] Desktop + phone screenshots compared to the reference (`_dev/screenshots/`, gitignored); browser E2E of email capture.
- [ ] **Operator:** create the GCP/Firebase project and run README → DEPLOY (steps 1–8).
- [ ] **Operator:** answer DECISIONS_NEEDED.md (prices, plan contents, page copy, video, domain).

#### Definition of done
- [x] `flutter analyze` clean, `flutter test` 29/29, `flutter build web` ok.
- [x] Backend `dart analyze` clean, `dart test` 14 passed / 2 emulator-skipped, `dart compile exe` ok.
- [x] `terraform validate` ok.
- [x] Small commits pushed to main.

#### Next
Deploy once the project exists (README → DEPLOY), then browser E2E on prod
(email capture + contact form land in Firestore `enquiries`).
