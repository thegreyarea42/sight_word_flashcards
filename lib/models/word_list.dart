import 'dart:convert';

class WordListModel {
  final String id;
  final String title;
  final bool enabled;

  const WordListModel({
    required this.id,
    required this.title,
    this.enabled = true,
  });

  WordListModel copyWith({String? id, String? title, bool? enabled}) {
    return WordListModel(
      id: id ?? this.id,
      title: title ?? this.title,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'enabled': enabled,
  };

  factory WordListModel.fromMap(Map<String, dynamic> map) => WordListModel(
    id: map['id'] as String? ?? '',
    title: map['title'] as String? ?? '',
    enabled: map['enabled'] as bool? ?? true,
  );

  String toJson() => json.encode(toMap());
  factory WordListModel.fromJson(String source) =>
      WordListModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
