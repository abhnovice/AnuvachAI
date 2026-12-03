# Android voice correction - 2026-11-30

> **Historical record** of version 0.1.1. See [architecture](../architecture/system.md) for the current voice path.

Both the microphone and the text composer use the authenticated live voice WebSocket. Typed messages are sent as text into that session and replies play as streamed PCM audio; typed input does not request microphone access. Conversation transcripts remain available for review.

## Corrections

- Acquire Android audio focus for greetings and typed replies, as well as microphone sessions. Use the speaker when no external audio route is selected and restore audio settings on release.
- Enable input when the voice socket is ready. A greeting no longer locks the controls or closes a session just as the employee starts typing or speaking.
- Allow up to 40 seconds to establish the voice session. Retain typed input while connecting and show voice failures beside the input controls.

## Validation

The deployed Cloud Run `/health` returned HTTP 200 with Firebase authentication enabled. Protected routes returned HTTP 401 without credentials, confirming that the endpoint is reachable and access control remains active.

The Flutter suite passed 32 tests with one existing live-flow test skipped. An additional real-socket test passed for authenticated upgrades, typed input, microphone PCM and returned audio. Regression coverage includes a delayed connection, typed input producing audio without microphone capture, input before the greeting finishes, interruption, reconnect, draft preservation, report review and language flows. Static analysis reports one existing informational lint in `lib/main.dart:535`; no new findings remain.

No Android phone was connected. Audible output, microphone capture and the authenticated deployed Gemini voice session have not been verified on a physical device. The release retains the repository's debug signing configuration and requires a configured trial account.

## Build

The ARM64 release targets current Android phones, uses HTTPS and Firebase authentication, and identifies itself as version 0.1.1, build 2:

```sh
cd apps/mobile
flutter build apk --release --target-platform android-arm64 --split-per-abi \
  --dart-define-from-file=.env.firebase.json \
  --dart-define=API_BASE_URL=https://anuvachai-git-425459156696.asia-south1.run.app \
  --dart-define=FIREBASE_AUTH_REQUIRED=true \
  --build-name=0.1.1 --build-number=2
```

Firebase client configuration remains in ignored local files. No server credential is packaged in the APK.

## Artifact verification

The release APK is 20,994,340 bytes (21.0 MB), contains only ARM64 native libraries, passes ZIP integrity validation and verifies with APK Signature Scheme v2. The compiled app contains the intended Cloud Run HTTPS endpoint. SHA-256: `ca3b52c4b4e7796b4a5a6fe6a40bbaef9645bf3247b75249042794906ef83972`.

The first build exhausted disk space while merging native libraries. After removing only session-created download/test caches and restarting Gradle with two workers in the temporary build copy, release compilation and packaging succeeded. The repository Gradle configuration was preserved.
