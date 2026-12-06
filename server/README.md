# job_radar_server: the collector

One run = one "tick": read `radar/state` from Firestore, decide whether a
check is due, and if so search every source (`job_radar_core`) and publish the
results to the `jobs` collection. GitHub Actions runs a tick every hour
(`.github/workflows/job-radar.yml`); most ticks read one document and exit.

## Schedule (`RunSchedule` in `packages/job_radar_cloud`)

- A **regular check every 12 hours** (the first one on the first tick).
- **One extra check at a random time** in each 12-hour window, at least an
  hour away from the regular checks on both sides.
- **Check now** (owner only, from the app or `run.sh --now`): runs on the next
  tick that is at least an hour after the last check.
- **Never two checks less than one hour apart**, whatever started them.
- **Pause / resume** (owner only, from the app): stops the automatic checks.

## Firestore layout

| Path | Who writes | Who reads |
|---|---|---|
| `jobs/{id}` | collector | anyone signed in |
| `radar/state` | collector; owners only `isPaused` and `runRequestedAt` | anyone signed in |
| `owners/{uid}` | you, in the Firebase console | that user |
| `users/{uid}/tracked/{id}` | that user | that user |

Rules: `firebase/firestore.rules` (tested against the emulator).

## Setup (once)

1. **Create the project**: <https://console.firebase.google.com> → Add
   project. The free Spark plan is enough.
2. **Sign-in**: Build → Authentication → Get started → Sign-in method →
   Email/Password → Enable.
3. **Database**: Build → Firestore Database → Create database → production
   mode → a location near you (e.g. `southamerica-east1`).
4. **Rules**: from the repo root, `firebase login`, then
   `firebase deploy --only firestore:rules --project <project-id>`
   (or paste `firebase/firestore.rules` into the console's Rules tab).
5. **App settings**: Project settings → General → copy the *Project ID* and
   *Web API key* into your `.env`:
   ```
   FIREBASE_PROJECT_ID=...
   FIREBASE_API_KEY=...
   ```
   The API key only identifies the project; the rules protect the data.
6. **Collector key**: Project settings → Service accounts → Generate new
   private key (a JSON file). **Never commit it.**
7. **GitHub**: push the repo, then Settings → Secrets and variables → Actions:
   - secret `FIREBASE_PROJECT_ID`
   - secret `FIREBASE_SERVICE_ACCOUNT`: the whole JSON file's content
   - optional variable `JOB_RADAR_KEYWORDS` (default `flutter,dart`)

   Then Actions → Job radar → Run workflow, to do the first check now.
8. **Become the owner**: sign up in the app, copy your UID from
   Authentication → Users, then in Firestore create collection `owners` with a
   document whose ID is that UID (any field, e.g. `note: "me"`). Restart the
   app: the Jobs tab now shows Pause / Resume / Check now.
9. **Friends**: give them the app (built with the same `.env`); they create an
   account and see the same findings, with their own saved/applied lists.

Limits worth knowing: on a **private** repo each tick uses ~1–2 of the 2,000
free Actions minutes a month (a public repo has no limit); GitHub may delay
scheduled runs at busy times, and disables schedules on public repos after 60
days without commits. Firestore's free tier (50k reads, 20k writes a day) is far
above what this uses.

## Run a tick locally

Settings live in `secrects/collector.env` (git-ignored, next to the key;
template: `server/collector.example.env`):

```
FIREBASE_PROJECT_ID=flutter-jobs-5a624
GOOGLE_APPLICATION_CREDENTIALS=service-account.json   # relative to secrects/
```

Then, from a terminal or the Android Studio run configuration *collect.dart*:

```bash
server/run.sh          # a tick: searches only if a check is due
server/run.sh --now    # request a check, then tick
```

Real environment variables override the file (that's how GitHub Actions
passes its secrets).

Against the local emulator instead (no key needed):

```bash
firebase emulators:start --only firestore,auth --project demo-job-radar
FIREBASE_PROJECT_ID=demo-job-radar FIRESTORE_EMULATOR_HOST=localhost:8080 dart run server/bin/collect.dart
# and the app: FIREBASE_PROJECT_ID=demo-job-radar, FIREBASE_API_KEY=any,
# FIRESTORE_EMULATOR_HOST=localhost:8080, AUTH_EMULATOR_HOST=localhost:9099 in .env
```
