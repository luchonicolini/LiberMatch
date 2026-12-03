# LiberMatch — Maestro End-to-End Tests

This directory contains Maestro mobile UI end-to-end test flows organized by product area:

- `authentication/` — Welcome, email registration, email login, and Google authentication journeys.
- `onboarding/` — 18+ age gate and multi-step onboarding flows (to be added).
- `discovery/` — Discovery feed, swipe, filters, and match creation (to be added).
- `profile/` — Profile preview, editing, and photo management (to be added).
- `account/` — Settings, sign out, block/report, and account deletion (to be added).

## Prerequisites (Windows)

1. Java 17 or newer (verified: OpenJDK 17.0.10).
2. Android SDK & Emulator (`Pixel_10` available via `flutter emulators --launch Pixel_10`).
3. Maestro CLI installed via [official Windows/WSL instructions](https://docs.maestro.dev/getting-started/installing-maestro).
4. Compiled LiberMatch app installed on the emulator/device (`flutter run` or `flutter build apk`).

## Running Flows

```powershell
maestro test maestro/authentication/
```

> **Note:** Real authentication flows require a dedicated staging Supabase environment and isolated test accounts. Never commit credentials or OAuth secrets to this repository.
