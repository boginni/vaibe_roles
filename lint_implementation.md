# architecture_lints in vaibe_roles

This project didn't use the plugin before. I added the plugin block to
`analysis_options.yaml` with every rule on, the same list `app_template` uses.

- Before: 357 reports. After: 62, and none of them are in `lib/src/ui`,
  `lib/src/external` or `lib/src/domain` except the setter `value` bug below.
- `flutter analyze`: no issues.
- Tests pass: the app (34), `job_radar_core` (32), `job_radar_cloud` (18, plus
  4 on the emulator) and the collector (3, plus 3 on the emulator).
- Nothing is committed. The working tree holds the whole change.

## What changed

### App (`lib/`)
- **locator_only_in_routes**
  - `shell_routes.dart` is now `shell_route.dart`.
  - `AppRoutes` receives the `AuthRepository` in its constructor; `main.dart`
    passes it.
- **avoid_private_repository_methods**, **repository_takes_no_functions**, **avoid_records**
  - The repositories have no private methods. Each method checks
    `auth.requireUser()` itself and returns early on failure.
  - The tracking mapping moved to `external/dto/models/tracked_job_model.dart`
    (`fromRecord`, `snapshot`, `toRecord`).
  - The choice between put and remove moved into `CloudTrackingDatasource.save`,
    using a new `TrackedJobRecord.isEmpty`.
  - `_normalizeUrl` became `AddCustomJobParamsEntity.normalizedUrl`.
  - `(a, b).wait` records became sequential awaits in the repositories, and a
    pending future started first in the controllers, so those still run in
    parallel. These are small Firestore reads on user actions.
- **Bool names**
  - `setSaved(job, saved:)` and its siblings became
    `isSaved:` / `isApplied:` / `isDismissed:`.
  - `setPaused(paused:)` became `isPaused:`, in the app and the collector.
- **avoid_widget_methods**, **max_lines**, **one_class_per_ui_file**
  - The `_buildSuccess` methods became `JobsSuccessComponent`,
    `TrackedJobsSuccessComponent` and `StrategiesSuccessComponent`.
  - Strategies also gained `StrategyCategorySectionWidget` and
    `StrategyTileWidget`; the `(String, String)` record of titles became two
    switches.
  - `RadarStatusComponent._bar` became `RadarStatusBarWidget`.
  - `JobListTileWidget` was split into `JobTileHeaderWidget`,
    `JobInfoLabelsWidget` and `InfoLabelWidget`.
- **class_says_what**
  - `Environment` is now `EnvironmentSettings`: a const class with
    `fromEnvironment` defaults, like app_template's.
  - `JobsFilters` is now `JobsFiltersParams`.
  - `MaterialTheme` is now `MaterialThemeFactory`.
  - Files were renamed to match.
- **avoid_comments**
  - The `// --` separators in `AppDependencies` are gone (`_init` is now
    `_registerAll(GetIt locator)`).
  - The other comments became shaped `///` with a `QUIRK:` tag.
- The rest are renames, blank lines, `== false` instead of `!`, and named
  locals for compound conditions.
- `CLAUDE.md` is updated where it named the old things: `shell_routes.dart`,
  `Environment`, `_init` with `// --`, `lib/src/models/` and
  `CloudJobStore.newestOnlyLifetime`.

### Packages
- **avoid_constructor_logic**: `job_radar_core` now has
  `lib/src/{entities,enums,models,params}` under `lib/src/dto/`. That is the
  only place the rule lets a model parse in a factory, and it mirrors the app's
  `domain/dto`.
- **plain_collection_elements**, **records_in_records_folder**
  - `JobSearchService`'s collection builders became loops or `where`.
  - `_SourceOutcome` became `records/source_outcome_record.dart`. It isn't
    exported.
- **avoid_static_values**: `GithubVagasDatasource.defaultRepositories` became
  the top-level `defaultGithubVagasRepositories`.
- **Naming**: `JsonReader.isoDate(assumeUtc:)` became `shouldAssumeUtc:`, and
  `JobFields.toFields(withDescription:)` became `shouldIncludeDescription:`.
- `job_radar_cloud`: renames, plus collection rewrites in `FirestoreClient`
  (`_encodeWrite`) and `CandidateProfile`.
- `app_design_system` and `custom_go_router`: arrow builders, a nested ternary,
  blank lines, and `maybePop`.

### Collector
- **data_store_holds_state**: `CloudJobStore` does I/O, so it's a datasource.
  - It's now `CloudJobDatasource`. `Collector.store` became
    `Collector.datasource`.
  - `newestOnlyLifetime` is a constructor parameter with a 30-day default.
- The close condition in `saveResult` is now named locals. The logic is the
  same, and the emulator test checks it.

## Left as they were (62)

1. **The `name_what_it_is` bug (16 reports)**. Every store setter is reported
   for `set state(XState value)`. The README says "fine as a setter's value",
   and `named_variable_visitor.dart` computes `isOfSetter`. But
   `NameWhatItIs.checkParameter` never reads it.
   - Fix in the lint: return early when `isOfSetter` is true for a non-bool.
   - I didn't change `feature_support_lib` from here.
2. **Rules that clash with each other: `TrackedJobRecord`**.
   - `records_in_records_folder` wants it in `records/`.
   - `avoid_constructor_logic` only lets a factory parse in `dto/models` or
     `dto/entities`.
   - A `fromFields` record class can't satisfy both. One fix: let
     `records/` factories parse too.
3. **Factories outside `dto/` (5)**: `RadarJob`, `CandidateProfile`,
   `RadarRun`, `RadarState` and `RadarStatus`, in `job_radar_cloud`'s
   `models/` and `schedule/`.
   - Moving them under `dto/models` is mechanical.
   - I didn't, because `schedule/` keeps the states next to `RunSchedule`.
     Your call.
4. **avoid_static_classes (8)**
   - `HtmlToText`, `JsonReader` and `Rfc822Date` are the named helpers
     `CLAUDE.md` asks for. `JsonReader` is called in every model.
   - `FirestoreValue`, `CloudPaths` and `JobFields` are the same kind of thing.
   - Making them instances means `const JsonReader().string(...)` everywhere,
     or injecting them into every model factory. I don't think that pays off.
     Maybe exempt pure functions with no state?
   - `AppAssetsResources` and `AppL10n` are generated.
5. **avoid_comments (2)**: the `// GENERATED CODE` headers in `app_assets`.
   The rule should skip generated files, or the generator should stop writing
   the header.
6. **avoid_widget_methods (2)**: these are framework contracts, not helpers:
   - `ThemeRegistry.of`: the `InheritedWidget.of` pattern.
   - `AppRoute.toScreen`: the router package's API.
7. **class_says_what (27)**: mostly public names that `CLAUDE.md`, the app and
   the collector all use.
   - `RadarJob`, `RadarState`, `RadarRun`, `RadarStatus`, `RunSchedule`,
     `CandidateProfile`, `ProfileAnswer`, `FirestoreClient`,
     `FirestoreDocument`, `FirestoreWrite`, `JobSearchService`.
   - In the router: `AppRoute`, `AppRouteConfig`, `RouteTransition`,
     `RouteWrapper`.
   - In the design system: `FaviconImage`, `PlaceHolderImage`,
     `ThemeRegistry`.
   - In the collector: `Collector`, `ServiceAccountToken`.
   - Renaming them is a cross-package API change, so it's yours to decide.
     Some suffixes may simply be missing from the list: `Service`, `Client`,
     `Schedule`, `Collector`.
   - `ServiceAccountToken` caches credentials but fetches them too, so `Store`
     would trip `data_store_holds_state`.

## Notes
- Widgets still read `const EnvironmentSettings().faviconProxy` directly. They
  could take it through their constructors, but that would thread it through
  several widgets for one string.
- `TrackedJobEntity.copyWith` takes `DateTime? Function()?` parameters. No rule
  minds, but it's the same "function as a parameter" smell
  `repository_takes_no_functions` targets.
