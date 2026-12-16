# MEMORY.md — Project Knowledge Base, Verified Environment & Technical Context

> **Last Verified:** 2026-12-16  
> **Repository:** `/Users/mukund/Documents/Freelance/invoice_generator`  
> **Target App:** Android-only Flutter + Supabase App  
> **Git HEAD:** `fafb7c6` (`main`)

This file retains verified facts about the runtime environment, codebase structure, active architecture, and known technical debt so agents never guess or re-discover baseline context.

---

## 1. Project Identity & Domain Rules

- **App Name:** Invoicify (`invoice_generator`, version `1.0.1+1` in [pubspec.yaml](../../pubspec.yaml)).
- **Android ID / Namespace:** `com.invoicify.app` (`minSdk: 24`, `compileSdk: 36`, `targetSdk: 36`, `ndkVersion: 27.0.12077973`, Java 11 + core library desugaring).
- **Domain:** Indian GST & Non-GST invoicing SaaS (CGST+SGST intra-state vs. IGST inter-state, HSN/SAC codes, Indian numbering `₹1,25,000.00`, Indian Rupee words, A4 vector PDFs, dynamic `upi://pay` QR codes, customer ledgers, payment receipts, CSV/text reporting).
- **Mandatory Business Rules:**
  - Authorized signature is mandatory before finalizing an invoice in `CreateInvoiceWizardScreen._submitInvoice`.
  - Logos ($\le 200\text{ KB}$ JPEG) and signatures ($\le 200\text{ KB}$ PNG) follow a strict **1-file-per-user-per-type** lifecycle in Supabase Storage bucket `business-assets` (`users/{user_id}/logo.jpg`, `users/{user_id}/signature.png`).
  - Deactivated (`is_active == false`) or deleted (`is_deleted == true`) accounts must be signed out immediately on `login()` and `getActiveBusiness()`.

---

## 2. Verified Environment & Tool Inventory

### 2.1 Available & Verified Tools
| Category | Tool / Resource | Verified Version / Path | Notes |
| :--- | :--- | :--- | :--- |
| **Flutter SDK** | `flutter` | `3.29.1-0.0.pre.1` (stable, rev `1e05f824cc`) | Installed at `/Users/mukund/development/flutter/bin/flutter`; **requires `BypassSandbox: true`** in sandboxed agent shells |
| **Dart SDK** | `dart` | `3.7.0` (`macos_arm64`) | Bundled with Flutter; `flutter analyze` & `dart format` verified |
| **Version Control** | `git` | `2.54.0` (Apple Git-157) | Remote `origin` points to `github.com/Jaat0050/invoice_generator.git` |
| **Java / Android Signing** | `java`, `keytool` | Java `21.0.1` LTS | Local `android/key.properties` & `android/app/upload-keystore.jks` present (untracked via `android/.gitignore`) |
| **Scripting / JSON** | `python3`, `jq` | Python `3.14.6`, jq `1.7.1` | `python3` runs `project_doc/script/check_security.py` and `project_doc/script/check_a11y.py` |

### 2.2 Verified Unavailable / Absent Tools (Do Not Assume Present)
- **Missing CLIs in PATH:** `gh`, `supabase`, `fastlane`, `trivy`, `gitleaks`, `semgrep`, `pre-commit`, `rg`, `android`.

---

## 3. Locked Package Versions (`pubspec.lock`)

| Package | Locked Version | Purpose |
| :--- | :--- | :--- |
| `flutter_bloc` | `9.1.2` | Event-driven BLoC state management across all 10 modules |
| `equatable` | `2.1.0` | Value equality for BLoC events, states, and config models |
| `flutter_screenutil` | `5.9.3` | Responsive phone/tablet adaptation |
| `fluttertoast` / `flutter_spinkit` | `8.2.14` / `5.2.2` | Status toasts and loading indicators |
| `cached_network_image` / `shimmer` | `3.4.1` / `3.0.0` | Cached network imagery and loading skeletons |
| `validator_regex` | `1.1.1` | Regex validation backing email checks |
| `supabase_flutter` | `2.15.4` | Auth, PostgREST PostgreSQL queries, RLS, Storage |
| `dio` / `pretty_dio_logger` | `5.11.1` / `1.4.0` | `ApiClient` scaffold + image byte fetching in `PdfInvoiceGenerator` |
| `pdf` / `printing` | `3.11.3` / `5.14.3` | A4 vector PDF generation, `PdfPreview`, Android print/share |
| `image` / `image_picker` | `4.5.4` / `1.2.1` | Pure-Dart image compression ($\le 200\text{ KB}$) & Android gallery/camera picking |
| `flutter_secure_storage` | `10.3.2` | Encrypted token storage in Android Keystore (`10.3.4` minor update available) |
| `shared_preferences` | `2.5.3` | Per-user offline business profile cache & active business ID |
| `fl_chart` | `0.70.2` | Dashboard & Reports bar charts |
| `google_fonts` | `6.3.2` | Inter & Outfit UI fonts (Roboto with Helvetica fallback in PDFs) |
| `share_plus` / `url_launcher` | `11.1.0` / `6.3.2` | WhatsApp (`wa.me`), `mailto:`, Android share sheets & UPI intents |
| `intl` / `uuid` / `path_provider` / `flutter_svg` | `0.20.2` / `4.6.0` / `2.1.5` / `2.2.2` | Formatting, IDs, paths, SVG support |
| `flutter_lints` | `5.0.0` | Base analyzer ruleset |

---

## 4. Codebase Topology & BLoC Map

- **Bootstrap & Navigation:** `lib/main.dart` (`runZonedGuarded`, `SharedPreferencesHelper.init()`, `Supabase.initialize`, `ScreenUtilInit`, `NavigationService().navigatorKey`, `SplashScreen`), `lib/AppFunctions/app_navigation_methods.dart` (`appNavigationMethods` fade `PageRouteBuilder`), `lib/Modules/BottomNav/bottom_nav.dart` (`BottomNavScreen` 4-tab `IndexedStack` + center FAB -> `CreateInvoiceWizardScreen`).
- **AppData / Services / Functions / Widgets:** `lib/AppData/local/` (`Constant constant`, `SharedPreferencesHelper`, `SecureStorageService`), `lib/AppData/remote/` (`SupabaseConfig`, `UrlControllers`, `ApiValue`), `lib/AppData/userData/` (`UserDataModel`, `BusinessModel`, `GetUserData`), `lib/AppFunctions/` (`GstCalculator`, `CurrencyFormatter`, `DateFormatter`, `NumberToWords`, `Validators`, `ImageCompressorService`, `SupabaseStorageService`), `lib/AppWidgets/` (`AppButton`, `AppTextField`, `KPICard`, `StatusBadge`, `SignaturePadDialog`, `ImageUploadCard`, `CustomShimmerWidget`, dialogs).
- **Modules:**
  - `Modules/Auth/`: `SplashScreen`, `LoginBloc`, `RegisterBloc`, `ForgotPasswordBloc`, `OnboardingBloc`.
  - `Modules/Dashboard/`: `DashboardBloc` + `DashboardRepository` + `DashboardScreen`.
  - `Modules/Invoices/`: `InvoiceListBloc`, `InvoiceDetailBloc`, `CreateInvoiceBloc`, `InvoicePreviewBloc`, `InvoiceRepository`, `PdfInvoiceGenerator`.
  - `Modules/Customers/`: `CustomerListBloc`, `CustomerDetailBloc`, `CustomerFormBloc`, `CustomerRepository`.
  - `Modules/Items/`, `Payments/`, `Reports/`, `Templates/`, `Settings/`: `ItemBloc`, `PaymentBloc`, `ReportsBloc`, `TemplateBloc`, `SettingsBloc`.

---

## 5. Verified Technical Debt & Known Codebase Quirks

Audit findings verified directly in source files:

1. **Security / Git Hygiene (High):** `git remote -v` for `origin` currently embeds a GitHub Personal Access Token directly in `.git/config`. Rotate the token and migrate `origin` to SSH or `osxkeychain`.
2. **PDF Template Layouts & Terms Not Differentiated:** `TemplateConfigModel.templateId` (`classic`, `modern`, `gst_detailed`, `minimal`) and `config.showTerms` are stored in state, but `PdfInvoiceGenerator` renders one fixed layout and always outputs hardcoded terms.
3. **Reports Date Filter & Chart Data:** `ReportsRepository.getReport(filter)` and `exportReportCsv(filter)` fetch all invoices without filtering by `filter.startDate` / `filter.endDate`. Both `revenueChartData` and `salesTrend` currently compute synthetic `May`–`Sep` bars (`totalSales * 0.15..1.0`), and `BarChartData` hardcodes `maxY: 1000000`.
4. **App Settings & Payment Date Persistence (Resolved in Migration):** `SettingsRepository` now persists `AppSettingsState` to `SharedPreferencesHelper`, and `InvoiceRepository.recordPayment` persists the selected `paymentDate`.
5. **Password Reset OTP Verification:** `ForgotPasswordRepository` calls `sb.auth.updateUser` directly without verifying an OTP token via `sb.auth.verifyOTP(...)` first.
6. **Catalog Item Defaults & Customer Pre-Selection:** `ItemModel.defaultDiscount` / `isTaxInclusive` are stored in DB but not applied in `CreateInvoiceWizardScreen`.
7. **Legacy Formatting Backlog:** Run `dart format` periodically to keep formatting aligned (`page_width: 120`).
8. **Accessibility Gate:** `python3 project_doc/script/check_a11y.py` reports 0 missing `IconButton` tooltips (28 audited) and 0 missing `Image` `semanticLabel`s (3 audited).
