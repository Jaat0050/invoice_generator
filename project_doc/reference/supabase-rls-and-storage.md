# Supabase RLS, Storage & Client Security Reference

- **Locked Versions (`pubspec.lock`):**
  - `supabase_flutter: 2.15.4`
  - `flutter_secure_storage: 10.3.2`
  - `shared_preferences: 2.5.3`

## Official Sources
- Supabase Flutter Guide: https://supabase.com/docs/guides/getting-started/tutorials/flutter
- Supabase PostgreSQL Row Level Security (RLS): https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase Storage Access Control: https://supabase.com/docs/guides/storage/security/access-control
- `flutter_secure_storage` Package: https://pub.dev/packages/flutter_secure_storage

## Project Application Notes
- **RLS Isolation:** All tables (`businesses`, `customers`, `items`, `invoices`, `invoice_items`, `payments`) enforce `auth.uid() = user_id` (or parent invoice ownership for `invoice_items`).
- **Storage Bucket (`business-assets`):** Public bucket for PDF embedding, with per-user single-file paths `users/{user_id}/logo.jpg` and `users/{user_id}/signature.png` managed by [SupabaseStorageService](../../lib/core/services/supabase_storage_service.dart).
- **Key Hygiene:** Never embed Supabase `service_role` keys in client code; only URL + publishable/anon key belong in [supabase_config.dart](../../lib/core/config/supabase_config.dart) (or `--dart-define`).
- **Token Storage:** `FlutterSecureStorage` stores `auth_jwt_token` and `auth_refresh_token` in Android Keystore / EncryptedSharedPreferences; `SharedPreferences` caches non-secret offline business profile JSON.
