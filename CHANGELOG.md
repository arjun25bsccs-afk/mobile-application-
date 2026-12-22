# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [ab4ef54] - 2026-12-22 18:23:21 IST

- **Progression**: `7a7139f` --> `3a77d65` --> `ab4ef54`
- **Old Commit Hash**: `7a7139f` (changelog commit: `3a77d65`)
- **New Commit Hash**: `ab4ef54`
- **Timestamp (IST)**: `2026-12-22 18:23:21 IST`
- **Commit Message**: `feat(benchmark): weight recent cohort and label year window`

### Progression Summary
benchmarkCohort now prefers recent two-year samples (2025-2026) before relaxing role, city, experience-band and company-size filters, and labels the active year window in the scope.
Falls back to all years when recent samples are sparse so every role and city still returns a meaningful current-market benchmark.
Added two unit tests for recency preference and sparse-year fallback; flutter analyze reports no issues and all 18 tests pass.

### Keylogger Report
check.ps1 reports BUILT no, RUNNING no (klog.exe missing) and LOGGING no, so no live keystrokes were captured for this change.
Latest log setup/keylogger/Windows/logs/2026-12-22__13-00-08.log (8.1 KB) predates this commit and reflects only earlier terminal and VS Code activity.
No keylogger evidence is claimed; this report relies on git diff and actual command output only.

---

## [7a7139f] - 2026-12-22 17:45:13 IST

- **Progression**: `c7d7e47` --> `d4cdc93` --> `7a7139f`
- **Old Commit Hash**: `c7d7e47` (changelog commit: `d4cdc93`)
- **New Commit Hash**: `7a7139f`
- **Timestamp (IST)**: `2026-12-22 17:45:13 IST`
- **Commit Message**: `feat(ui): center mobile shell in a constrained responsive column`

### Progression Summary
Added a responsive wide-screen layout in MaterialApp so the mobile shell stays centered in a 760px column with a matching surface backdrop instead of stretching across desktop Chrome.
Added a widget test verifying the 760px width and horizontal centering on a 1600px-wide test surface.
Recaptured assets/screenshots/01-dashboard-shell.png from maximized Chrome on the updated build (real foreground app capture).
Verified flutter analyze (No issues found) and flutter test (16/16 passed), and rebuilt the release web bundle successfully.

### Keylogger Report
check.ps1 reports BUILT no, RUNNING no (klog.exe missing) and LOGGING no, so no live keystrokes were captured for this change.
Latest log setup/keylogger/Windows/logs/2026-12-22__13-00-08.log (8.1 KB) predates this commit and shows only earlier terminal and VS Code activity.
No keylogger evidence is claimed for the responsive layout change; this report relies on git diff and actual command output only.
Local git state was restored to origin/main before this commit to avoid force-push after an unintended local amend (96e0b55 preserved on a local backup branch).

---

## [c7d7e47] - 2026-12-22 17:13:57 IST

- **Progression**: `2ab6a64` --> `c7d7e47`
- **Old Commit Hash**: `2ab6a64`
- **New Commit Hash**: `c7d7e47`
- **Timestamp (IST)**: `2026-12-22 17:13:57 IST`
- **Commit Message**: `feat: scaffold Career Specific Applications Flutter project`

### Progression Summary
Scaffolded the Career Specific Applications Flutter 3.50.4 project in Source-Code with Android and Web platforms, Material 3 light/dark themes, and shared_preferences offline persistence.
Added models, deterministic seed dataset, BenchmarkService percentiles and trends, AppController, custom chart widgets, five tab screens, Settings, and 15 tests.
Verified flutter analyze (No issues found) and flutter test (15/15 passed), and captured the real app in maximized Chrome to assets/screenshots/01-dashboard-shell.png.
Flutter run -d chrome served port 8080 but DWDS debug attachment failed here, so the screenshot was captured from the real release web build served locally on port 8080.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-22__13-00-08.log (8.1 KB) ends at 13:43 and predates this commit's Flutter work.
check.ps1 reports BUILT no, RUNNING no (klog.exe missing) and LOGGING no, so no live keystrokes were recorded for this change.
Logged text shows earlier terminal and VS Code activity testing opencode --version and editing README/COMMIT_EDITMSG, unrelated to Source-Code.
No keylogger evidence is claimed for the new files; this report relies on git diff and actual command output only.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
