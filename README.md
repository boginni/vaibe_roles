# Flutter Jobs

A personal Flutter app that hunts for Flutter/Dart jobs **everywhere**, not just
where one board's recommendations point.

- **Jobs tab**: queries 11 sources in parallel, keeps Flutter/Dart jobs, ranks
  "keyword in the title" above "mentioned in the description", removes
  duplicates across sources and sorts newest first. Filters: text, keyword in
  title, remote only, per source. Tapping a job opens the original posting.
- **My jobs tab**: save jobs (bookmark) and mark them as applied (check mark);
  opening a job marks it as seen. Signed in, they sync across your devices
  (Firestore); signed out, they stay on the device. Saved and applied jobs stay
  listed even after the posting disappears from the sources.
  **Add job** logs applications found elsewhere (LinkedIn, Gupy, referrals…)
  with title, company, link and the date you applied.
- Company logos where the source provides them, otherwise the site's favicon.
- **Shared radar** (optional, Firebase): a collector in GitHub Actions checks
  every 12 hours plus once at a random time in between (never less than an
  hour apart) and publishes the findings to Firestore. Friends who sign in see
  the same findings and keep their own saved/applied lists. The owner can
  pause, resume or request a check from the Jobs tab. Without Firebase, the
  app searches directly as before. Setup: `server/README.md`.
- **Strategies tab**: one-tap searches on sites that have no public API
  (LinkedIn, Indeed, Glassdoor, Gupy, Programathor, Wellfound…), social
  "hiring" posts, and X-ray Google searches over company ATS pages
  (Greenhouse, Lever, Ashby, Workable, Gupy, InHire…).

## Sources read automatically

| Source | What | How |
|---|---|---|
| Remotive, Remote OK, Himalayas, Jobicy, Working Nomads | Remote jobs, worldwide | Public JSON APIs |
| We Work Remotely | Remote jobs | RSS |
| Remotar | Brazilian remote jobs | Public JSON API |
| Get on Board | LATAM tech jobs | Public JSON API |
| Hacker News | Latest "Ask HN: Who is hiring?" thread | Algolia API |
| GitHub vagas (BR) | Issues in `frontendbr/vagas`, `backend-br/vagas`, `androiddevbr/vagas`… | GitHub search API |
| Company career pages | Nubank, Inter, BTG, Stone, C6, QuintoAndar, VTEX, EBANX, FlutterFlow, Supabase… | Greenhouse / Lever / Ashby public board APIs |

Each source's terms ask for attribution: every job shows its source and opens
the source's own URL. The company list lives in
`packages/job_radar_core/lib/src/sources/default_company_boards.dart`.

## Project structure

```
lib/src/                    Flutter app: domain / external / ui (jobs feed, strategies)
packages/job_radar_core/    pure Dart: job sources, parsing, ranking
packages/job_radar_cloud/   Firestore + Firebase Auth over REST, shared with the collector
server/                     collector: scheduled search → Firestore (GitHub Actions)
firebase/                   Firestore security rules
packages/                   app_l10n, app_design_system, app_assets, custom_go_router, error_handler_with_result
```

Rules for contributors (human or AI) are in `CLAUDE.md`.

## Running

```bash
server/run.sh                               # optional: one collector tick from this terminal
flutter pub get
flutter run -d linux                        # Linux desktop
flutter run                                 # connected Android/iOS device or emulator
flutter build linux --release               # → build/linux/x64/release/bundle/flutter_jobs
```

Optional settings go in `.env` (copy `example.env`) and are passed with
`--dart-define-from-file=.env`; every key has a default. Set
`FIREBASE_PROJECT_ID` and `FIREBASE_API_KEY` to turn on sign-in and the shared
radar.

`GITHUB_TOKEN` is optional; without it the GitHub source uses the
unauthenticated rate limit (10 searches/minute), which is plenty for this app.

On web, sign in: the shared radar (Firestore) works in the browser, but
searching the job APIs directly doesn't (they don't send CORS headers).

The logo and every platform's app icons come from `tool/generate_icons.py`
(`python3 tool/generate_icons.py`, needs Pillow).

## Tests

```bash
flutter test                                          # app
(cd packages/job_radar_core && dart test)             # sources, parsing, ranking (offline)
(cd packages/job_radar_cloud && dart test)            # Firestore mapping, schedule rules
(cd server && dart test)                              # collector over a simulated day
# against the Firebase emulators (REST clients, security rules, collector writes):
firebase emulators:exec --project demo-job-radar "cd packages/job_radar_cloud && dart test --run-skipped -t emulator"
firebase emulators:exec --only firestore --project demo-job-radar "cd server && dart test --run-skipped -t emulator"
(cd packages/job_radar_core && dart test --run-skipped -t live)   # real APIs, prints every job
```

When a source changes its payload, refresh its fixture in
`packages/job_radar_core/test/fixtures/job_sources/` and fix its model.

## Localization

Edit `packages/app_l10n/lib/src/l10n/intl_en.arb` and `intl_pt.arb`, then:

```bash
cd packages/app_l10n && flutter gen-l10n
```

## Roadmap

- Notes per application, sync between devices
- Editable keywords and company list in the app
- More company boards (Workable, Recruitee, SmartRecruiters APIs)
