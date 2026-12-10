import 'dart:convert';

import 'package:recetas/domain/model/batch/models.dart';

/// DTO del control de calidad con serialización SQLite y conversión a dominio.
class QualityCheckDto {
  const QualityCheckDto({
    required this.batchId,
    required this.goodUnits,
    required this.defectiveUnits,
    required this.rating,
    required this.likedTagsRaw,
    required this.missedTagsRaw,
    this.nextChangeNote,
    this.voiceNoteDurationSec,
    this.voiceNotePath,
    this.voiceBarsJson,
    required this.hasPhoto,
    this.photoPath,
    required this.createdAtMs,
  });

  factory QualityCheckDto.fromMap(Map<String, Object?> map) {
    return QualityCheckDto(
      batchId: map['batch_id']! as String,
      goodUnits: (map['good_units']! as num).toInt(),
      defectiveUnits: (map['defective_units']! as num).toInt(),
      rating: (map['rating']! as num).toInt(),
      likedTagsRaw: (map['liked_tags'] as String?) ?? '',
      missedTagsRaw: (map['missed_tags'] as String?) ?? '',
      nextChangeNote: map['next_change_note'] as String?,
      voiceNoteDurationSec: (map['voice_note_duration_sec'] as num?)?.toInt(),
      voiceNotePath: map['voice_note_path'] as String?,
      voiceBarsJson: map['voice_bars_json'] as String?,
      hasPhoto: (map['has_photo']! as num).toInt() == 1,
      photoPath: map['photo_path'] as String?,
      createdAtMs: (map['created_at']! as num).toInt(),
    );
  }

  factory QualityCheckDto.fromDomain({
    required String batchId,
    required QualityCheck check,
  }) {
    return QualityCheckDto(
      batchId: batchId,
      goodUnits: check.goodUnits,
      defectiveUnits: check.defectiveUnits,
      rating: check.rating,
      likedTagsRaw: check.likedTags.join('|'),
      missedTagsRaw: check.missedTags.join('|'),
      nextChangeNote: check.nextChangeNote,
      voiceNoteDurationSec: check.voiceNoteDurationSec,
      voiceNotePath: check.voiceNotePath,
      voiceBarsJson: check.voiceBars.isNotEmpty
          ? jsonEncode(check.voiceBars)
          : null,
      hasPhoto: check.hasPhoto,
      photoPath: check.photoPath,
      createdAtMs: check.createdAt.millisecondsSinceEpoch,
    );
  }

  final String batchId;
  final int goodUnits;
  final int defectiveUnits;
  final int rating;
  final String likedTagsRaw;
  final String missedTagsRaw;
  final String? nextChangeNote;
  final int? voiceNoteDurationSec;
  final String? voiceNotePath;
  final String? voiceBarsJson;
  final bool hasPhoto;
  final String? photoPath;
  final int createdAtMs;

  Map<String, Object?> toMap() {
    return {
      'batch_id': batchId,
      'good_units': goodUnits,
      'defective_units': defectiveUnits,
      'rating': rating,
      'liked_tags': likedTagsRaw,
      'missed_tags': missedTagsRaw,
      'next_change_note': nextChangeNote,
      'voice_note_duration_sec': voiceNoteDurationSec,
      'voice_note_path': voiceNotePath,
      'voice_bars_json': voiceBarsJson,
      'has_photo': hasPhoto ? 1 : 0,
      'photo_path': photoPath,
      'created_at': createdAtMs,
    };
  }

  QualityCheck toDomain() {
    final liked = likedTagsRaw.trim().isEmpty
        ? const <String>[]
        : likedTagsRaw.split('|').where((e) => e.isNotEmpty).toList();
    final missed = missedTagsRaw.trim().isEmpty
        ? const <String>[]
        : missedTagsRaw.split('|').where((e) => e.isNotEmpty).toList();
    List<int> bars = const [];
    if (voiceBarsJson != null && voiceBarsJson!.isNotEmpty) {
      final decoded = jsonDecode(voiceBarsJson!) as List<dynamic>;
      bars = decoded.map((e) => (e as num).toInt()).toList();
    }
    return QualityCheck(
      goodUnits: goodUnits,
      defectiveUnits: defectiveUnits,
      rating: rating,
      likedTags: liked,
      missedTags: missed,
      nextChangeNote: nextChangeNote,
      voiceNoteDurationSec: voiceNoteDurationSec,
      voiceNotePath: voiceNotePath,
      voiceBars: bars,
      hasPhoto: hasPhoto,
      photoPath: photoPath,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
    );
  }
}
