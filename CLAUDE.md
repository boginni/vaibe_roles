# CLAUDE.md

Rules for changing code in this repository. Architecture overview and setup: `README.md`.

## Project

**vaibe_roles** is a personal Flutter **job radar**: it helps its owner (a Flutter developer) find Flutter/Dart openings everywhere, not only where a single board's recommendations point. It ships on Android, iOS, Linux desktop and web as **Flutter Jobs** (`dev.bfranca.flutter-jobs`; Android `dev.bfranca.flutter_jobs`, since Android IDs can't contain hyphens). The app requires Firebase and a signed-in user (email/password or guest): it only reads the collector's findings and never queries job sources itself; a router redirect sends signed-out users to `/sign-in`. Sign-in and settings come from the sibling repository `feature_lib`.

Built from the in-house app template: layered architecture (`domain` / `external` / `ui`) plus a Dart pub workspace in `packages/`. Code and domain vocabulary are **English** (`job`, `source`, `strategy`, `relevance`, `company board`); UI text is English and Portuguese.

### What the app does

1. **Jobs feed**: shows the shared radar's findings (the collector queries every job source in parallel and keeps only Flutter/Dart jobs), ranked (keyword in the title beats a mention in the description), without duplicates across sources, newest first, with filters.
2. **Strategies**: ready-made searches for places with no usable API (LinkedIn, Indeed, Gupy, Glassdoor, Wellfound, Google…) and hunting tactics (company career pages, communities, HN threads). Each opens the site's own search for the current keywords.
3. **My jobs**: the user marks jobs as saved or applied (opening one marks it seen). Stored in the user's own Firestore collection (`users/{uid}/tracked`), synced across devices. Each record keeps a snapshot of the job, so it stays listed after the posting leaves the feed. Jobs found elsewhere (LinkedIn…) are added by hand with `JobSourceEnum.manual`; manual jobs never appear in the feed or in source filters (`isSearchable`).
4. **Shared radar** (`components/job_collector_service/` + Firebase): a collector on the owner's computer (a tray app, `desktop/install.sh`; the GitHub Actions workflow is kept for later, not set up) does the search when a check is due and publishes findings to Firestore (`jobs`, `radar/state`). Anyone signed in (email/password, or as a guest: Firebase anonymous auth, upgradable to email/password with the same uid) reads them; only owners (`owners/{uid}`, created by hand in the console) can pause, resume or request a check.
5. **Settings and application profile**: theme, language, account, and the data application forms ask for (`CandidateProfile`, in `users/{uid}/profile/main`, readable only by that user, not even by owners).
6. **Application filler** (`components/application_filler_extension/`): a browser extension that fills application forms with that profile, signed in through the website's session. It fills and reports; the user submits. Web only for now: the desktop app has no way to hand it a session yet.
7. Planned (not built yet): user-editable company list and keywords, notes per application.

### Repository layout

```
lib/                       Flutter app (domain / external / ui)
packages/job_radar_core/   pure Dart: job sources, models, parsing, ranking (JobSearchService)
packages/job_radar_cloud/  Firestore over REST, document mappings, RunSchedule (shared by app and collector)
packages/*                 other template packages (l10n, router, Result, design system, assets)
components/job_collector_service/   collector (dart:io): one scheduled search per run, writes to Firestore; tests in its test/
components/application_filler_extension/   browser extension (plain JS, no build tools but build.py); rules in its README
firebase/                  Firestore security rules (source of truth; deploy with the Firebase CLI)
.github/workflows/         job-radar.yml: hourly collector tick (not set up yet)
```
- Job search logic has **one home**: `job_radar_core`. The app only composes it (`createDefaultJobSources`, `JobSearchService`); never copy source code into the app.
- `job_radar_core` must stay pure Dart: no Flutter, no `dart:io` (it runs in the app on every platform and in the service).
- Firebase is reached only through `job_radar_cloud` (REST: FlutterFire has no Linux support and Dart has no Admin SDK). Don't add FlutterFire plugins. Sign-in is `feature_auth_firebase` (also REST). Document shapes live there (`RadarJob`, `TrackedJobRecord`, `CandidateProfile`, `RadarState`, `CloudPaths`); app and collector never write Firestore fields by hand.
- Any change to what clients may read or write goes in `firebase/firestore.rules` **and** its emulator test (`packages/job_radar_cloud/test/emulator_test.dart`). The collector's service-account key and the owner's identity never go into the repo: secrets live in GitHub Actions secrets and the local `.env`.

### Job sources: rules

- **One source = one datasource** in `packages/job_radar_core/lib/src/sources/`, implementing `JobSourceDatasource`. It does all I/O and parsing for that source and nothing else. Adding a source is: model in `lib/src/dto/models/` (the folder `avoid_constructor_logic` lets parse in a factory), datasource, enum value in `JobSourceEnum`, an entry in `createDefaultJobSources` (the app picks it up), a test with a trimmed real payload in `test/fixtures/job_sources/`.
- **Only public APIs and feeds** (JSON APIs, RSS, public ATS boards such as Greenhouse/Lever/Ashby/Recruitee, HN Algolia, GitHub search). Never scrape HTML or log into sites whose terms forbid automated access (LinkedIn, Indeed, Glassdoor, Gupy…); those go in Strategies as search links.
- **Attribution is mandatory** (Remotive, Remote OK, Jobicy and others make it a condition of API access): every job shows its source's name and opens the original job URL the source returned. Never rewrite or strip those URLs.
- **One source failing never breaks the feed.** The repository collects successes and per-source failures; the UI shows which sources failed.
- **Be polite:** no retries in tight loops. The app fetches on open and on pull-to-refresh. The collector ticks when the next check is due and at least hourly, but searches only every 12 h plus one random check per window, and **never starts two checks less than one hour apart** (regular, random or requested; `RunSchedule` enforces it): don't shorten these. Send a generic `User-Agent`, never the user's personal data.
- **Filtering, ranking and de-duplication are business logic** and live in `JobSearchService` (core), never in datasources or widgets. The app's `JobsRepositoryImpl` only wraps it in `Result`. Datasources may pass the keyword to the source's own search, but return what the source gave them.
- A source that returns only its newest jobs overrides `listsOnlyNewest`: its jobs then close by age (`CloudJobDatasource.newestOnlyLifetime`), not for falling off the list.
- Endpoints change without notice. When a source breaks, fix its model/datasource with a fresh payload and update its test fixture; don't add fallbacks in other layers.

## Existing code is the standard, read with context

Follow the existing code by default, but remember the template parts were written before this project existed.
- When a pattern conflicts with these rules or doesn't fit the need, point it out instead of quietly repeating or diverging from it.
- **Making later refactoring easy is the goal.** When it's unclear how something will scale, build it to come apart easily: small pieces, constructor-injected dependencies, nothing tangled with other features.
- Don't start unrequested refactors. Suggest them and let the user decide.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter test --update-goldens
cd packages/job_radar_core && dart test
cd packages/job_radar_core && dart test --run-skipped -t live
cd components/job_collector_service && dart test
components/job_collector_service/run.sh [--now|--pause|--resume]   # one collector tick (settings: secrects/collector.env, git-ignored)
components/job_collector_service/desktop/install.sh   # collector as a tray app, started at login (rerun after collector changes)
firebase emulators:exec --project demo-job-radar "cd packages/job_radar_cloud && dart test --run-skipped -t emulator"
firebase emulators:exec --only firestore --project demo-job-radar "cd components/job_collector_service && dart test --run-skipped -t emulator"
python3 components/application_filler_extension/build.py   # the extension, into build/application_filler_extension/{chrome,firefox}
firebase emulators:exec --only auth,firestore --project demo-job-radar "python3 components/application_filler_extension/test/e2e_test.py"
flutter run --dart-define-from-file=.env
cd packages/app_l10n && flutter gen-l10n
cd packages/app_assets && dart run scripts/generate_sources.dart
python3 tool/generate_icons.py   # redraw the logo and every platform's app icons (Pillow)
```

Verify every change with `flutter analyze` (covers the whole workspace) and the tests of every package touched, and say when a change isn't exercised by tests. The workspace includes the Flutter app, so `pub get` anywhere needs the Flutter SDK.

## Layer rules (non-negotiable)

```
lib/src/domain/     entities, params, enums, repository contracts, EnvironmentSettings
lib/src/external/   datasources, models (JSON/XML parsing), repository implementations, interceptors, SDK wrappers
lib/src/ui/         app shell, routes, pages, controllers, stores, components
```
- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception: `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/` or `ui/`, and never Flutter UI or SDK packages.
- `external` implements domain contracts and is the only layer touching SDKs and I/O (Dio, `xml`, `url_launcher`, clipboard, storage…).
- Repository constructor parameters are interface/abstract types where one exists, never `*Impl`.

## Platform independence

- Don't import `dart:io` or write platform-specific code. Parse dates, HTML entities and the like in Dart (see `external/utils/`), not with `dart:io` helpers such as `HttpDate`.
- An unsupported plugin gets a fallback inside its datasource; platform checks never leak upward.

## Workspace packages (`packages/`)

Each package is built to be **exported to another project as is**.

| Package | Holds | Depends on |
| --- | --- | --- |
| `custom_go_router` | Typed routes over `go_router` | — |
| `app_l10n` | Strings (`.arb`) and `context.l10n` | — |
| `app_assets` | Images and other assets + generated accessors | — |
| `app_design_system` | Generic design-system widgets (atoms) | `app_assets` |
| `job_radar_core` | Job sources, models, HTML/date utils, Dio setup, `JobSearchService` | `error_handler_with_result` |
| `job_radar_cloud` | Firestore REST client, `CloudPaths`, `RadarJob`, `TrackedJobRecord`, `CandidateProfile`, `RadarState`, `RunSchedule`, cloud failures | `job_radar_core`, `error_handler_with_result` |

- Shared with other projects, by path from sibling repositories: `../feature_support_lib` (`error_handler_with_result`: `Result<T>`, `Failure`) and `../feature_lib` (`feature_auth`, `feature_auth_firebase`, `feature_settings`, `feature_settings_components`). Don't copy them here or change them from this repository; this app only wires them (`ui/auth/`, `ui/settings/`, `AppDependencies`).
- A package never imports the app (`package:app_template/...`) or another package's `lib/src`. Keep the graph shallow and acyclic and justify new edges.
- Each package is complete: own `pubspec.yaml`, `README.md`, barrel file `lib/<package>.dart`, and code generation run from inside it.
- Job search logic lives in `job_radar_core`; app-only logic (strategies, UI filters) stays in `lib/`.
- **Strings (l10n):** UI text goes in **both** `packages/app_l10n/lib/src/l10n/intl_en.arb` and `intl_pt.arb` via `context.l10n.<key>`, then `flutter gen-l10n`. No hard-coded UI strings. Proper nouns that are data (source names, site names, company names) are not UI text.
  - Name each key after its English text in snake_case (`no_jobs_match_your_filters`). Long texts keep the identifying words (`open_jobs_on_x_board_search`).
  - Placeholders: `x`, `y`, `z`, `w` in that order, in the key and in the ARB placeholder: "{x} jobs" → `x_jobs`. (Old template keys such as `showing_x_history` use `count`; don't copy that.)
  - The agent may move hard-coded strings in its own diff to both `.arb` files and run `flutter gen-l10n` without asking.
- Don't extract new packages unasked. Suggest it when it clearly fits.

## Required patterns

### Repository chain
```
domain/repositories/x_repository.dart          abstract interface class XRepository { Future<Result<T>> ... }
external/datasources/x_datasource.dart         class XDatasource { Future<T> ... }   // throws
external/repositories/x_repository_impl.dart   try { return Result.success(await ds.m()); } catch (e, s) { return Result.failureFromCatch(e, s); }
```
- **Datasources are the backend:** all I/O happens there and nowhere else. They throw; they never return `Result`.
- **Repositories own business logic and composition** and may combine many datasources into one object (`JobsRepositoryImpl` fans out to every `JobSourceDatasource`).
- Models in `external/dto/models/` extend or build the domain entity (`XModel.fromJson(...)`); entities never know about JSON.
- New failures extend/implement `Failure` and set `isFatal`: domain ones in `domain/errors/`, HTTP/parsing ones in `external/architecture/`.

### UI feature
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`StrategiesStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, with its own component: `initial`, `loading`, `empty`, `success`, `failure`, plus a domain state only when the page truly looks different. Data lives only in the state where it exists (`success(List<SearchStrategyEntity> strategies)`), so nothing is `late` or nullable waiting for a load. Never split one screen into states that build the same component with small changes (`saving`, `submitting`, `editing`, `refreshing`): that difference is data (`isSaving`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`): the page before the controller has acted, a blank frame on a page that loads on open. Only the controller moves it on (`load()` → `loading` → `success` / `empty` / `failure`); a refresh may keep `success` while it reloads.
- **Plain fields sit next to the states** (MobX-style fields whose setters call `notifyListeners`, without the package) for what exists whatever the state is: the selected tab (`TrackedJobsStore.tab`), filters (`JobsStore.filters`), form controllers. A value that only exists once loaded goes in its state. A page with a single screen has fields only, no sealed state (`AddJobStore`, `SettingsStore`, `ShellStore`): don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears. A fields-only store `implements ValueListenable<XStore>` with `value => this` (`AddJobStore`); a page with nothing to hold has no store (`SplashPage`).
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, clients, widgets, collector): they only assign fields, take defaults (`clock ?? DateTime.now`), and create the objects the class owns in field initializers (a store's `TextEditingController`). No loading, I/O, subscriptions, listeners, `load()` calls, computation or branching; derive values in getters (`FirestoreClient._root`) and start work in an explicit method (`controller.load()` after the first frame, a widget's `initState`).
- **The store holds all state** that affects what the user sees or submits: data, form values, form errors, filters, tabs, toggles, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`…) needed to restore the widget as the user left it. Judge by effect, not by type. The store creates those controllers and disposes them in its `dispose()`; the page that owns the store disposes it. Pages and components keep no variables of their own (no form keys, no controllers, no flags): `AddJobStore` holds the form's text controllers and missing fields, `ProfileFormStore` the profile's fields and its list of answers, `JobsStore` the search field's controller.
- **Validation and reading input belong in the controller**, never in the page: the controller reads the store's values, sets the errors in the store, and the page only maps them to l10n text (`AddJobController.validate()`). No `Form` keys or `validator:` callbacks.
- **A small widget may keep a controller that only animates what the store already says.** A button's expand `AnimationController` can live in the button, as long as `isExpanded` is in the store. Pages never use this exception.
- **Per-item state goes in nested stores.** A `JobsStore` (or its success state) would hold a list of per-job stores, each with its own `isExpanded`, and its controller too when that matters; don't stretch the small-widget exception to per-item state.
- A page's `State` has no fields: it exists only for the post-frame `load()`, `mounted` checks and disposing the store. When unsure where something belongs, ask.
- **Controllers are `const`, stateless plain classes**: only `final` injected dependencies (repositories positional, `store` as `required` named, child controllers). They set `store.state` and the store's fields (and drive the store's own controllers, e.g. clearing its search field) and nothing else UI-related.
- On failure: `store.state = XStoreState.failure(failure); result.failure.throwError();`. Never swallow errors.
- `XPage` calls `controller.load()` in a post-frame callback when the state is initial, then switches exhaustively over the state (`ValueListenableBuilder`): one component per state, one state per component. A fields-only page just builds from the store's fields.
- Widgets for one feature go in its `components/`; shared ones in `ui/app/components/`; generic design-system ones in `packages/app_design_system`.
- Naming: `XComponent` is a page section owned by that page (`JobsFiltersComponent`); `XWidget` is a small reusable piece (`JobListTileWidget`).
- Logos: use `JobLogoWidget` (source-provided logo, falling back to the site favicon through `FaviconImage` + `EnvironmentSettings.faviconProxy`). Never fetch logos in datasources. Third-party `Image.network` calls set `webHtmlElementStrategy: WebHtmlElementStrategy.fallback`: on web, Flutter fetches images with CORS, which logo hosts and the favicon proxy don't send, so the image falls back to an `<img>` element.

### Routing
Every screen must open from a URL or deep link alone.
- Inputs are primitives in path/query params, parsed leniently, never objects via `extra`. Detail screens take an **id** and load in their controller.
- Each feature has `XRouteConfig extends AppRouteConfig` (static `basePath`, `hasValidParams`, `getRouteFromParams`) and `XRoute extends AppRoute` (`toPath`, `toScreen`), registered in `app_routes.dart` or `shell_route.dart`.
- Navigate with typed routes (`context.goToRoute(XRoute(...))`, `context.pushRoute(...)`), never raw paths or the deprecated `pushAndPopUntilRoutePath` / `popUntilRoutePath`.

### Dependency injection
- Register datasources and repositories in `AppDependencies._registerAll`, each datasource next to the repositories that use it (no `// --` separators: `avoid_comments`). Never controllers or stores; routes build those.
- **Only routes use the service locator** (plus `main.dart` bootstrap). Deeper dependencies are passed through constructors.
- Locator-resolved dependencies are positional params; everything the caller builds (store, child controllers) is `required` named.

### Configuration
- Compile-time only, via `EnvironmentSettings` (`lib/src/domain/environment_settings.dart`, `String/bool.fromEnvironment` as constructor defaults) fed by `--dart-define-from-file=.env`. New keys go in `example.env`. Optional API keys (e.g. a GitHub token) must be optional: the source works without them or is skipped.

## Tests

- Each package tests itself: app tests mirror `lib/src` under `test/src` (`flutter_test`); `job_radar_core` uses `package:test`.
- Every source model gets a parsing test with a **small, trimmed real payload** in `packages/job_radar_core/test/fixtures/job_sources/` (strip personal data; keep only what the test needs).
- `JobSearchService` tests cover ranking, de-duplication and partial source failure. Use `mocktail` or small fakes.
- Live tests (real network) are tagged `live` and skipped by default.
- Test names follow `given ... when ... then ...`.

## Code style

- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas, `prefer_final_locals`, no `print`).
- **No `///` doc comments or explanatory comments**, except for something truly non-obvious (e.g. a source's quirk).
- Enum types end with `Enum` and live in a file named after them: `ColorModeEnum` in `color_mode_enum.dart` (values stay plain: `ColorModeEnum.dark`). Generated code is exempt.
- Small single-purpose classes; split rather than grow. Prefer `const` constructors and immutable state.

## Coupling and duplication

A guide, not a rule: don't duplicate or extract by reflex.
- **Duplicate rather than tie together.** Two sources parsing similar JSON copy a few lines rather than share a fragile helper.
- **Extract only with a real purpose:** a meaningful named operation (`HtmlToText`, `Rfc822Date`), hidden complexity, or a true single point of change.
- **No webs of calls:** features never reach into each other's controllers, stores or components.

## Privacy and safety

- The owner's name, email, CV and personal data never go into requests, headers, fixtures or commits. Sole exception: the application profile, which users save to their own Firestore document and the extension writes into the form they ask it to fill. The résumé never leaves the extension's storage except into such a form.
- Don't auto-apply to jobs or submit forms on the user's behalf. The app finds and organises, and the extension fills in; the user reviews and applies.

## Don't touch without asking

- `.env`, signing configs under `android/` and `ios/`, the version in `pubspec.yaml`.

## Git

- Branches: `main`, feature branches.
- Conventional Commits: `feat: ...`, `fix: ...`, `chore: ...`.
