# Decisions

Answered questions, recorded with their answers for future reference.

## 09/12/26 — Layout

- `Repositories/GTS/` is the Gemera Tech Studio domain folder, not a repo. Each
  GTS project is its own repo beside the others (`GTS/site/` is
  `Gemera-Tech-Studio/site`). New clients, tools and repos go under the
  Gemera-Tech-Studio GitHub org.
- Legacy WHS (the Workhorse-Studio org, Oneboard, existing clients,
  `Repositories/WHS/`) stays as is, under GTS.
- GTS has one Vral Altos Devstation (`whs`, id unchanged) and one project director
  (`director-gts`) for all its projects.

## 11/12/26 — Site v1 (brief from director-gts)

- **Stack:** standalone Flutter web app (go_router, Riverpod) modelled on the
  Citadel site; Firebase Hosting with `/api/enquiries` rewritten to a Dart
  shelf Cloud Run service (`backend/enquiries`, copied from OBSIVISION's)
  writing Firestore. Nothing is emailed. Infra in `infra/terraform`, project id
  a variable (no `gcloud create`; state bucket by `bootstrap_state.sh`).
- **Design:** `_dev/reference/GTS v1 home.pdf` (gitignored). Font Titillium Web
  (OFL, bundled). Colours exactly the brief's tokens; body copy measured from
  the reference as 6C757D, nav labels 969696.
- **Wordmark:** "TECH STUDIO" is grey (6C757D), as in the reference PDF, not
  red as the brief's text said.
- **Enquiry sources:** `gts-home` (`{email, source}`) and `gts-contact`
  (`kind: contact`, fields name, contact (email or phone), company?, plan?
  ∈ solo/growth/scale/unsure, message).
- **Buttons:** hero "See plans" scrolls to the home plans section; "See
  pricing" and the nav go to `/pricing`; "Get in touch" goes to `/contact`.
- **Dashboard video:** `SiteMedia.dashboardVideo` (URL or asset), muted loop;
  until set, the panel shows a play icon + "VIDEO".
- **Data classes:** the copy types (`Pillar`, `Plan`) are plain `const`
  classes, not freezed: they are compile-time constants with no copy/JSON need.
- **Copy:** no response-time promise and no prices were invented; both are
  `TODO(operator)`.
