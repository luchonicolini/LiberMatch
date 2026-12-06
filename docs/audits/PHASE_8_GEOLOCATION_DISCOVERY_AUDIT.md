# LiberMatch — Phase 8: Geolocation & Discovery Audit

**Date:** 2026-12-06  
**Branch:** `audit/full-system-audit`  
**HEAD Commit:** `c1d07df`  
**Status:** `DIAGNOSING` (read-only audit complete; awaiting approval for Phase 8 geolocation design)

---

## 1. Executive Summary
- **GPS-based proximity discovery:** **NOT IMPLEMENTED.** `DeviceLocationService` (`geolocator` + `geocoding`) resolves `latitude`, `longitude`, and `city` on-device during onboarding, but **coordinates are never persisted to Supabase**.
- **PostGIS:** **NOT IMPLEMENTED** (`pg_extension` shows neither `postgis` nor `earthdistance` installed).
- **Exact coordinate exposure:** **NO** (because coordinates are not stored in `public.profiles` or returned by `get_discovery_profiles` / `get_community_profiles`).
- **Triangulation / location inference:** **LOW RISK CURRENTLY** (only coarse `distance_band` text `'under_5_km' | 'five_to_10_km' | 'ten_to_25_km' | 'same_city'` is stored), **HIGH RISK IF NAIVELY IMPLEMENTED** without server-side band bucketing.

---

## 2. Findings

### `GEO-01` (High — `CONFIRMED BUG` / Missing Backend Integration)
- **Location:** `lib/features/onboarding/data/device_location_service.dart`, `public.profiles`, `public.get_discovery_profiles`.
- **Evidence:** `DeviceLocationService.detectLocation()` returns `latitude` and `longitude`, but `public.profiles` only has `city` (`text`) and `distance_band` (`text`). `get_discovery_profiles` does not filter or rank by geographic distance.
- **Impact:** Discovery does not prioritize nearby profiles by real GPS proximity.
- **Recommended Correction:** Add private `public.profile_locations (user_id PK, latitude, longitude, accuracy_meters, updated_at)` with owner-only RLS (`auth.uid() = user_id`), and compute coarse `distance_band` server-side inside `get_discovery_profiles` (never returning raw coordinates).

### `GEO-02` (Medium — `DESIGN/ARCHITECTURE CONCERN`) — No foreground location refresh or staleness handling
- **Location:** `lib/features/onboarding/data/device_location_service.dart`
- **Evidence:** Location is only requested during onboarding; `position.accuracy` and `position.timestamp` are not recorded, and there is no foreground refresh when opening Discovery.
- **Recommended Correction:** Record `accuracy_meters` and `updated_at`; refresh on Discovery open only when `updated_at` is older than 15–30 minutes and permission is already granted (no background tracking).

### `GEO-03` (Informational — `ACCEPTED LIMITATION`) — GPS spoofing / mock locations
- **Note:** Device GPS is not proof of residence or physical presence; mock-location apps or VPNs cannot be 100% prevented on client devices.

### `GEO-04` (Informational — `NOT TESTED`) — Physical device (`SM A146M`) GPS permission & revocation walkthrough
- **Note:** Offline widget tests pass; live Android 15 permission grant/deny/revoke walkthrough on `SM A146M` remains pending.

---

## 3. Test Execution Results
- `flutter test test/features/discovery/` (`NO_PROXY=127.0.0.1,localhost`): Executed (see final report for exact count).
- `flutter analyze` & `dart format --set-exit-if-changed .`: 0 issues / 0 changes (verified at `c1d07df`).

---

## 4. Phase 8 Implementation & Verification (`0010` & `0011`)
- **Migrations Applied to Staging (`vvdlyaczgthxrpjdywax`):**
  - `0010_phase_8_postgis_and_profile_locations` (`{"success":true}`)
  - `0011_phase_8_discovery_geo_ranking` (`{"success":true}`)
- **Live Staging Geo Test (`ROLLBACK`):** `within_1km_rows: 0` (`PASS` — User 2 at ~3 km excluded when User 1's radius is 1 km).
- **Flutter:** `dart format --set-exit-if-changed .` (`102 files, 0 changed`), `flutter analyze` (`0 issues`), `flutter test` (`131/131` passing).
- **Pending:** Physical-device (`SM A146M`) GPS permission grant/deny/revoke walkthrough.
