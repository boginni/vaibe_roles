# Harness pending fixes

## 0001-state-and-widget-variables

Applied: CLAUDE.md (UI feature) rewritten; `AddJobPage`, `SignInPage` and `JobsPage` refactored so their stores own the text controllers and field errors, and their controllers validate and read input.

Left open (decisions for the owner):

- **Scroll positions are not in any store.** The jobs, my jobs and strategies lists keep their scroll offset only because `ShellPage` uses an `IndexedStack`. By the new rule ("needed to restore the widget as the user left it") a `ScrollController` would belong in each store, but none exists today and restoring after a cold deep link was never a requirement. Not changed; ask before adding.
- **Who disposes a store.** The harness now says the page that owns the store disposes it (`State.dispose` → `store.dispose()`), which works because `RouteWrapper` keeps the route, and so the stores, for exactly as long as the page lives. Stores without controllers (`TrackedJobsStore`, `StrategiesStore`, `RadarStatusStore`, `ShellStore`, `SplashStore`) are still not disposed. If routes ever get a dispose hook in `custom_go_router`, moving disposal there would be cleaner (unrequested package change, so not done).
- **Sign-in errors stay on screen until the next submit**, like the old `Form` without auto-validation; they are not cleared while typing.
- The template's `CLAUDE.md` (outside this repo) is the proposal's target and is not touched here.

## 0002-store-states-and-constructors

Applied: CLAUDE.md (UI feature) now says a state is a screen, stores with states start in `initial`, plain fields sit next to states (single-screen pages have fields only), and constructors run no logic. Refactored:

- `AddJobStore` (`editing`/`saving`), `SignInStore` (`editing`/`submitting`) and `ShellStore` (single `ready`) are fields-only stores (`isSaving`, `isSubmitting`, `mode`, `tab`…) that implement `ValueListenable<XStore>`, like `AppStore`.
- `SplashStore` started in `loading` and held nothing: removed. `SplashController.init()` now wraps `AppController.init()`, so the page no longer reaches into the app controller.
- `TrackedJobsStore.tab` and `JobsStore.filters` moved out of the success state into plain fields (they exist whatever the state).
- Jobs, my jobs and strategies pages render `initial` as a blank frame instead of sharing the loading spinner.
- `FirestoreClient` and `FirebaseAuthClient` no longer branch in their constructors (root URLs are getters); `RainbowThemeBuilder` starts its animation in `initState` (and now disposes it).

Left open (decisions for the owner):

- **One component per state, not yet one file per state.** `JobsPage` and `TrackedJobsPage` build success in private `_buildSuccess` methods and loading/failure inline, and `StrategiesPage` likewise; none has `<feature>_<state>_component.dart` files. Extracting them is mechanical but large (many callbacks); not done.
- **`RadarStatusComponent` builds nothing for both `initial` and `failure`.** Strictly "two states, same component", but `failure` carries the `Failure` and the bar just hides; kept.
- **Constructor defaults kept:** `clock ?? DateTime.now…` (`RadarRepositoryImpl`, `AuthSessionDatasource`, `Collector`), `iconUrl ?? url` (`SearchStrategyEntity`), and `AddJobRoute` building its store with `DateUtils.dateOnly(DateTime.now())`. Read as default values, not logic.
- **Not exercised by tests:** splash, shell tab selection, my jobs tab move and the blank `initial` frames (no tests exist for those pages). Add job, sign in, jobs filters and the cloud clients (unit + emulator) are covered.
