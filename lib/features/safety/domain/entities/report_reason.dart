import 'package:flutter/foundation.dart';

/// Confidential moderation categories for reporting a profile or chat.
enum ReportReason {
  inappropriatePhotos(
    id: 'inappropriate_photos',
    label: 'Fotos inapropiadas o explícitas',
  ),
  harassment(id: 'harassment', label: 'Acoso o trato irrespetuoso'),
  fakeProfile(id: 'fake_profile', label: 'Perfil falso o suplantación'),
  spamOrScam(id: 'spam_or_scam', label: 'Spam o intento de estafa'),
  underage(id: 'underage', label: 'Posible menor de 18 años'),
  other(id: 'other', label: 'Otro motivo');

  const ReportReason({required this.id, required this.label});

  final String id;
  final String label;
}

/// Result returned when the user submits a profile report.
@immutable
class ReportSubmission {
  const ReportSubmission({
    required this.reason,
    this.details = '',
    this.alsoBlock = false,
  });

  final ReportReason reason;
  final String details;
  final bool alsoBlock;
}
