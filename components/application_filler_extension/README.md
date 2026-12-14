# Application filler extension

Browser extension (Chrome and Firefox, desktop) that fills job application
forms with the **application profile** saved in Flutter Jobs (Settings →
Application profile). It fills empty fields when you click **Fill this page**,
outlines what it filled, lists what it left for you, and never submits.

## Install

Needs `FIREBASE_PROJECT_ID` and `FIREBASE_API_KEY` in the repository's `.env`,
the same two the app uses.

```bash
python3 components/application_filler_extension/build.py
```

- **Chrome**: `chrome://extensions` → Developer mode → Load unpacked →
  `build/application_filler_extension/chrome`.
- **Firefox**: `about:debugging#/runtime/this-firefox` → Load Temporary Add-on →
  `build/application_filler_extension/firefox/manifest.json`. Firefox forgets it
  when it closes; keeping it needs a package signed by Mozilla.

Then open the Flutter Jobs website and sign in: the extension takes the sign-in
from there, and signs out when you sign out there. Choose the résumé (a PDF) in
the extension's options; it stays in that browser.

After pulling changes, run the build again and reload the extension.

## How it works

| File | What |
|---|---|
| `src/session_sync.js` | Runs only on the Flutter Jobs website; passes its `feature_auth_session` to the extension |
| `src/account.js` | Stores and refreshes the session, reads `users/{uid}/profile/main` over REST |
| `src/background.js` | Puts the filler into the open tab when asked |
| `src/filler/field_text.js` | Finds the question a field asks |
| `src/filler/field_matcher.js` | Question → profile field or saved answer |
| `src/filler/field_value.js` | Profile value → what the field accepts (dates, currency, country names…) |
| `src/filler/form_filler.js` | Fills the page and reports |

The profile's shape is `CandidateProfile` in `packages/job_radar_cloud`; change
both together.

## Rules

- **Never submits, never ticks checkboxes** (consent, privacy policies).
- **Never answers** gender, race, sexuality, disability or similar questions, nor
  passwords, even if a saved answer matches.
- Fills only empty, visible fields: a page can't collect data through hidden ones.
- Reads a page only after the click (`activeTab`). Forms embedded from another
  address ask for that address's permission first.
- Pay asked per hour, per year or in another currency is left alone, unless a
  saved answer matches the question.
- Custom dropdowns are left for the person: they ignore typed text.

## Test

```bash
firebase emulators:exec --only auth,firestore --project demo-job-radar "python3 components/application_filler_extension/test/e2e_test.py"
```

Loads the built extension in a headless Chrome and fills `test/forms`, which
copy the structure of real InHire, Ashby, Workable, Lever and Recruitee forms.
`build.py --dev` also accepts the sign-in from `http://localhost` and uses the
emulators set in `.env`.
