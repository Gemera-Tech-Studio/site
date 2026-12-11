# GTS site Project Context

> **Gemera Tech Studio (GTS)** is the operator's small-ticket freelance software
> studio (formerly Workhorse Studio, WHS). It builds on Citadel and is a sibling of
> Hessian Cybernetics. This repo is GTS's website. GTS is a domain folder
> (`Repositories/GTS/`); each GTS project is its own repo beside this one, under the
> GitHub org Gemera-Tech-Studio. Legacy WHS projects (Oneboard, existing clients) stay in
> `Repositories/WHS/` and the Workhorse-Studio org.

# Background Information
## Brief

_TODO (operator): what the GTS site is, who it is for, and what it must do. No spec yet; do not invent one._

## Client and scope

_TODO (operator): client, deliverables, budget/ticket size, deadline (deadlines live in TUCSON's plan)._

## Stack and infrastructure

_TODO: decided per DECISIONS.md once the spec exists (GTS builds on Citadel by default)._

- GitHub: `Workhorse-Studio/the GTS site` (private)
- Devstation: `whs` (workspace `/home/va/workspace`, mirroring the Mac folders `Repositories/GTS/` and, for legacy, `Repositories/WHS/`); director: `director-gts`
- GCP project: `gemera-core` (live: https://gemera-core.web.app)

## Workflows and Memory

The project is set up with a few Markdown files for long-horizon planning, situation tracking, efficient context management and surgical-precision code changes. Adhere to the following workflows, conventions, and routines.


### Workflow Each Turn

1. Read CURRENT_TASK.md first. This tells you exactly what to do.
2. Read DECISIONS.md if you hit an architecture question — it may already be answered. Likewise, if a decision has been answered by the user, document it properly in DECISIONS.md for future refrence.
3. Work through the task. When done:
- Verify every checkbox in the 'Definition of done' section of CURRENT_TASK.md
- Update CURRENT_TASK.md: mark done items, write what you did, set next task
- Append a one-paragraph summary to `_dev/session_log.md` with timestamp in the format:
```
DD/MM/YY HH:mm [FEAT/FIX] (<short commit hash if any commits made>) `<agent name or "dev-pro-large" if own self>` Concise but all-encompassing description/summary
... a list of core file changes (not tests or other minor stuff) in the form:
- <"A"/"M"/"D"> <filepath>
where "A" is for addition, "M" is for modification and "D" is for deletion
```
- Update _dev/test_status.md if any test status changed
- Commit working code only. Do not commit if build or tests fail.
- `GTS/` itself is not a git repo. Each GTS project (e.g. `site`) is its own repo; commit there.
4. If you need more context, refer to the `docs` folder for the technical blueprint of the system. Or search for documentation online. Never use third-party APIs in the codebase without grounding evidence of its actual existence. Prompt the user for guidance when not confident. Provide enough context in the prompt to the user so the user does not have to search through the logs, feature file, diffs, etc to answer.
5. If you cannot complete the task despite user prompts for guidance, write why in CURRENT_TASK.md and stop cleanly, with enough context to pick up later on without having to re-analyse for context gathering later.

Do not invent architecture. If you hit a decision the spec doesn't cover, write it to DECISIONS_NEEDED.md and continue with unblocked work.


# Development/Technical Guidelines

## For Any Sizeable Fix/Feature Implementation

Do the following cycle:
1. carefully plan and execute the implementation, considering possible side effects
2. run all tests and write new integrated/functional tests as well
3. update state/context files with latest situation
4. Build and deploy to prod
5. Use the browser to run E2E testing of all affected and transitively affected features
6. If ok so far, update documentation, state/context files, and push out a new release. Otherwise go back to step 1. 

## Hard rules — always follow these
1. NEVER hardcode or hardwire mock data into prod. Any element that outputs or displays live data must be wired to show live data from an actual source, or a "no db configured", "no connection", or "no data" message. Mock data and emulators are fine in test/dev mode, but must never carry over into a prod build or prod data.
3. `flutter analyze` must return zero warnings before committing Dart code.
4. `terraform validate` must pass before committing any .tf file.
5. Never use `gcloud ... create` or `gcloud ... delete` for GCP resources — use Terraform. Only if not possible, only then create a shell script for those commands, never inline them.
6. Never add API keys or secrets to any file. They live in the `.env` and GCP Secret Manager (in prod).
7. Generated files (gen/, lib/src/gen/) and build files are in .gitignore — never commit them.
   Do NOT add real auth early on. Build out all the features, test them in the test and prod environments, and only then add the auth layer.
10. All Terraform resources must have tags
11. Do NOT parallel-run or dual-run old and new implementations of a feature.
    Backward compatibility is for cases where there is genuinely no way around
    it, not a default migration strategy. When a change would otherwise need a
    compatibility period because several surfaces consume the old shape, build
    the **common mechanism those surfaces share** and move them all onto it,
    rather than emitting both shapes and migrating piecemeal.
12. Core and security-critical features require proportionate functional,
    integration, end-to-end and browser tests where those layers exist. Unit
    tests alone are not an acceptance gate for cross-system behaviour.

## Language notes
- Dart: use freezed for all data classes, Riverpod for state management. Use MCP for static analysis

GCP project ID: `gemera-core` (number 902118996625; region us-central1)
- Default zone: us-central1-a
- Default region: us-central1

## Before finishing any task
1. Run the relevant build/lint check (see rule #1–4 above)
2. Write or update the test for the code you changed
3. `git add -p` to review your own diff before committing
4. Commit with message format: `feat(component): description` or `fix(component): description`
5. Update CURRENT_RELEASE.md with the next task to work on
6. Log into `_dev/session_log.md`

## If you hit an architecture decision the task spec doesn't cover
Stop, write the question to DECISIONS_NEEDED.md, and continue with
the next unblocked task. Do not invent architecture — flag it. At the end, prompt the user with the particular decisions needed.
