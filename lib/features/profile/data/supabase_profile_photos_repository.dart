import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/configuration/app_config_provider.dart';

/// Remote photo metadata returned by the `profile-photos` Edge Function.
class SignedProfilePhoto {
  const SignedProfilePhoto({
    required this.id,
    required this.position,
    required this.moderationStatus,
    this.signedUrl,
  });

  final String id;
  final int position;
  final String moderationStatus;
  final String? signedUrl;

  factory SignedProfilePhoto.fromJson(Map<String, dynamic> json) {
    return SignedProfilePhoto(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      moderationStatus:
          (json['moderationStatus'] as String?) ?? 'pending_review',
      signedUrl: json['signedUrl'] as String?,
    );
  }
}

/// Picked gallery image bytes ready for local preview and server upload.
class PickedGalleryPhoto {
  const PickedGalleryPhoto({required this.bytes, this.mimeType});

  final Uint8List bytes;
  final String? mimeType;
}

abstract interface class ProfilePhotosRepository {
  Future<PickedGalleryPhoto?> pickPhotoFromGallery();

  Future<SignedProfilePhoto> uploadPhoto({
    required int position,
    required Uint8List bytes,
  });

  Future<void> deletePhoto(String photoId);

  Future<List<SignedProfilePhoto>> fetchOwnSignedPhotos();

  Future<Map<String, List<SignedProfilePhoto>>> fetchSignedPhotosForUsers(
    List<String> userIds,
  );
}

final profilePhotosRepositoryProvider = Provider<ProfilePhotosRepository?>((
  ref,
) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasSupabaseConfig) return null;
  return SupabaseProfilePhotosRepository(client: Supabase.instance.client);
});

/// Handles private photo picking, server-side EXIF-stripped uploads, deletion,
/// and short-lived signed URL generation via the `profile-photos` Edge Function.
class SupabaseProfilePhotosRepository implements ProfilePhotosRepository {
  SupabaseProfilePhotosRepository({required this._client, ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static const int maxFileBytes = 5 * 1024 * 1024;

  final SupabaseClient _client;
  final ImagePicker _picker;

  @override
  Future<PickedGalleryPhoto?> pickPhotoFromGallery() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 2000,
      imageQuality: 88,
    );
    if (xFile == null) return null;

    final bytes = await xFile.readAsBytes();
    if (bytes.isEmpty) return null;
    if (bytes.length > maxFileBytes) {
      throw StateError('La foto supera el límite máximo de 5 MB.');
    }

    return PickedGalleryPhoto(bytes: bytes, mimeType: xFile.mimeType);
  }

  @override
  Future<SignedProfilePhoto> uploadPhoto({
    required int position,
    required Uint8List bytes,
  }) async {
    if (bytes.length > maxFileBytes) {
      throw StateError('La foto supera el límite máximo de 5 MB.');
    }

    final response = await _client.functions.invoke(
      'profile-photos',
      body: {
        'action': 'upload',
        'position': position,
        'base64Data': base64Encode(bytes),
      },
    );

    final data = _asMap(response.data);
    if (response.status >= 400 || data['photo'] == null) {
      final errMsg =
          (data['error'] as String?) ?? 'No pudimos subir la foto al servidor.';
      throw StateError(errMsg);
    }

    return SignedProfilePhoto.fromJson(
      Map<String, dynamic>.from(data['photo'] as Map),
    );
  }

  @override
  Future<void> deletePhoto(String photoId) async {
    final response = await _client.functions.invoke(
      'profile-photos',
      body: {'action': 'delete', 'photoId': photoId},
    );

    if (response.status >= 400) {
      final data = _asMap(response.data);
      final errMsg =
          (data['error'] as String?) ?? 'No pudimos eliminar la foto.';
      throw StateError(errMsg);
    }
  }

  @override
  Future<List<SignedProfilePhoto>> fetchOwnSignedPhotos() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];
    final byUser = await fetchSignedPhotosForUsers([uid]);
    return byUser[uid] ?? const [];
  }

  @override
  Future<Map<String, List<SignedProfilePhoto>>> fetchSignedPhotosForUsers(
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) return const {};

    final response = await _client.functions.invoke(
      'profile-photos',
      body: {'action': 'signed_urls', 'userIds': userIds},
    );

    final data = _asMap(response.data);
    if (response.status >= 400) {
      return const {};
    }

    final rawByUser = data['photosByUser'];
    if (rawByUser is! Map) return const {};

    final result = <String, List<SignedProfilePhoto>>{};
    for (final entry in rawByUser.entries) {
      final uid = entry.key.toString();
      final rawList = entry.value;
      if (rawList is! List) continue;
      final photos = rawList
          .whereType<Map>()
          .map((m) => SignedProfilePhoto.fromJson(Map<String, dynamic>.from(m)))
          .toList();
      if (photos.isNotEmpty) {
        result[uid] = photos;
      }
    }

    return result;
  }

  static Map<String, dynamic> _asMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return const {};
  }
}
