import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../AppData/remote/supabase_config.dart';
import 'image_compressor_service.dart';

class SupabaseStorageService {
  static final SupabaseStorageService _instance = SupabaseStorageService._internal();
  factory SupabaseStorageService() => _instance;
  SupabaseStorageService._internal();

  static const String bucketName = 'business-assets';

  SupabaseClient? get _supabase => SupabaseConfig.client;

  Future<String> uploadLogo(Uint8List rawBytes) async {
    final compressed = ImageCompressorService.compressImage(
      rawBytes,
      preserveTransparency: false,
      maxDimension: 1024,
    );

    debugPrint('Logo compressed from ${rawBytes.lengthInBytes} B to ${compressed.formattedSize}');

    final sb = _supabase;
    final user = sb?.auth.currentUser;

    if (sb == null || user == null) {
      final base64Str = base64Encode(compressed.bytes);
      return 'data:${compressed.mimeType};base64,$base64Str';
    }

    try {
      final userFolder = 'users/${user.id}';
      final fileName = 'logo.${compressed.formatExtension}';
      final storagePath = '$userFolder/$fileName';

      try {
        final existingFiles = await sb.storage.from(bucketName).list(path: userFolder);
        final oldLogos =
            existingFiles.where((f) => f.name.startsWith('logo')).map((f) => '$userFolder/${f.name}').toList();
        if (oldLogos.isNotEmpty) {
          await sb.storage.from(bucketName).remove(oldLogos);
        }
      } catch (listErr) {
        debugPrint('Notice deleting previous logo file: $listErr');
      }

      await sb.storage.from(bucketName).uploadBinary(
            storagePath,
            compressed.bytes,
            fileOptions: FileOptions(contentType: compressed.mimeType, upsert: true),
          );

      final basePublicUrl = sb.storage.from(bucketName).getPublicUrl(storagePath);
      return '$basePublicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      debugPrint('Supabase logo upload error: $e');
      final base64Str = base64Encode(compressed.bytes);
      return 'data:${compressed.mimeType};base64,$base64Str';
    }
  }

  Future<String> uploadSignature(Uint8List rawBytes) async {
    final compressed = ImageCompressorService.compressImage(
      rawBytes,
      preserveTransparency: true,
      maxDimension: 800,
    );

    debugPrint('Signature compressed from ${rawBytes.lengthInBytes} B to ${compressed.formattedSize}');

    final sb = _supabase;
    final user = sb?.auth.currentUser;

    if (sb == null || user == null) {
      final base64Str = base64Encode(compressed.bytes);
      return 'data:${compressed.mimeType};base64,$base64Str';
    }

    try {
      final userFolder = 'users/${user.id}';
      final fileName = 'signature.${compressed.formatExtension}';
      final storagePath = '$userFolder/$fileName';

      try {
        final existingFiles = await sb.storage.from(bucketName).list(path: userFolder);
        final oldSignatures =
            existingFiles.where((f) => f.name.startsWith('signature')).map((f) => '$userFolder/${f.name}').toList();
        if (oldSignatures.isNotEmpty) {
          await sb.storage.from(bucketName).remove(oldSignatures);
        }
      } catch (listErr) {
        debugPrint('Notice deleting previous signature file: $listErr');
      }

      await sb.storage.from(bucketName).uploadBinary(
            storagePath,
            compressed.bytes,
            fileOptions: FileOptions(contentType: compressed.mimeType, upsert: true),
          );

      final basePublicUrl = sb.storage.from(bucketName).getPublicUrl(storagePath);
      return '$basePublicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      debugPrint('Supabase signature upload error: $e');
      final base64Str = base64Encode(compressed.bytes);
      return 'data:${compressed.mimeType};base64,$base64Str';
    }
  }

  Future<void> deleteLogo() async {
    final sb = _supabase;
    final user = sb?.auth.currentUser;
    if (sb == null || user == null) return;

    try {
      final userFolder = 'users/${user.id}';
      final files = await sb.storage.from(bucketName).list(path: userFolder);
      final logoFiles = files.where((f) => f.name.startsWith('logo')).map((f) => '$userFolder/${f.name}').toList();
      if (logoFiles.isNotEmpty) {
        await sb.storage.from(bucketName).remove(logoFiles);
      }
    } catch (e) {
      debugPrint('Error deleting logo from storage: $e');
    }
  }

  Future<void> deleteSignature() async {
    final sb = _supabase;
    final user = sb?.auth.currentUser;
    if (sb == null || user == null) return;

    try {
      final userFolder = 'users/${user.id}';
      final files = await sb.storage.from(bucketName).list(path: userFolder);
      final sigFiles =
          files.where((f) => f.name.startsWith('signature')).map((f) => '$userFolder/${f.name}').toList();
      if (sigFiles.isNotEmpty) {
        await sb.storage.from(bucketName).remove(sigFiles);
      }
    } catch (e) {
      debugPrint('Error deleting signature from storage: $e');
    }
  }
}

final SupabaseStorageService supabaseStorageService = SupabaseStorageService();
