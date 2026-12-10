# enquiries

Dart (shelf) service behind `POST /api/enquiries` on the GTS site, run on
Cloud Run and reached through Firebase Hosting's `/api/**` rewrite. It stores
each enquiry in Firestore (`enquiries` collection); nothing is emailed.
Adapted from OBSIVISION's `backend_services/enquiries`.

Every body carries `source` (a slug in `ALLOWED_SOURCES`) and may carry
`website`, a honeypot: filled in, the request is answered 201 and dropped.

| `kind` | Fields | Sent by | Stored as |
|---|---|---|---|
| `email` (or absent) | `email`; `source: "gts-home"` | home page "Get started" | one record per address per source; repeats bump `submissions` |
| `contact` | `name`, `contact` (email or phone), `message`; optional `company`, `plan` (`solo`/`growth`/`scale`/`unsure`); `source: "gts-contact"` | /contact form | one record per distinct submission |

A refused body answers 400 with `{error}`, a sentence fit to show; bursts
over 5 per 10 minutes per client address answer 429.

Environment: `PORT` (Cloud Run), `GOOGLE_CLOUD_PROJECT`, `ALLOWED_SOURCES`
(default `gts-home,gts-contact`), `FIRESTORE_EMULATOR_HOST` (local only).

```sh
dart pub get && dart analyze && dart test
# Store tests against the emulator:
firebase emulators:start --only firestore &   # from the repo root
FIRESTORE_EMULATOR_HOST=localhost:8180 dart test
```
