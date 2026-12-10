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

Nothing has been created in the cloud yet. One-time setup, in order:

1. **Create the GCP project** and add Firebase to it (console). Note the
   project id, then link billing (Cloud Run and Cloud Build need it).
2. **Put the project id in** `.firebaserc` (replace `TODO-gts-project-id`) and
   copy `infra/terraform/terraform.tfvars.example` to `terraform.tfvars`
   with the same id (that file is gitignored).
3. **Authenticate:** `gcloud auth login`, `gcloud auth application-default login`,
   `firebase login`.
4. **Terraform state bucket** (once):
   `GTS_PROJECT=<id> infra/terraform/bootstrap_state.sh`
5. **Infrastructure** (APIs, Firestore, Artifact Registry, IAM):
   ```sh
   cd infra/terraform
   terraform init -backend-config="bucket=<id>-tfstate"
   terraform apply
   ```
6. **Enquiries service** (Cloud Build → pinned digest → Cloud Run, public
   invoker): `GTS_PROJECT=<id> infra/terraform/deploy_enquiries.sh`
7. **Site + Firestore rules:**
   ```sh
   flutter build web --release
   firebase deploy --only hosting,firestore
   ```
8. **Custom domain** (when chosen): set `domains = ["<apex>", "www.<apex>"]` in
   `terraform.tfvars`, `terraform apply`, then add the records from
   `terraform output required_dns` at the DNS registrar.

No secrets are needed anywhere: the service reaches Firestore with its own
service account (`enquiries`, `roles/datastore.user`).
