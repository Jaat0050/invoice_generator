# AGENTS.md — Engineering Standards, Agent Roster & Governance Rules

> **Project:** Invoicify (`invoice_generator`) — Android App (Flutter + Supabase)  
> **Primary Knowledge Base:** [GEMINI.md](GEMINI.md)  
> **Verified Baseline:** Flutter `3.29.1` (stable) | Dart `3.7.0` | Android (`minSdk 24`, `targetSdk 36`) | Supabase (`supabase_flutter 2.15.4`) | `flutter_bloc 9.1.2` | `equatable 2.1.0` | `flutter_screenutil 5.9.3`

All AI agents and human contributors working in this repository **must** follow the rules, engineering standards, and coordination protocols defined below.

---

## 1. Mandatory Operational Directives

1. **Read Before Acting:** Read [GEMINI.md](GEMINI.md) and [MEMORY.md](MEMORY.md) before starting any non-trivial task so Android, Supabase, GST math, and asset-quota rules are respected.
2. **Update Living Docs After Changes:** Whenever code, schemas, dependencies, workflows, or architectural choices change:
   - Log the task in [GEMINI.md](GEMINI.md) Section 12.
   - Update [MEMORY.md](MEMORY.md) if routes, providers, tables, or known quirks changed.
   - Add an ADR to [DECISIONS.md](DECISIONS.md) for non-trivial architectural or library decisions.
3. **Keep Docs, References & Scripts Organized in `project_doc/`:** Project docs live in `project_doc/docs/`, domain/Android/Supabase references in `project_doc/reference/`, and audit scripts in `project_doc/script/`.
4. **Never Fabricate Availability:** Only reference or invoke tools or tests that have been verified in the current environment (see [MEMORY.md](MEMORY.md#2-verified-environment--tool-inventory)).
5. **Never Bypass Controls or Commit Secrets:** Never commit `.jks`, `.keystore`, `key.properties`, `.env`, `service_role` keys, or personal access tokens (PATs). Always run `python3 project_doc/script/check_security.py` before considering work complete.

---

## 2. Agent Roster & SDLC Coordination

Only agents relevant to this **Android Flutter + Supabase** project are active here:

| Agent ID / Name | SDLC Role | Verified Capabilities & Scope | When to Invoke / Constraints |
| :--- | :--- | :--- | :--- |
| **`self`** (Core Implementer) | Android Flutter & Supabase Engineer | Full workspace read/write, `run_command`, Riverpod/Flutter/Supabase/Android build implementation, running tests & APK/AAB gates | Primary agent for feature delivery, bug fixes, Supabase migrations, and Android release builds |
| **`research`** | Architect & Codebase Surveyor | Read-only sandbox + web search (`search_web`) + file inspection; **no file edits** | Broad codebase surveys, official Flutter/Supabase/Android docs verification, impact analysis |
| **`image-generator`** | Visual Asset Designer | Generates/edits raster assets (`assets/images/`, Play Store graphics) | App icon iterations, empty-state/store graphics (never include unoptimized promo folders in `pubspec.yaml` bundle) |

### Coordination & Handoff Rules
- **Plan → Research → Implement → Verify:**
  1. Use **`research`** when scoping multi-module changes or verifying Flutter/Supabase/Android APIs before editing.
  2. Use **`self`** to implement features, unit/widget tests, and run `flutter analyze`, `flutter test`, and Android APK/AAB checks.
  3. Use **`image-generator`** only for static app/Play Store brand assets.
- **Single Source of Truth on Shared Files:** Only the coordinator or a designated owner edits `lib/Modules/BottomNav/bottom_nav.dart`, `lib/AppServices/navigation_service.dart`, `pubspec.yaml`, `analysis_options.yaml`, and files inside `project_doc/`.

---

## 3. Comprehensive Engineering Standards

### 3.1 Architecture & Maintainability
- **Module-First BLoC Modularity:** Keep domain code isolated inside `lib/Modules/<Feature>/{bloc,data/{model,repo},view}` without `part` / `part of` directives. Shared code belongs in `lib/AppData/`, `lib/AppFunctions/`, `lib/AppServices/`, and `lib/AppWidgets/`.
- **Immutable State & Models:** Use `const` constructors and immutable fields (`Equatable` on BLoCs/Events/States; `fromJson`/`toJson`/`copyWith` on data models). Never mutate model fields in place.
- **No Business Math in UI:** All GST tax splitting (`CGST`/`SGST`/`IGST`), discounts, round-off, and balance-due math **must** go through `GstCalculator` (`../../lib/AppFunctions/utils/gst_calculator.dart`). Currency formatting must use `CurrencyFormatter`, word conversion `NumberToWords`, and dates `DateFormatter`.
- **BLoC & Cross-Tab Refresh Conventions:** Register handlers via `on<...Event>(_on...)`, validate inputs before `buttonLoading`, clear transient flags with `Clear...Event`, and update `constant.isHomeChanged` / `isInvoicesChanged` / `isCustomersChanged` / `isBusinessChanged` after mutations so `BottomNavScreen` refreshes visible tabs.

### 3.2 Security & Reliability
- **Fail-Closed Auth & Account Health:** Every Supabase repository call must assert a non-null, non-expired session (`_assertAuthenticated`). Both `login()` and `getActiveBusiness()` must sign out and wipe `SecureStorageService` if `is_deleted == true` or `is_active == false`.
- **Row Level Security (RLS) + Explicit Filtering:** Every user-owned Supabase table (`businesses`, `customers`, `items`, `invoices`, `invoice_items`, `payments`) relies on `auth.uid() = user_id` RLS. Write/delete queries should also explicitly scope `.eq('user_id', user.id)` where applicable.
- **Secret & Signing Hygiene:** Never commit `service_role` keys, GitHub PATs, `key.properties`, or `*.jks`/`*.keystore` files. Keep `lib/AppData/remote/supabase_config.dart` limited to public URL + publishable/anon key (prefer `--dart-define` for staging/prod overrides).
- **Input Validation:** Validate user forms with `Validators` (`required`, `email`, `phone`, `gstin`, `pan`, `positiveNumber`). Always RFC-4180 escape CSV fields (`ReportsRepository._escapeCsv`).

### 3.3 Code Quality & Type Safety
- **Static Analyzer Compliance:** `flutter analyze` must pass with **0 issues** against `../../analysis_options.yaml` (`strict-raw-types: true`, `cancel_subscriptions: error`, `close_sinks: error`, `avoid_print`, `prefer_single_quotes`, `use_build_context_synchronously`, `prefer_const_declarations`, `prefer_final_fields`).
- **Formatting:** Format new or modified Dart files with `dart format` (`page_width: 120`).
- **Hardening Goal:** Avoid introducing new `dynamic` calls or untyped JSON casts; write explicit `as Map<String, dynamic>` / `as List<dynamic>` casts so the codebase stays ready for `strict-casts: true` and `strict-inference: true`.

### 3.4 Error Handling & Observability
- Catch exceptions in async UI handlers (`try-catch-finally`), guard `setState` / `BuildContext` after `await` with `if (mounted)`, and surface actionable errors via `ScaffoldMessenger.of(context).showSnackBar(...)`.
- Never use `print()` in `lib/`; use `debugPrint()` for non-sensitive diagnostics and never log JWTs, passwords, or storage secrets.

### 3.5 Accessibility Compliance (Android TalkBack / a11y)
- Meet Android Material tap target minimums (`48x48dp`).
- Every `IconButton` **must** specify a clear `tooltip`.
- Informative `Image` widgets should set `semanticLabel`, and decorative images should set `excludeFromSemantics: true`.
- Verify accessibility changes with `python3 project_doc/script/check_a11y.py` and `flutter test test/accessibility_test.dart` (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`).

### 3.6 Performance & Scalability
- Compress logos (JPEG, $\le 200\text{ KB}$, max `1024px`) and signatures (transparent PNG, $\le 200\text{ KB}$, max `800px`) via `ImageCompressorService`, and delete prior user files via `SupabaseStorageService` (1 logo + 1 signature per user).
- Use `ListView.separated` / builders for lists, `ResponsiveWrapper` for Android tablet widths, and `const` constructors where possible.
- Avoid N+1 Supabase queries; prefer relation joins (`select('*, invoice_items(*), payments(*)')`) and server-side date filtering.

### 3.7 Testing & Validation
- Add unit tests for domain math/services/BLoCs and widget tests (with optional repository constructor injection) for UI/accessibility changes.
- **Pre-Merge Gate:**
  1. `flutter analyze` → 0 issues
  2. `dart format --output=none --set-exit-if-changed <modified_dart_files>`
  3. `flutter test` → 100% pass (0 skipped/relaxed assertions)
  4. `python3 project_doc/script/check_security.py` → 0 critical findings
  5. `python3 project_doc/script/check_a11y.py` → no regressions on modified screens

### 3.8 Production Readiness (Android Play Store)
- Release builds must keep Android R8/ProGuard rules (`../../android/app/proguard-rules.pro`) intact, sign with the non-committed release keystore (`android/key.properties` + `android/app/upload-keystore.jks`), and validate `flutter build appbundle --release` / `flutter build apk --release`.
