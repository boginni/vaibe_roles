# Harness pending fixes

## 0001-state-and-widget-variables

Applied: CLAUDE.md (UI feature) rewritten; `AddJobPage`, `SignInPage` and `JobsPage` refactored so their stores own the text controllers and field errors, and their controllers validate and read input.

Left open (decisions for the owner):

- **Scroll positions are not in any store.** The jobs, my jobs and strategies lists keep their scroll offset only because `ShellPage` uses an `IndexedStack`. By the new rule ("needed to restore the widget as the user left it") a `ScrollController` would belong in each store, but none exists today and restoring after a cold deep link was never a requirement. Not changed; ask before adding.
- **Who disposes a store.** The harness now says the page that owns the store disposes it (`State.dispose` → `store.dispose()`), which works because `RouteWrapper` keeps the route, and so the stores, for exactly as long as the page lives. Stores without controllers (`TrackedJobsStore`, `StrategiesStore`, `RadarStatusStore`, `ShellStore`, `SplashStore`) are still not disposed. If routes ever get a dispose hook in `custom_go_router`, moving disposal there would be cleaner (unrequested package change, so not done).
- **Sign-in errors stay on screen until the next submit**, like the old `Form` without auto-validation; they are not cleared while typing.
- The template's `CLAUDE.md` (outside this repo) is the proposal's target and is not touched here.
