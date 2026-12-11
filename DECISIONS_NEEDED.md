# Decisions needed

**This file holds open questions only.** The moment one is answered, its text
moves to `DECISIONS.md` — question and answer together — and leaves here.

## Open questions

- **O3 — Prices and plan contents.** SOLO / GROWTH / SCALE prices and inclusions (`plans` in `lib/src/content.dart`).
- **O4 — Page copy.** Pricing intro, Contact intro, About and Solutions sections (all `TODO(operator)` in `content.dart`). Optionally a promised response time.
- **O5 — Dashboard video.** The video file or URL for the home dashboard panel (`SiteMedia.dashboardVideo`).
- **O6 — Domain.** Custom domain(s) for Hosting (`domains` in `terraform.tfvars`) and where its DNS lives.
- **O7 — Rate-limiter bypass on the direct Cloud Run URL.** Through Hosting the limiter keys on the real client IP (a spoofed `X-Forwarded-For` is ignored — verified). But `https://enquiries-z4hmolcioq-uc.a.run.app` is public (Hosting needs it so), and there the service takes the left-most, client-supplied `X-Forwarded-For` entry, so a script can rotate that header and post without limit (bounded only by max 2 instances). Options: (a) Firebase App Check token on the forms, verified by the service; (b) a shared secret header added by… — not possible, Hosting can't add request headers; (c) put a Load Balancer + Cloud Armor rate rule in front and set ingress to internal-and-LB (adds ~USD 18/month); (d) accept it for now (spam lands in Firestore, costs pennies). Recommended: (a) when spam appears, (d) until then.
