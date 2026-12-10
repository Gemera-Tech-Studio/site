# Decisions needed

**This file holds open questions only.** The moment one is answered, its text
moves to `DECISIONS.md` — question and answer together — and leaves here.

## Open questions

- **O2 — GCP project id.** Which project hosts the site? Put it in `.firebaserc` and `infra/terraform/terraform.tfvars` (README → DEPLOY).
- **O3 — Prices and plan contents.** SOLO / GROWTH / SCALE prices and inclusions (`plans` in `lib/src/content.dart`).
- **O4 — Page copy.** Pricing intro, Contact intro, About and Solutions sections (all `TODO(operator)` in `content.dart`). Optionally a promised response time.
- **O5 — Dashboard video.** The video file or URL for the home dashboard panel (`SiteMedia.dashboardVideo`).
- **O6 — Domain.** Custom domain(s) for Hosting (`domains` in `terraform.tfvars`) and where its DNS lives.
