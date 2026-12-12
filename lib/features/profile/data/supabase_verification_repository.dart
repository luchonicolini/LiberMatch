import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/configuration/app_config_provider.dart';

enum VerificationStatus { unverified, pendingReview, verified }

final supabaseVerificationRepositoryProvider =
    Provider<SupabaseVerificationRepository?>((ref) {
      final config = ref.watch(appConfigProvider);
      if (!config.hasSupabaseConfig) return null;
      return SupabaseVerificationRepository(client: Supabase.instance.client);
    });

/// Handles private selfie uploads to `verification-selfies` and reads the
/// server-authoritative `is_verified` status from `public.profiles`.
class SupabaseVerificationRepository {
  SupabaseVerificationRepository({required this._client});

  final SupabaseClient _client;
  static const String _bucket = 'verification-selfies';

  Future<VerificationStatus> fetchStatus() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return VerificationStatus.unverified;

    final row = await _client
        .from('profiles')
        .select('is_verified')
        .eq('id', uid)
        .maybeSingle();
    final isVerified = (row?['is_verified'] as bool?) ?? false;
    if (isVerified) return VerificationStatus.verified;

    final files = await _client.storage.from(_bucket).list(path: uid);
    if (files.isNotEmpty) return VerificationStatus.pendingReview;

    return VerificationStatus.unverified;
  }

  Future<void> submitSelfie({
    required Uint8List bytes,
    String mimeType = 'image/jpeg',
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Debés iniciar sesión para verificar tu perfil.');
    }

    final ext = mimeType == 'image/png' ? 'png' : 'jpg';
    final path = '$uid/selfie_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage
        .from(_bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );
  }
}
