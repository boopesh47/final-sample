# AccessMap — Implementation Plan

> **Working folder:** `Source-Code/` (all `flutter` commands run here)  
> **Package ID:** `com.example.access_map` (`--project-name access_map --org com.example --platforms=android,web`)  
> **Status:** Draft awaiting approval (no app code written yet)

---

## 1. Goal

**Problem Statement:**  
An accessibility obstacle reporter for public spaces. Users photograph broken ramps, blocked footpaths, missing tactile paving, or out-of-order lifts with their location, and the app sends the report to the responsible authority, tracks its status publicly, and shows a city-wide fix-rate board. **Explicitly does not plan routes or travel.**

**Outcome:**  
Accessibility barriers such as broken ramps or blocked footpaths are reported to the responsible authority with photos and location. Public status tracking and a city-wide fix-rate board push for real improvements.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation (`NavigationBar` — 4 destinations)
1. **Reports** — Public accessibility obstacle feed with KPI strip, search, category/status filters, and quick link to submit a report.
2. **Report** — Guided barrier submission form: category, severity, photo capture/upload, GPS/manual location, auto-assigned authority, and submit.
3. **Board** — City-wide fix-rate leaderboard ranking municipal wards and responsible authorities, plus resolution breakdown by barrier category.
4. **Activity** — Locally tracked reports submitted from this device, offline outbox queue ("Sync Now"), theme mode (System / Light / Dark), and data reset.

### Secondary Screen (pushed route)
5. **Report Detail** — Full barrier photo, location metadata & coordinates, responsible authority card, public status timeline, community confirmation ("Still here" / "Verified fixed"), and simulated status update control for testing.

*(No login screen — public reporting and status tracking work immediately offline-first. No route/navigation planner anywhere in the app.)*

---

## 3. Data Model & Offline-First Persistence

### Core Entities
- **`ObstacleCategory`** (enum): `brokenRamp`, `blockedFootpath`, `missingTactilePaving`, `outOfOrderLift`
- **`ReportSeverity`** (enum): `critical`, `high`, `medium`
- **`ReportStatus`** (enum): `queuedOffline`, `submitted`, `acknowledged`, `inProgress`, `fixed`
- **`Authority`**: `id`, `name`, `department`, `contactEmail`, `slaDays`, `handledCategories`
- **`StatusEvent`**: `status`, `timestamp`, `note`, `updatedBy`
- **`ObstacleReport`**:
  - `id` (String, e.g. `AM-2026-001`)
  - `category` (`ObstacleCategory`)
  - `title` (String)
  - `description` (String)
  - `severity` (`ReportSeverity`)
  - `ward` (String)
  - `address` (String)
  - `latitude` / `longitude` (double)
  - `photoDataBase64` (String? — portable across Android and Web; falls back to category placeholder illustration when absent)
  - `authorityId` (String — mapped automatically from category + ward)
  - `status` (`ReportStatus`)
  - `createdAt` / `updatedAt` (DateTime)
  - `confirmations` (int — public "Still blocked" upvotes)
  - `isMine` (bool — flags reports created on this device)
  - `timeline` (`List<StatusEvent>`)
- **`WardFixStats`** (computed view model): `ward`, `authorityName`, `totalReports`, `fixedCount`, `openCount`, `fixRatePercent`, `avgDaysToFix`

### Persistence Approach
- **Offline-first local store** backed by `shared_preferences` serializing JSON snapshots (works identically on Android and Chrome Web without native SQLite setup issues).
- On first launch, seeds realistic sample city data across 4–5 wards and 3–4 responsible authorities (clearly labeled as sample/seed data so nothing is misrepresented as live municipal data).
- Submitting a report writes immediately to the local store as `submitted` (or `queuedOffline` when offline-simulation mode is toggled) and exposes a manual **Sync Now** action in **Activity** to flush queued reports.
- Repository interface (`ReportRepository`) isolates persistence so a real municipal HTTP API can replace the local adapter later without touching UI code.

---

## 4. Theme & Accessibility Standards

- **Material 3** (`useMaterial3: true`), both **Light** and **Dark** themes.
- High-contrast, accessibility-first palette:
  - Primary seed: deep civic teal (`#0B6E6E`) — clear contrast in light and dark modes
  - Status badges always combine **color + icon + text label** (never color alone)
  - Minimum interactive touch target: `48×48 dp`
  - Clear `Semantics` labels on buttons, photo previews, status chips, and chart bars
  - Dynamic font scaling respected (no hard-clipped card heights)

---

## 5. Folder Structure (`Source-Code/lib/`)

```text
Source-Code/
  lib/
    main.dart                       # App entry point & state wiring
    app.dart                        # MaterialApp, themes, NavigationBar shell
    core/
      theme/
        app_theme.dart              # Material 3 light/dark themes & color tokens
      constants/
        seed_data.dart              # Seeded wards, authorities, sample reports
      widgets/
        status_badge.dart           # Accessible icon+label status chip
        category_icon.dart          # Consistent obstacle category icon/color helper
        metric_card.dart            # Reusable KPI metric tile
    models/
      obstacle_report.dart          # Entities, enums, JSON (de)serialization
      authority.dart                # Responsible authority model
      fix_rate_stats.dart           # Computed ward & category fix-rate stats
    services/
      report_repository.dart        # Abstract repository interface
      local_report_repository.dart  # Offline-first shared_preferences JSON store
      authority_router.dart         # Maps category + ward -> responsible authority
      photo_service.dart            # Photo picker wrapper (Android + Web safe)
      location_service.dart         # GPS lookup wrapper + manual fallback
    state/
      access_map_controller.dart    # ChangeNotifier managing reports, filters, sync, theme
    screens/
      reports_feed_screen.dart      # Tab 1: Public status tracking feed
      report_form_screen.dart       # Tab 2: New obstacle report form
      fix_rate_board_screen.dart    # Tab 3: City-wide fix-rate leaderboard
      activity_screen.dart          # Tab 4: My reports, offline queue, settings
      report_detail_screen.dart     # Secondary: Full details, timeline, actions
    widgets/
      report_card.dart              # Public feed report card
      filter_bar.dart               # Category/status filter chips & search
      ward_rank_tile.dart           # Fix-rate board leaderboard row
      fix_rate_bar_chart.dart       # Accessible horizontal bar chart (custom widgets)
      status_timeline.dart          # Vertical status progression timeline
  test/
    models_test.dart                # Serialization & authority routing tests
    stats_test.dart                 # Fix-rate calculation & sorting tests
    widget_test.dart                # Navigation shell & core flow smoke tests
```

---

## 6. Milestones (M1 – M6)

Each milestone is a single, working, commit-ready increment ending with `flutter analyze`, `flutter test`, a Chrome screenshot (when Flutter is available), and a 2-commit checkpoint (`change` + `docs(changelog)`).

| Milestone | Deliverable | Screenshot | Verification |
| :--- | :--- | :--- | :--- |
| **M1** | App scaffold, Material 3 light/dark theme, bottom `NavigationBar` shell, data models, `authority_router`, and seeded `LocalReportRepository` | `assets/screenshots/01-shell-theme.png` | `flutter analyze`, `models_test.dart` |
| **M2** | Public **Reports** feed with KPI summary strip, search, category/status filters, and accessible `ReportCard` widgets | `assets/screenshots/02-reports-feed.png` | `flutter analyze`, widget smoke test |
| **M3** | **Report Detail** screen with photo preview, coordinates, responsible authority card, public status timeline, and "Still blocked" / status update actions | `assets/screenshots/03-report-detail.png` | `flutter analyze`, detail flow test |
| **M4** | **Report** barrier form with photo capture/upload (web-safe fallback), GPS/manual location, auto-assigned authority preview, validation, and offline-first save | `assets/screenshots/04-report-form.png` | `flutter analyze`, form validation & save test |
| **M5** | **Fix-Rate Board** screen with overall city fix rate, category resolution breakdown bars, and ward/authority leaderboard sorting | `assets/screenshots/05-fix-rate-board.png` | `flutter analyze`, `stats_test.dart` |
| **M6** | **Activity** screen (my reports, offline outbox queue & "Sync Now", light/dark/system theme toggle, reset sample data), accessibility polish, and final tests | `assets/screenshots/06-activity-settings.png` | `flutter analyze`, full `flutter test` |

---

## 7. Verification Strategy

- Run inside `Source-Code/` at every milestone:
  - `flutter analyze` → **0 errors**
  - `flutter test` → **all tests passing**
- Visual verification on Chrome (`flutter run -d chrome --web-port=8080`) captured to `assets/screenshots/NN-short-name.png` and referenced in the milestone's `CHANGELOG.md` entry.
- Final release step:
  - `flutter build apk --release` → copy to `apk/access_map-1.0.0.apk`
  - `flutter build appbundle --release` → copy to `apk/access_map-1.0.0.aab`
  - Windows keylogger verification (`setup/keylogger/Windows/check.ps1`)
  - Artifacts `.apk` and `.aab` are **not** committed unless explicitly requested.

---

## 8. Risks & Open Questions

1. **Missing toolchain (blocker for running/building):** `flutter`, `dart`, and `adb` are currently **not installed / not on `PATH`** on this machine. Plan approval and pure file scaffolding can proceed, but `flutter create`, `flutter analyze`, `flutter test`, Chrome screenshots, and APK/AAB builds require Flutter SDK (and Android SDK for APK/AAB/`adb`).
2. **Baseline commit still pending:** The 20 template files from Step 1 remain staged and uncommitted on `master` (unborn branch). Please confirm committing those first before committing `IMPLEMENTATION_PLAN.md`.
3. **Simulated authority dispatch:** Without a real municipal backend URL/API key, authority submission and status transitions are simulated locally in an offline-first repository. Should we keep the clean `ReportRepository` interface for a future API?
4. **Camera & GPS on Chrome Web vs. Android:** Browser camera/geolocation APIs behave differently from Android permissions; `photo_service.dart` and `location_service.dart` will include safe manual upload / manual coordinate entry fallbacks so the app works reliably in both Chrome and Android.
5. **No route planning:** Per the problem statement, maps/directions/trip-planning are strictly excluded — only barrier reporting with coordinates/landmark, public tracking, and fix-rate metrics are included.
6. **Commit count note:** With Step 1 (2), Step 2 (2), Step 3 (2), M1–M6 (12), and Step 5 (2), the plan reaches **20 commits** across 10 meaningful checkpoints without padding.
