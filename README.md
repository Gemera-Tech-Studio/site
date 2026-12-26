# GTS site

The public website of **Gemera Tech Studio**: a Flutter web app (`lib/`),
served by Firebase Hosting, with one Dart backend service (`backend/enquiries`)
on Cloud Run that stores what visitors leave in Firestore. Nothing is emailed.

## Structure

```
lib/
  main.dart                 app, router provider, theme (Titillium Web)
  src/content.dart          ALL copy, plans, media, paths — edit text here
  src/router.dart           go_router routes
  src/site_controller.dart  menu state, "scroll to section" navigation
  src/enquiry_client.dart   POST /api/enquiries (email capture, contact form)
  src/design/               tokens (colours, type, motion, layout), buttons,
                            fields, reveal animation, wordmark, page scaffold
  src/sections/             nav bar, hero, pillars, dashboard video,
                            email capture, contact form
  src/pages/                home, pricing, contact, about/solutions
test/                       widget tests (fonts loaded in flutter_test_config)
backend/enquiries/          Dart shelf service + Dockerfile (own README)
infra/terraform/            Firestore, Artifact Registry, Cloud Run, domains
firebase.json, .firebaserc  Hosting (build/web) + /api/enquiries → Cloud Run
firestore.rules             deny-all: only the service (by IAM) touches data
```

## Routes

| Path         | Page |
|--------------|------|
| `/`          | Home: hero, problem pillars, dashboard video, plans, email capture |
| `/solutions` | Solutions (placeholder copy) |
| `/pricing`   | Plans SOLO / GROWTH / SCALE; "Ask about a plan" → `/contact?plan=<id>` |
| `/contact`   | Contact form (`?plan=solo\|growth\|scale` preselects a plan) |
| `/about`     | About (placeholder copy) |

Any other path redirects to `/`. URLs are real paths (`usePathUrlStrategy`);
Hosting answers every path with `index.html`.

## Placeholders to fill (all in `lib/src/content.dart`, marked `TODO(operator)`)

- Plan prices (`Pricing to be announced`) and what each plan includes.
- About, Solutions, Pricing and Contact page copy.
- `SiteMedia.dashboardVideo`: a URL or `assets/…` path for the dashboard
  video. Until set, the panel shows a "VIDEO" placeholder.

## Develop

```sh
flutter pub get
flutter run -d chrome          # /api/enquiries is not served locally
flutter analyze && flutter test
flutter build web --release    # → build/web
```

Backend: `cd backend/enquiries && dart test` (see its README for the
Firestore-emulator tests).

## Enquiries

`POST /api/enquiries` (same origin, via the Hosting rewrite):

- Home "Get started": `{"email": "...", "source": "gts-home"}` — one Firestore
  document per address; repeats bump `submissions`.
- Contact form: `{"source": "gts-contact", "kind": "contact", "name", "contact",
  "message", "company"?, "plan"?}` — one document per submission.

Documents land in collection `enquiries` with `status: "new"`; read them in
the Firebase console. Allowed sources are `enquiry_sources` in
`infra/terraform/enquiries.tf`. A hidden `website` field is a honeypot; the
service rate-limits 5 requests per address per 10 minutes per instance.

## DEPLOY

**Live** (project `gemera-core`, region `us-central1`):

- Site: https://gemera-core.web.app (also https://gemera-core.firebaseapp.com)
- API: `https://gemera-core.web.app/api/enquiries` → Cloud Run `enquiries`
- Enquiries: Firestore `(default)` → collection `enquiries` (Firebase console)

Everything is in the repo: the project id is in `.firebaserc` and
`infra/terraform/terraform.tfvars`; the deployed image digest is pinned in
`infra/terraform/images.auto.tfvars`. Identity: GTS's deploy account,
`va-ds-whs@vral-altos.iam.gserviceaccount.com`, which the Firebase scripts impersonate
from the gcloud application-default login. For gcloud and Terraform set
`CLOUDSDK_AUTH_IMPERSONATE_SERVICE_ACCOUNT` and `GOOGLE_IMPERSONATE_SERVICE_ACCOUNT`
to it. The Firebase CLI's own `firebase login` is **not** used (see step 5).

From a fresh checkout, in order (all idempotent):

1. **State bucket** (the one resource made by script, not Terraform):
   `GTS_PROJECT=gemera-core infra/terraform/bootstrap_state.sh`
2. **Infrastructure** (APIs, Firestore, Artifact Registry, service accounts):
   ```sh
   cd infra/terraform
   terraform init -backend-config="bucket=gemera-core-tfstate"
   terraform apply
   ```
3. **Enquiries service** — Cloud Build (as the `builder` SA,
   `cloudbuild_enquiries.yaml`) → digest pinned in `images.auto.tfvars` →
   `terraform apply` (Cloud Run, min 0 / max 2 instances, 1 vCPU / 256 MiB,
   public invoker): `GTS_PROJECT=gemera-core infra/terraform/deploy_enquiries.sh`.
   Commit the updated `images.auto.tfvars`.
4. **Build the site:** `flutter build web --release`
5. **Hosting + Firestore rules:** `infra/firebase_deploy.sh`
   (default `--only=hosting,firestore`). It runs the Firebase CLI as the
   deploy account (`infra/firebase_as.sh`), not whichever account is signed in.
6. **Custom domain** (when chosen): set `domains = ["<apex>", "www.<apex>"]` in
   `terraform.tfvars`, `terraform apply`, then add the records from
   `terraform output required_dns` at the DNS registrar.

No secrets are needed anywhere: the service reaches Firestore with its own
service account (`enquiries`, `roles/datastore.user`).

Monthly cost at current traffic: ~SGD 0–1 (Cloud Run scales to zero; Hosting,
Firestore, Cloud Build and Artifact Registry within free tiers; Artifact
Registry keeps 10 images and drops ones older than 30 days).
