# Current task

## 11/12/26 — GTS home page + site, ready to deploy (done, not deployed)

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

### Definition of done
- [x] `flutter analyze` clean, `flutter test` 29/29, `flutter build web` ok.
- [x] Backend `dart analyze` clean, `dart test` 14 passed / 2 emulator-skipped, `dart compile exe` ok.
- [x] `terraform validate` ok.
- [x] Small commits pushed to main.

### Next
Deploy once the project exists (README → DEPLOY), then browser E2E on prod
(email capture + contact form land in Firestore `enquiries`).
