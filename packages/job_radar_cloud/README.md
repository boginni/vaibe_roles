# job_radar_cloud

Pure Dart (no Flutter, no `dart:io`), used by the app on every platform and by
the collector in `components/job_collector_service/`:

- `FirestoreClient`: Firestore over its REST API (get, list, equality query,
  batched commit). Takes a token provider: a Firebase user's ID token in the
  app, a service-account access token in the collector.
- Document mappings: `CloudPaths`, `RadarJob`, `TrackedJobRecord`,
  `CandidateProfile` (also read by the browser extension), `RadarState`.
- Schedule rules: `RunSchedule` (every 12 h, one random run per window, never
  two runs less than one hour apart) and `RadarStatus`.

Why REST: the official FlutterFire plugins don't support Linux desktop, and
Dart has no Firebase Admin SDK.

The client accepts an emulator host for local testing.
