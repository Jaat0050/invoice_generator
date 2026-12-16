import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../local/constants.dart';
import '../../local/secure_storage_service.dart';
import '../../local/shared_pref_helper.dart';
import '../../remote/supabase_config.dart';
import '../model/user_data_model.dart';

class GetUserData {
  static final GetUserData _instance = GetUserData._internal();
  factory GetUserData() => _instance;
  GetUserData._internal();

  final SecureStorageService _secureStorage = SecureStorageService();

  BusinessModel _activeBusiness = const BusinessModel(
    id: 1,
    name: 'My Business',
    state: 'Maharashtra',
    stateCode: '27',
    invoicePrefix: 'INV-',
    nextInvoiceNumber: 1001,
    currency: 'INR',
  );

  BusinessModel get cachedBusiness => _activeBusiness;

  SupabaseClient? get _supabase => SupabaseConfig.client;

  void _syncBusinessToConstant(BusinessModel b, User? user) {
    _activeBusiness = b;
    constant.activeBusinessId = b.id;
    constant.businessName = b.name;
    constant.businessState = b.state;
    constant.businessStateCode = b.stateCode ?? '27';
    if (user != null) {
      constant.userId = user.id;
      constant.userEmail = user.email ?? b.email ?? '';
      constant.userName = (user.userMetadata?['name'] as String?) ?? user.email?.split('@').first ?? 'Owner';
      constant.userPhone = (user.userMetadata?['phone'] as String?) ?? b.phone ?? '';
      constant.isLoggedIn = true;
      SharedPreferencesHelper.setUserId(id: user.id);
      SharedPreferencesHelper.setUserEmail(email: constant.userEmail);
      SharedPreferencesHelper.setUserName(name: constant.userName);
      SharedPreferencesHelper.setIsLoggedIn(loggedIn: true);
    }
  }

  Future<BusinessModel> getActiveBusiness() async {
    final sb = _supabase;
    final currentUser = sb?.auth.currentUser;

    // 1. Hydrate from local cache first so logo/signature survive offline
    try {
      final cachedJson = await SharedPreferencesHelper.getBusinessProfileJson(userId: currentUser?.id);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final decoded = jsonDecode(cachedJson);
        if (decoded is Map<String, dynamic>) {
          _activeBusiness = BusinessModel.fromJson(decoded);
          _syncBusinessToConstant(_activeBusiness, currentUser);
        }
      }
    } catch (_) {}

    if (sb != null && currentUser != null) {
      try {
        final res = await sb.from('businesses').select().eq('user_id', currentUser.id).maybeSingle();
        if (res != null) {
          final remoteBusiness = BusinessModel.fromJson(res);

          if (remoteBusiness.isDeleted) {
            await logout();
            throw Exception('This account has been deleted. Please contact support.');
          }
          if (!remoteBusiness.isActive) {
            await logout();
            throw Exception('This account is deactivated. Please contact support.');
          }

          _activeBusiness = remoteBusiness.copyWith(
            logoUrl: (remoteBusiness.logoUrl != null && remoteBusiness.logoUrl!.trim().isNotEmpty)
                ? remoteBusiness.logoUrl
                : _activeBusiness.logoUrl,
            signatureUrl: (remoteBusiness.signatureUrl != null && remoteBusiness.signatureUrl!.trim().isNotEmpty)
                ? remoteBusiness.signatureUrl
                : _activeBusiness.signatureUrl,
          );
          _syncBusinessToConstant(_activeBusiness, currentUser);
          await SharedPreferencesHelper.saveBusinessProfileJson(
            jsonEncode(_activeBusiness.toJson()),
            userId: currentUser.id,
          );
          return _activeBusiness;
        } else {
          final meta = currentUser.userMetadata ?? {};
          final inserted = await sb.from('businesses').upsert({
            'user_id': currentUser.id,
            'name': (meta['business_name'] as String?) ?? 'My Business',
            'email': currentUser.email,
            'phone': (meta['phone'] as String?) ?? '',
            'state': (meta['state'] as String?) ?? 'Maharashtra',
            'state_code': (meta['state_code'] as String?) ?? '27',
            'is_active': true,
            'is_deleted': false,
            'invoice_prefix': 'INV-',
            'next_invoice_number': 1001,
            'currency': 'INR',
          }, onConflict: 'user_id').select().maybeSingle();

          if (inserted != null) {
            final created = BusinessModel.fromJson(inserted);
            _activeBusiness = created.copyWith(
              logoUrl: created.logoUrl ?? _activeBusiness.logoUrl,
              signatureUrl: created.signatureUrl ?? _activeBusiness.signatureUrl,
            );
            _syncBusinessToConstant(_activeBusiness, currentUser);
            await SharedPreferencesHelper.saveBusinessProfileJson(
              jsonEncode(_activeBusiness.toJson()),
              userId: currentUser.id,
            );
            return _activeBusiness;
          }
        }
      } catch (e) {
        debugPrint('Error fetching business from Supabase: $e');
        if (e.toString().contains('deleted') || e.toString().contains('deactivated')) {
          rethrow;
        }
      }
    }

    return _activeBusiness;
  }

  Future<BusinessModel> updateBusiness(BusinessModel updated) async {
    _activeBusiness = updated;
    final sb = _supabase;
    final currentUser = sb?.auth.currentUser;
    _syncBusinessToConstant(updated, currentUser);
    constant.isBusinessChanged = true;
    constant.isHomeChanged = true;

    try {
      await SharedPreferencesHelper.saveBusinessProfileJson(
        jsonEncode(updated.toJson()),
        userId: currentUser?.id,
      );
    } catch (_) {}

    if (sb != null && currentUser != null) {
      final payload = updated.toJson()
        ..remove('id')
        ..['updated_at'] = DateTime.now().toIso8601String();

      try {
        final res = await sb
            .from('businesses')
            .upsert({'user_id': currentUser.id, ...payload}, onConflict: 'user_id')
            .select()
            .maybeSingle();

        if (res != null) {
          final fromDb = BusinessModel.fromJson(res);
          _activeBusiness = fromDb.copyWith(
            logoUrl: fromDb.logoUrl ?? updated.logoUrl,
            signatureUrl: fromDb.signatureUrl ?? updated.signatureUrl,
          );
          _syncBusinessToConstant(_activeBusiness, currentUser);
          await SharedPreferencesHelper.saveBusinessProfileJson(
            jsonEncode(_activeBusiness.toJson()),
            userId: currentUser.id,
          );
        }
      } catch (e) {
        debugPrint('Error updating business in Supabase: $e');
        try {
          final fallbackMap = Map<String, dynamic>.from(payload)
            ..remove('logo_url')
            ..remove('signature_url');
          await sb.from('businesses').upsert({'user_id': currentUser.id, ...fallbackMap}, onConflict: 'user_id');
        } catch (fallbackErr) {
          debugPrint('Fallback business update failed: $fallbackErr');
        }
      }
    }

    return _activeBusiness;
  }

  Future<void> logout() async {
    final sb = _supabase;
    if (sb != null) {
      try {
        await sb.auth.signOut();
      } catch (_) {}
    }
    await _secureStorage.clearAll();
    constant.resetSession();
  }
}

final GetUserData getUserData = GetUserData();
