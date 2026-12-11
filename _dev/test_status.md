# Test status

Updated 11/12/26.

| Suite | Command | Result |
|---|---|---|
| Flutter widget tests (home, routes, email capture, contact form, RichCopy) | `flutter test` | 29 passed |
| Static analysis | `flutter analyze` | clean |
| Web build | `flutter build web --release` | ok |
| Backend unit (validation, handler, rate limit) | `cd backend/enquiries && dart test` | 14 passed, 2 skipped (emulator) |
| Backend Firestore store | `firebase emulators:exec --only firestore --project demo-enquiries 'dart test --tags emulator'` | not run (needs emulator) |
| Terraform | `terraform validate` | valid |
| Browser E2E (local, stub API) | Playwright | email capture posts `{email, source: gts-home}` and shows success |
| Prod E2E (11/12/26) | curl + Playwright on gemera-core.web.app | email + contact via /api/enquiries → 201, in Firestore; UI email capture → success; invalid → 400; limit → 429 |
