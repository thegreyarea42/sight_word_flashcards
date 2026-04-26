import 'dart:convert';
import 'package:characters/characters.dart';
import 'word_segment.dart';

export 'word_segment.dart';

enum WordStatus { practice, known }

class SightWord {
  final String id;
  final String listId;
  final String displayText;
  final List<WordSegment> segments;
  final WordStatus status;
  final DateTime? lastReviewed;

  const SightWord({
    required this.id,
    this.listId = 'custom',
    required this.displayText,
    required this.segments,
    this.status = WordStatus.practice,
    this.lastReviewed,
  });

  SightWord copyWith({
    String? id,
    String? listId,
    String? displayText,
    List<WordSegment>? segments,
    WordStatus? status,
    DateTime? lastReviewed,
  }) {
    return SightWord(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      displayText: displayText ?? this.displayText,
      segments: segments ?? this.segments,
      status: status ?? this.status,
      lastReviewed: lastReviewed ?? this.lastReviewed,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'listId': listId,
    'displayText': displayText,
    'segments': segments.map((s) => s.toMap()).toList(),
    'status': status.name,
    'lastReviewed': lastReviewed?.toIso8601String(),
  };

  factory SightWord.fromMap(Map<String, dynamic> map) {
    // Legacy fallback: if no segments, create plain segments from displayText
    final rawSegments = map['segments'];
    List<WordSegment> segments;
    if (rawSegments is List && rawSegments.isNotEmpty) {
      segments = rawSegments
          .map((e) => WordSegment.fromMap(e as Map<String, dynamic>))
          .toList();
    } else {
      final text =
          map['displayText'] as String? ?? map['text'] as String? ?? '';
      segments = text.characters.map((c) => WordSegment(chars: c)).toList();
    }

    return SightWord(
      id: map['id'] as String? ?? '',
      listId: map['listId'] as String? ?? 'custom',
      displayText:
          map['displayText'] as String? ?? map['text'] as String? ?? '',
      segments: segments,
      status: WordStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => WordStatus.practice,
      ),
      lastReviewed: map['lastReviewed'] != null
          ? DateTime.tryParse(map['lastReviewed'] as String)
          : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory SightWord.fromJson(String source) =>
      SightWord.fromMap(json.decode(source) as Map<String, dynamic>);
}
