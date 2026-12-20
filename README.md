# Flutter Jobs

A personal Flutter app that hunts for Flutter/Dart jobs **everywhere**, not just
where one board's recommendations point.

- **Jobs tab**: what the radar found in 12 sources: Flutter/Dart jobs, ranked
  "keyword in the title" above "mentioned in the description", without
  duplicates across sources, newest first. Filters: text, keyword in
  title, remote only, per source. Tapping a job opens the original posting.
- **My jobs tab**: save jobs (bookmark) and mark them as applied (check mark);
  opening a job marks it as seen. They sync across your devices (Firestore).
  Saved and applied jobs stay listed even after the posting disappears from the sources.
  **Add job** logs applications found elsewhere (LinkedIn, Gupy, referrals…)
  with title, company, link and the date you applied.
- Company logos where the source provides them, otherwise the site's favicon.
- **Shared radar** (Firebase, required): a collector on the owner's computer
  (tray icon; `components/job_collector_service/desktop/install.sh`) checks
  every 12 hours plus once at a random time in between (never less than an
  hour apart) and publishes the findings to Firestore. Friends who sign in see
  the same findings and keep their own saved/applied lists. "Continue without an
  account" signs in as a guest; a guest can later create an account and keep
  everything. The owner can
  pause, resume or request a check from the Jobs tab. Setup: `components/job_collector_service/README.md`.
- **Account tab** (also behind the account icon on the Jobs tab): account, theme and language. **Application profile** holds the data
  application forms ask for (contacts, CPF, address, links, salary, saved answers),
  in your own account (`users/{uid}/profile/main`, readable only by you).
- **Browser extension** (`components/application_filler_extension/`): fills
  application forms on InHire, Lever, Ashby, Workable and others with that
  profile. You review and submit.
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
| jobdata API | Company job boards worldwide; its newest Flutter jobs and its newest in Brazil | Public JSON API (free use: first page only) |
| Company career pages | Nubank, Inter, BTG, Stone, C6, QuintoAndar, VTEX, EBANX, FlutterFlow, Supabase, Canonical, XP, CI&T, Wellhub… | Greenhouse / Lever / Ashby / Recruitee public board APIs |

Each source's terms ask for attribution: every job shows its source and opens
the source's own URL. The company list lives in
`packages/job_radar_core/lib/src/sources/default_company_boards.dart`.

## Project structure

```
lib/src/                    Flutter app: domain / external / ui (jobs feed, strategies)
packages/job_radar_core/    pure Dart: job sources, parsing, ranking
packages/job_radar_cloud/   Firestore over REST and document shapes, shared with the collector
components/job_collector_service/   collector: scheduled search → Firestore
components/application_filler_extension/   browser extension that fills application forms
firebase/                   Firestore security rules
packages/                   app_l10n, app_design_system, app_assets, custom_go_router
../feature_lib/             sign-in (feature_auth, feature_auth_firebase) and settings (feature_settings*)
../feature_support_lib/     error_handler_with_result
```

`feature_lib` and `feature_support_lib` are separate repositories: clone them next
to this one, or `flutter pub get` fails.

Rules for contributors (human or AI) are in `CLAUDE.md`.

## Running

```bash
components/job_collector_service/run.sh                               # optional: one collector tick from this terminal
flutter pub get
flutter run -d linux                        # Linux desktop
flutter run                                 # connected Android/iOS device or emulator
flutter build linux --release               # → build/linux/x64/release/bundle/flutter_jobs
```

Settings go in `.env` (copy `example.env`) and are passed with
`--dart-define-from-file=.env` (already set in the *main.dart* run
configuration). `FIREBASE_PROJECT_ID` and `FIREBASE_API_KEY` (the web app's key)
are required: the app only shows the radar's findings and needs a signed-in
user (an account or a guest).

### Your own Firebase project

`firebase.json` is git-ignored so each clone can point at its own project:
copy `firebase.example.json` to `firebase.json` (rules, emulators, Hosting),
then `flutterfire configure` adds your app IDs to it. Settings go in `.env`
and `secrects/collector.env` (see their examples).

### Web

```bash
flutter run -d chrome --dart-define-from-file=.env
flutter build web --release --dart-define-from-file=.env   # → build/web
firebase deploy --only hosting --project flutter-jobs-5a624  # publishes build/web (Firebase Hosting)
```

URLs use the hash strategy (`/#/shell`), so any static host works without
rewrite rules.

The logo and every platform's app icons come from `tool/generate_icons.py`
(`python3 tool/generate_icons.py`, needs Pillow).

## Tests

```bash
flutter test                                          # app
(cd packages/job_radar_core && dart test)             # sources, parsing, ranking (offline)
(cd packages/job_radar_cloud && dart test)            # Firestore mapping, schedule rules
(cd components/job_collector_service && dart test)                              # collector over a simulated day
# against the Firebase emulators (REST clients, security rules, collector writes):
firebase emulators:exec --project demo-job-radar "cd packages/job_radar_cloud && dart test --run-skipped -t emulator"
firebase emulators:exec --only firestore --project demo-job-radar "cd components/job_collector_service && dart test --run-skipped -t emulator"
firebase emulators:exec --only auth,firestore --project demo-job-radar "python3 components/application_filler_extension/test/e2e_test.py"   # needs Chrome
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
- More company boards (Workable, SmartRecruiters APIs)
