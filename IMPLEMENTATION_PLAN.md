# Implementation Plan — Career Specific Applications

## 1. Goal

Restated from the project brief:

- **Application Name:** Career Specific Applications
- **Package Name:** `career_specific_applications` (`com.example.career_specific_applications`)
- **Problem & Solution:** A salary benchmarking mobile application where professionals anonymously share compensation data by role, city, experience, and company size. Users enter their own details to see where they stand against market ranges, receive negotiation tips anchored to those ranges, and explore compensation trends for appraisals and job offers.
- **Outcome:** Opening the app lets a professional immediately benchmark their pay against role, city, experience, and company-size market data, submit compensation anonymously, inspect trends, and prepare for salary negotiations using offline-first local data.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Bar (Material 3 `NavigationBar`, 5 tabs)

| Tab | Icon | Screen | One-Line Purpose |
| --- | --- | --- | --- |
| **Benchmark** | `analytics_outlined` | `DashboardScreen` | Enter/edit your compensation details and view your percentile standing and P25/P50/P75/P90 market range. |
| **Explore** | `travel_explore_outlined` | `ExploreScreen` | Browse, search, filter, and sort anonymized compensation entries by role, city, experience, and company size. |
| **Share** | `add_circle_outline` | `ShareScreen` | Anonymously contribute compensation data (no name, email, or employer required) to update local benchmarks. |
| **Trends** | `trending_up_outlined` | `TrendsScreen` | Visualize salary progression by experience, city, company size, and year-over-year trends. |
| **Negotiate** | `handshake_outlined` | `NegotiateScreen` | Calculate target ask ranges, read contextual negotiation tips, copy offer/appraisal scripts, and track a prep checklist. |

### Secondary Screen (AppBar Action)

- **`SettingsScreen`** — Toggle Light / Dark / System theme, switch display currency (if enabled), view/delete locally submitted entries, reset sample data, and read the offline/privacy notice.

---

## 3. Data Model & Offline-First Local Persistence

No login or backend server is required. All data lives locally on-device using `shared_preferences` (JSON-serialized) behind a clean `CompensationRepository` abstraction so a backend API can be plugged in later if needed.

### Core Entities

- **`CompensationEntry`**
  - `id: String`
  - `role: String` (e.g., Software Engineer, Data Analyst, Product Manager, UX Designer, DevOps Engineer, QA Engineer, Marketing Manager, Business Analyst)
  - `city: String` (e.g., Bengaluru, Mumbai, Hyderabad, Pune, Delhi NCR, Chennai, Remote)
  - `experienceYears: int` (mapped to bands: `0–2 yrs`, `3–5 yrs`, `6–9 yrs`, `10+ yrs`)
  - `companySize: CompanySize` enum (`startup`, `midSize`, `enterprise`)
  - `baseSalary: double` (annual, stored in base unit — default INR LPA `₹L`)
  - `variableBonus: double` (annual)
  - `equityAnnual: double` (annualized stock/RSU value)
  - `totalCompensation` (computed getter: `base + bonus + equity`)
  - `year: int` (for YoY trend analysis, e.g., 2022–2026)
  - `isUserSubmitted: bool` (marks entries added locally by the user so they can manage/delete them)
  - `createdAt: DateTime`
- **`UserProfile`**
  - `role`, `city`, `experienceYears`, `companySize`, `baseSalary`, `variableBonus`, `equityAnnual`
- **`MarketStats`** (computed by `BenchmarkService`)
  - `sampleSize`, `min`, `p25`, `median (p50)`, `p75`, `p90`, `max`, `userPercentile`, `deltaFromMedian`, `deltaPercent`
- **`NegotiationTip` & `NegotiationScript`**
  - Contextual tips keyed to standing band (`belowP25`, `p25ToP50`, `p50ToP75`, `aboveP75`) plus editable/copyable appraisal & job-offer templates.
- **`ChecklistItem`**
  - `id`, `title`, `description`, `isDone` (persisted locally)

### Persistence Keys (`shared_preferences`)

- `csa_user_submissions_v1`: JSON list of user-contributed `CompensationEntry` records
- `csa_user_profile_v1`: JSON object for the user's current `UserProfile`
- `csa_checklist_v1`: JSON list of negotiation checklist completion states
- `csa_theme_mode_v1`: `system` | `light` | `dark`

### Seeded Sample Data

- A clearly labeled local seed dataset (~60 realistic anonymized entries across roles, cities, experience bands, company sizes, and years 2022–2026) loaded on first launch and merged with user submissions.
- UI displays a subtle disclaimer badge noting benchmark figures come from local/sample data plus user-contributed entries.

---

## 4. Theme & Folder Structure (`Source-Code/lib/`)

### Theme (Material 3, Light + Dark)

- Built with `ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E))` (teal/slate career-finance palette with amber/emerald semantic accents for standing indicators).
- Distinct `lightTheme` and `darkTheme` with consistent `CardThemeData`, `InputDecorationTheme`, `NavigationBarThemeData`, `ChipThemeData`, and accessible contrast.
- Respects `ThemeMode.system` by default with manual override in `SettingsScreen`.

### Folder-by-Folder File Structure

```text
Source-Code/
  lib/
    main.dart                              # Entry point, initializes repository & AppController
    app.dart                               # MaterialApp (M3 light/dark themes, root shell)
    theme/
      app_theme.dart                       # Light & dark ThemeData, color tokens, spacing
    models/
      company_size.dart                    # Enum + labels & experience band helpers
      compensation_entry.dart              # CompensationEntry JSON model
      user_profile.dart                    # UserProfile JSON model
      market_stats.dart                    # Percentile & summary statistics model
      negotiation_models.dart              # NegotiationTip, NegotiationScript, ChecklistItem
    data/
      seed_entries.dart                    # Anonymized offline sample dataset (2022-2026)
      negotiation_content.dart             # Curated negotiation tips, scripts, checklist items
      compensation_repository.dart         # Local storage (shared_preferences) + CRUD
    services/
      benchmark_service.dart               # Pure Dart percentile, filtering, trend aggregation
      formatters.dart                      # Currency (INR LPA) & percentage formatting helpers
    state/
      app_controller.dart                  # ChangeNotifier state coordinating repo & services
    widgets/
      range_bar_chart.dart                 # CustomPainter P25/P50/P75/P90 + user marker bar
      trend_line_chart.dart                # CustomPainter YoY compensation trend line chart
      comparison_bar_chart.dart            # CustomPainter horizontal/vertical bar comparison
      stat_metric_card.dart                # Reusable KPI summary card
      empty_state_view.dart                # Clean empty/no-results state widget
      filter_chip_row.dart                 # Scrollable role/city/exp/size filter bar
    screens/
      home_shell.dart                      # Scaffold + AppBar + 5-tab NavigationBar
      dashboard_screen.dart                # Tab 1: Benchmark standing & profile sheet
      explore_screen.dart                  # Tab 2: Filterable anonymous entries directory
      share_screen.dart                    # Tab 3: Anonymous compensation submission form
      trends_screen.dart                   # Tab 4: Market trends & breakdowns
      negotiate_screen.dart                # Tab 5: Ask calculator, tips, scripts & checklist
      settings_screen.dart                 # Theme mode, my submissions, reset data, privacy
  test/
    benchmark_service_test.dart            # Unit tests for percentiles, filters, trends
    compensation_entry_test.dart           # Serialization & validation unit tests
    widget_test.dart                       # Smoke test for shell navigation & tabs
```

*Charting uses pure Flutter `CustomPainter` widgets to avoid external charting package version conflicts and keep web/Android builds lightweight.*

---

## 5. Milestones (M1 – M6) & Screenshot Map

| Milestone | Scope / Deliverable | Verification | Screenshot |
| --- | --- | --- | --- |
| **M1** | Project skeleton, Material 3 light/dark theme, models, seed data, `shared_preferences` repository, `AppController`, 5-tab `NavigationBar` shell, and `SettingsScreen` theme toggle. | `flutter analyze`, `flutter test` | `assets/screenshots/01-dashboard-shell.png` |
| **M2** | `DashboardScreen` (Benchmark tab): user compensation profile form/bottom sheet, `BenchmarkService` percentile logic, `RangeBarChart` (P25/P50/P75/P90 + user pin), standing summary & gap vs median. | `flutter analyze`, `flutter test` | `assets/screenshots/02-benchmark-standing.png` |
| **M3** | `ShareScreen`: validated anonymous submission form (zero PII), instant merge into local dataset, confirmation feedback, and manage/delete user submissions in `SettingsScreen`. | `flutter analyze`, `flutter test` | `assets/screenshots/03-share-compensation.png` |
| **M4** | `ExploreScreen`: search bar, filter chips (role, city, experience band, company size), sort menu, dynamic min/median/max header, and entry detail bottom sheet. | `flutter analyze`, `flutter test` | `assets/screenshots/04-explore-directory.png` |
| **M5** | `TrendsScreen`: role-filterable `TrendLineChart` (YoY 2022–2026) and `ComparisonBarChart` views by experience band, city, and company size. | `flutter analyze`, `flutter test` | `assets/screenshots/05-market-trends.png` |
| **M6** | `NegotiateScreen`: target ask calculator anchored to market P50/P75/P90, standing-aware negotiation tips, copy-to-clipboard appraisal/offer scripts, persistent prep checklist, edge-case polish, and expanded tests. | `flutter analyze`, `flutter test` | `assets/screenshots/06-negotiation-guide.png` |

---

## 6. Verification Plan at Every Milestone

Run inside `Source-Code/`:

1. `flutter analyze` — must report 0 errors (address warnings cleanly).
2. `flutter test` — all unit and widget tests must pass.
3. Run `flutter run -d chrome --web-port=8080`, verify UI in maximized Chrome, and capture the milestone screenshot to `assets/screenshots/NN-short-name.png`. (If capture or Flutter run is blocked, record `"screenshot not captured"` in `CHANGELOG.md` honestly.)
4. Pause at the commit checkpoint and wait for user reply before running the 2-commit `commit-progression-changelog-builder` workflow (primary commit + `docs(changelog): record progression for <hash>` + push to `origin`).

---

## 7. Risks, Blockers & Open Questions

### Environment Blockers Observed in Step 1

- **Flutter / Dart SDK missing:** `flutter` and `dart` are not installed or not in `PATH`. Until installed, `flutter create`, `flutter analyze`, `flutter test`, `flutter run -d chrome`, Chrome app screenshots, and APK/AAB release builds cannot be executed.
- **Android `adb` missing:** Not found in `PATH` or default `%LOCALAPPDATA%\Android\Sdk\platform-tools\`. Needed for physical Android device deployment/testing.
- **Python PATH shadowing:** `python` resolves first to the WindowsApps stub (which fails to run). Invoke `C:\Users\arjun\AppData\Local\Python\bin\python.exe` directly (`Python 3.15.0`) when running `update_changelog.py`.
- **Nested git repositories:** The outer workspace folder (`mobile appliction`) has an empty `.git` (no commits, no remote). The template lives in `Common-Template/`, which has its own `.git` (`main`, `origin = https://github.com/SOCS-Elite-WR-2027/Common-Template.git`).

### Open Questions for Approval

1. **Target Git repository:** Confirm whether commits should be made inside `Common-Template/` and pushed to `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`, or if you have a different repository URL for this app.
2. **Currency default:** Confirm **INR Lakhs Per Annum (`₹L`)** as default (with optional toggle to USD `$k`), or prefer another default currency.
3. **Sample roles & cities:** Are the default career roles (Software Engineer, Data Analyst, Product Manager, UX Designer, DevOps Engineer, QA Engineer, Marketing Manager, Business Analyst) and cities (Bengaluru, Mumbai, Hyderabad, Pune, Delhi NCR, Chennai, Remote) suitable, or do you want a different domain focus?
4. **Flutter SDK:** Will you install Flutter on this machine before Step 3, or should we scaffold the Dart/Flutter source files for you to run later once Flutter is installed?
