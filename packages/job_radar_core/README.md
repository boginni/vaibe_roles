# job_radar_core

Pure Dart (no Flutter) job sources and search logic, used by the Flutter app.

- `createDefaultJobSources(dio)` builds every source; `createJobRadarDio()` a configured Dio.
- `JobSearchService(sources).search(params)` fans out, keeps keyword matches,
  ranks (title > description), de-duplicates, sorts newest first. One source
  failing is reported in `failedSources`; all failing throws `AllJobSourcesFailedFailure`.

```bash
dart test                               # offline tests with trimmed real fixtures
dart test --run-skipped -t live         # hits the real APIs
```
