# DECISIONS.md — Architecture Decision Records (ADRs)

This file records key architectural, domain, and tooling decisions made for **Invoicify** (Android Flutter + Supabase app), along with rationale and trade-offs.

---

## ADR-001: Module-Based BLoC Clean Architecture (`AppData`, `AppFunctions`, `AppServices`, `AppWidgets`, `Modules`)
- **Status:** Accepted (2026-12-16; supersedes Riverpod 3 + GoRouter)
- **Context:** Invoicify spans 10 domain modules across Android phones and tablets and needed standardized event-driven state management, global navigation helpers, and shared UI/data primitives matching `new_changes/new_architecture.md`.
- **Decision:** Reorganize `lib/` into `AppData/`, `AppFunctions/`, `AppServices/`, `AppWidgets/`, and `Modules/<Feature>/{bloc,data/{model,repo},view}` using `flutter_bloc` (`^9.1.0`), `equatable` (`^2.0.7`), `flutter_screenutil` (`^5.9.3`), without `part` / `part of` directives. Screens accept optional repository parameters for clean widget test injection.
- **Alternatives Considered:** Keeping `flutter_riverpod` + `go_router`.
- **Consequences:** Uniform event/state lifecycles, zero `part`/`part of` coupling, direct Navigator 1.0 transitions via `appNavigationMethods` + `NavigationService().navigatorKey`, and `BottomNavScreen` lazy `IndexedStack` tabs driven by `constant` dirty flags.

## ADR-002: Direct Supabase BaaS (PostgreSQL + RLS + Storage) Over Custom REST API
- **Status:** Accepted (Active; legacy `ApiClient` retained as unused scaffold)
- **Context:** `lib/core/network/api_client.dart` and `api_endpoints.dart` were scaffolded for a custom REST backend (`api.invoicesaas.example.com`), while the operational app uses Supabase Auth, PostgREST, and Storage.
- **Decision:** Standardize all production CRUD and authentication flows on `Supabase.instance.client` protected by PostgreSQL Row Level Security (`auth.uid() = user_id`), while retaining `Dio` for remote image fetching inside `PdfInvoiceGenerator`.
- **Alternatives Considered:** Building and hosting a separate REST microservice (unnecessary operational overhead for an SME SaaS MVP).
- **Consequences:** Fast iteration and automatic JWT refresh via `supabase_flutter`. `ApiClient` / `ApiEndpoints` remain unused scaffolding unless a custom backend is introduced later.

## ADR-003: Pure-Dart Client-Side Image Compression ($\le 200\text{ KB}$) & Single-File Storage Lifecycle
- **Status:** Accepted (Active)
- **Context:** Business logos and authorized signatures are uploaded from Android gallery/camera or drawn on canvas and embedded into PDFs. Uncompressed uploads bloat Supabase Storage and slow down PDF rendering.
- **Decision:** Compress all images client-side using the pure-Dart `image` package (`ImageCompressorService`) to strictly $\le 200\text{ KB}$ (JPEG for logos $\le 1024\text{ px}$, transparent PNG for signatures $\le 800\text{ px}$), delete all prior `logo*` / `signature*` objects in `users/{user_id}/` before uploading (`SupabaseStorageService`), append `?t={timestamp}` for cache busting, and fall back to Base64 data URIs when offline.
- **Alternatives Considered:** Native Android-only bitmap compression or multi-version asset history (unbounded storage growth).
- **Consequences:** Zero native codec maintenance and bounded storage footprint per user.

## ADR-004: Centralized Indian GST & Non-GST Calculation Engine (`GstCalculator`)
- **Status:** Accepted (Active)
- **Context:** Indian invoicing requires Intra-State (`CGST + SGST`) vs. Inter-State (`IGST`) tax splitting, Place of Supply handling (including `None / Not Applicable`), Non-GST / Bill of Supply `0%` enforcement, auto round-off, and Indian numbering/words.
- **Decision:** Centralize all line-item and invoice total math in pure static methods (`GstCalculator.calculateLineItem`, `calculateInvoiceTotals`, `determineSupplyType`), currency formatting in `CurrencyFormatter`, and word conversion in `NumberToWords`.
- **Alternatives Considered:** Computing taxes inline inside `CreateInvoiceWizardScreen` widgets (error-prone and untestable).
- **Consequences:** 100% unit-testable financial accuracy without widget pumping; UI widgets must never duplicate tax math.

## ADR-005: Vector A4 PDF Generation (`pdf` + `printing`) with UPI QR & Font Fallback
- **Status:** Accepted (Active)
- **Context:** Invoices must print crisply on A4 paper, display dynamic NPCI-compatible `upi://pay` QR codes, embed company logos/signatures from HTTP URLs, local files, or Base64 data URIs, and work offline on Android.
- **Decision:** Render PDFs client-side via `pdf` (`pw.MultiPage`) and `printing` (`PdfPreview`), resolving `Roboto` via `PdfGoogleFonts` with automatic fallback to built-in `Helvetica` when offline.
- **Alternatives Considered:** Server-side HTML-to-PDF rendering (requires network round-trip and backend compute).
- **Consequences:** Instant offline preview and Android sharing. Note: built-in `Helvetica` lacks `₹` Unicode glyph support, so PDF labels intentionally format numeric values with `Rs.` while UI screens use `₹`.

## ADR-006: Imperative Navigation (`NavigationService` + `appNavigationMethods`) & `BottomNavScreen` `IndexedStack`
- **Status:** Accepted (2026-12-16; supersedes GoRouter `StatefulShellRoute`)
- **Context:** Authenticated tabs (`Home`, `Invoices`, `Clients`, `More`) need lazy initialization, preserved scroll state, and cross-tab dirty-flag refreshes without complex declarative router boilerplate.
- **Decision:** Bootstrap `SplashScreen` from `main.dart` inside `ScreenUtilInit`, navigate using `appNavigationMethods` (`FadeTransition`) and `NavigationService().navigatorKey` (for global token expiry dialogs), and host main tabs in `BottomNavScreen` with `ValueNotifier` refresh triggers tied to `constant` dirty flags.
- **Alternatives Considered:** Keeping `GoRouter` (`StatefulShellRoute.indexedStack`).
- **Consequences:** Simpler route transitions, explicit auth resolution at `SplashScreen` and repository `_assertAuthenticated` checks, and direct modal/bottom-sheet result passing.

## ADR-007: Lean Android Native Tooling + Organized `project_doc/` (`docs/`, `reference/`, `script/`)
- **Status:** Accepted (2026-12-16)
- **Context:** Standard Flutter CLI commands (`flutter analyze`, `dart format`, `flutter test`, `flutter build apk/appbundle`) already cover linting, formatting, tests, and Android builds without bash wrappers, whereas external security/a11y CLIs (`trivy`, `gitleaks`, `semgrep`) are absent in this environment.
- **Decision:**
  1. Scope all docs, references, scripts, tests, and CI strictly to the **Android Flutter + Supabase** stack under `project_doc/`:
     - `project_doc/docs/`: `GEMINI.md`, `AGENTS.md`, `MEMORY.md`, `DECISIONS.md`, `WORKFLOWS.md`.
     - `project_doc/reference/`: `indian-gst-and-upi-rules.md`, `supabase-rls-and-storage.md`, `android-release-and-signing.md`, `README.md`.
     - `project_doc/script/`: `check_security.py`, `check_a11y.py`.
  2. Enforce `strict-raw-types: true` and safety lints in `../../analysis_options.yaml`, Android accessibility tests in `../../test/accessibility_test.dart`, and Android CI in `../../.github/workflows/ci.yml`.
- **Alternatives Considered:** Keeping multi-platform (iOS/Web) docs/CI steps and redundant shell wrappers.
- **Consequences:** Clean repository focused exclusively on Android Flutter + Supabase delivery.
