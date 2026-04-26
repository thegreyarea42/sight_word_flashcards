import 'dart:convert';

enum SegmentModifier {
  heart,
  squareBlue,
  squareLightBlue,
  squareGreen,
  squareYellow,
  squarePurple,
  squareOrange,
}

class WordSegment {
  final String chars;
  final bool underline;
  final SegmentModifier? modifier;

  const WordSegment({
    required this.chars,
    this.underline = false,
    this.modifier,
  });

  Map<String, dynamic> toMap() => {
    'chars': chars,
    'underline': underline,
    'modifier': modifier?.name,
  };

  factory WordSegment.fromMap(Map<String, dynamic> map) => WordSegment(
    chars: map['chars'] as String? ?? '',
    underline: map['underline'] as bool? ?? false,
    modifier: map['modifier'] != null
        ? SegmentModifier.values.firstWhere(
            (e) => e.name == map['modifier'],
            orElse: () => SegmentModifier.heart,
          )
        : null,
  );

  String toJson() => json.encode(toMap());
  factory WordSegment.fromJson(String source) =>
      WordSegment.fromMap(json.decode(source) as Map<String, dynamic>);
}
