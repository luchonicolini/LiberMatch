import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../domain/entities/report_reason.dart';

final supabaseSafetyRepositoryProvider = Provider<SupabaseSafetyRepository?>((
  ref,
) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasSupabaseConfig) return null;
  return SupabaseSafetyRepository(client: Supabase.instance.client);
});

/// Server-authoritative blocking and anti-brigading report submission.
class SupabaseSafetyRepository {
  SupabaseSafetyRepository({required this._client});

  final SupabaseClient _client;

  Future<void> blockUser(String targetUserId) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;

    await _client.from('blocks').upsert({
      'blocker_id': uid,
      'blocked_id': targetUserId,
    });
  }

  Future<void> submitReport({
    required String targetUserId,
    required ReportReason reason,
    String details = '',
    bool alsoBlock = true,
  }) async {
    await _client.rpc(
      'submit_report',
      params: {
        'p_target_id': targetUserId,
        'p_reason': reason.id,
        'p_details': details.trim(),
        'p_also_block': alsoBlock,
      },
    );
  }
}
