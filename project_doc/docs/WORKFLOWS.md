# WORKFLOWS.md — Standardized Android Flutter + Supabase SDLC Workflows

All workflows below use native Android/Flutter tools (`flutter`, `dart`, `git`, `keytool`) plus the two targeted static audit scripts (`project_doc/script/check_security.py`, `project_doc/script/check_a11y.py`).

> **Environment Note:** When running `flutter` or `dart` from sandboxed agent terminals on this host, `BypassSandbox: true` is required because the Flutter SDK resides outside the workspace sandbox at `/Users/mukund/development/flutter/bin`.

---

## 1. Development Workflow

1. **Pre-Flight Context:** Read [GEMINI.md](GEMINI.md), [MEMORY.md](MEMORY.md), and [AGENTS.md](AGENTS.md).
2. **Branching:** Create a focused branch (`feat/<topic>`, `fix/<topic>`, `chore/<topic>`) from `main`.
3. **Implementation Rules:**
   - Place new domain logic under `lib/Modules/<Feature>/{bloc,data/{model,repo},view}` without `part`/`part of`.
   - Keep models immutable (`const`, `fromJson`, `toJson`, `copyWith`).
   - Route all tax/discount/round-off calculations through `GstCalculator`.
   - Route all logo/signature processing through `ImageCompressorService` + `SupabaseStorageService`.
   - Include `tooltip` on every `IconButton` and `semanticLabel` (or `excludeFromSemantics: true`) on every `Image`.
4. **Local Formatting & Analysis on Changed Files:**
   ```bash
   dart format <modified_files.dart>
   flutter analyze
   ```

---

## 2. Testing Workflow

Run targeted tests during development and the full suite before review:

```bash
# Full automated test suite (unit, widget, PDF, CSV, GST, Android accessibility)
flutter test

# With coverage output (coverage/lcov.info)
flutter test --coverage

# Targeted suites
flutter test test/gst_calculator_test.dart
flutter test test/accessibility_test.dart
flutter test test/payment_recording_test.dart
flutter test test/logo_and_signature_test.dart
flutter test test/customer_form_and_states_test.dart
```

### Writing New Tests
- Never call live Supabase endpoints in unit/widget tests. Inject fake subclasses of `InvoiceRepository`, `CustomerRepository`, `ItemRepository`, `DashboardRepository`, or `SettingsRepository` via optional widget constructor parameters.
- Add `SemanticsHandle` + `meetsGuideline(...)` assertions in `test/accessibility_test.dart` for new screens or shared interactive widgets.

---

## 3. Debugging Workflow

1. **Static & Type Issues:** Run `flutter analyze` and inspect `../../analysis_options.yaml`.
2. **Auth / RLS Failures (`AuthException` / PostgREST errors):**
   - Check `Supabase.instance.client.auth.currentSession` expiry and `businesses.is_active` / `is_deleted` flags.
   - Verify RLS policy predicates in [GEMINI.md](GEMINI.md#4-database-schema--supabase-setup) match the query's `user_id` / `invoice_id`.
3. **PDF & Font Rendering Issues:**
   - Offline tests log `Error loading Roboto-Regular, fallback to Helvetica`; confirm non-ASCII symbols (`₹`) are rendered as `Rs.` in PDFs while UI screens use `CurrencyFormatter` (`₹`).
   - For missing logos/signatures in PDFs, inspect `PdfInvoiceGenerator._fetchImageBytes` (supports `data:image` Base64, local `file://` paths on Android, and HTTP/HTTPS).
4. **Android Runtime / Emulator Debugging:**
   ```bash
   flutter run
   ```
5. **Security / Accessibility Regressions:**
   ```bash
   python3 project_doc/script/check_security.py
   python3 project_doc/script/check_a11y.py
   ```

---

## 4. Code Review Workflow

Before approving or merging any change:
1. Run native quality gates + static security/a11y scans:
   ```bash
   flutter analyze
   dart format --output=none --set-exit-if-changed <modified_files.dart>
   flutter test
   python3 project_doc/script/check_security.py
   python3 project_doc/script/check_a11y.py
   ```
2. Verify domain & architecture checklist:
   - [ ] No GST or round-off math inside UI widgets (`GstCalculator` used).
   - [ ] `constant` dirty flags (`isHomeChanged`, `isInvoicesChanged`, `isCustomersChanged`, `isBusinessChanged`) updated after writes/deletes.
   - [ ] `if (mounted)` checked before `BuildContext` usage after `await`.
   - [ ] No `print()` statements, hardcoded secrets, or unignored keystores (`git ls-files` clean).
   - [ ] Tests added/updated and passing without skipped assertions.
   - [ ] [GEMINI.md](GEMINI.md) Section 12 (and [MEMORY.md](MEMORY.md) / [DECISIONS.md](DECISIONS.md) if applicable) updated.

---

## 5. Android Build Process

Ensure `android/key.properties` and `android/app/upload-keystore.jks` exist locally (never commit them; `android/.gitignore` excludes them).

```bash
# Production App Bundle (Google Play Store)
flutter build appbundle --release

# Verify signing certificate (requires keytool)
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab

# Production APK (sideload / QA)
flutter build apk --release
```

---

## 6. Android Play Store Deployment Workflow

1. **Pre-Release Checks:**
   ```bash
   flutter analyze
   flutter test
   python3 project_doc/script/check_security.py
   python3 project_doc/script/check_a11y.py
   flutter build appbundle --release
   ```
2. **Verify CI:** Push branch / open PR against `main` so [ci.yml](../../.github/workflows/ci.yml) runs `flutter analyze`, `flutter test --coverage`, `check_security.py`, `check_a11y.py`, and `flutter build apk --release`.
3. **Android Play Console Release:**
   - Bump `version` in [pubspec.yaml](../../pubspec.yaml) (`MAJOR.MINOR.PATCH+BUILD`).
   - Verify `build/app/outputs/bundle/release/app-release.aab` is signed with the `CN=Invoicify` upload key (not `Android Debug`).
   - Upload to Google Play Console (note: `fastlane` is not installed in the current environment).
4. **Post-Deploy Verification:** Smoke-test auth login, invoice creation, PDF preview/QR generation, UPI/WhatsApp share intents, and payment recording on an Android device against Supabase.

---

## 7. Maintenance Workflow

1. **Dependency Auditing (Monthly / Pre-Release):**
   ```bash
   flutter pub outdated --no-transitive
   ```
   Review major updates (`flutter_bloc`, `equatable`, `flutter_screenutil`, `supabase_flutter`, `flutter_secure_storage`, `fl_chart`, `share_plus`) before upgrading `pubspec.yaml`.
2. **Security & Credential Hygiene:**
   - Run `python3 project_doc/script/check_security.py --strict-remotes`.
   - **Immediate Action Item:** Rotate the GitHub PAT currently embedded in `.git/config` remote `origin` and reconfigure `origin` using SSH or macOS `git-credential-osxkeychain`.
   - Audit Supabase RLS policies whenever new tables or columns are added.
3. **Technical Debt Sync:** Track resolved quirks in [MEMORY.md](MEMORY.md#5-verified-technical-debt--known-codebase-quirks).
