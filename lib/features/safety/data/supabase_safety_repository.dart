import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../domain/entities/report_reason.dart';

final localBlockedProfilesProvider =
    NotifierProvider<LocalBlockedProfilesController, Map<String, String>>(
      LocalBlockedProfilesController.new,
    );

/// Tracks demo/non-UUID profiles blocked in trial/demo mode and persists them
/// locally so they survive sign-out and app restarts until unblocked or
/// account deletion.
class LocalBlockedProfilesController extends Notifier<Map<String, String>> {
  static File? _storageFile() {
    if (kIsWeb) return null;
    return File('${Directory.systemTemp.path}/libermatch_demo_blocks.json');
  }

  @override
  Map<String, String> build() {
    return _readFromDisk();
  }

  Map<String, String> _readFromDisk() {
    try {
      final file = _storageFile();
      if (file == null || !file.existsSync()) return const {};
      final raw = jsonDecode(file.readAsStringSync());
      if (raw is! Map) return const {};
      return {
        for (final entry in raw.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
      };
    } catch (_) {
      return const {};
    }
  }

  void _writeToDisk(Map<String, String> data) {
    try {
      final file = _storageFile();
      if (file == null) return;
      if (data.isEmpty) {
        if (file.existsSync()) file.deleteSync();
      } else {
        file.writeAsStringSync(jsonEncode(data), flush: true);
      }
    } catch (_) {
      // Best-effort local persistence for demo mode.
    }
  }

  void block(String id, String displayName) {
    if (SupabaseSafetyRepository.isUuid(id)) return;
    final next = {...state, id: displayName};
    state = next;
    _writeToDisk(next);
  }

  void unblock(String id) {
    if (!state.containsKey(id)) return;
    final next = Map<String, String>.from(state)..remove(id);
    state = next;
    _writeToDisk(next);
  }

  void clear() {
    state = const {};
    _writeToDisk(const {});
  }
}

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

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static bool isUuid(String id) => _uuidPattern.hasMatch(id);

  final SupabaseClient _client;

  Future<void> blockUser(String targetUserId) async {
    if (!isUuid(targetUserId)) return;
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
    if (!isUuid(targetUserId)) return;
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
