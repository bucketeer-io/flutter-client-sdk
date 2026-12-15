# E2E tests

These tests run the example app on a device, emulator or simulator against a real Bucketeer backend. The `e2e` workflow (`.github/workflows/e2e.yml`) runs them on CI, in three groups per platform: `general test`, `optional configurations test` and `streaming test`.

## Running them

```bash
BKT_API_KEY=... BKT_API_ENDPOINT=... BKT_PUBLIC_API_KEY=... make e2e
```

| Setting (`--dart-define`) | Environment / CI secret | Used by |
|---|---|---|
| `API_ENDPOINT` | `BKT_API_ENDPOINT` | Every E2E test |
| `API_KEY` | `BKT_API_KEY` | Every E2E test (client key) |
| `PUBLIC_API_KEY` | `BKT_PUBLIC_API_KEY` | The streaming flag-change test only: a key that can update flags through `PATCH /v1/feature` |

The values are compiled into the test app. On CI only the streaming group gets `PUBLIC_API_KEY`.

Backend setup the streaming tests expect, for the `flutter` tag:

- `feature-flutter-e2e-string`: default `value-1`; a rule that serves `value-2` (reason `RULE`) when the user's `app_version` attribute is `0.0.1`.
- `feature-flutter-e2e-sse-android-string` and `feature-flutter-e2e-sse-ios-string`: string flags written only by the streaming flag-change test, one per platform, because the Android and iOS jobs run at the same time. Each run writes a fresh value, and no test reads a previous value back, so they are never restored.

## Streaming tests

`streaming_test.dart` covers `BKTConfigBuilder.enableStreaming(true)`:

1. After `updateUserAttributes`, the new attributes are evaluated over the stream (`value-2`, reason `RULE`, the listener sees `value-2`).
2. A flag change made on the backend reaches the app (the listener sees the new value).

### Why only direct tests

Flutter does no streaming itself: it passes `enableStreaming` to the native SDK and carries the native listener calls to Dart. These tests check both, connected to the backend directly, as an app is.

They can't tell whether a value came from the stream or from the native polling fallback. The native SDKs' own E2E tests check that with a recording proxy (Android `BKTClientStreamingProxyTests`, iOS `E2EStreamingProxyTests`).

### Timing

Each wait has a 20 s timeout, and the test's own flag update 10 s. The streaming config polls every 10 minutes, so no poll can deliver a value during a wait: if `enableStreaming` did not reach the native SDK, the tests fail.

### Known limit

The flag-change test can race the stream opening. An app cannot see when the stream is open, so a flag change written before that may not arrive, and the test fails with its own message. The native direct tests have the same limit.

### Shared state

The E2E backend is shared between CI runs, and the flag-change test writes flags on it. The `e2e` workflow runs in one concurrency group (`flutter-e2e-backend`): one run at a time, other runs wait their turn, and none is cancelled. Within one run, the Android and iOS jobs run at the same time and write different flags.
