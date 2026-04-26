import 'package:flutter/material.dart';
import '../models/sight_word.dart';

class WordCard extends StatelessWidget {
  final SightWord word;
  const WordCard({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: word.segments.map(_buildSegmentColumn).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentColumn(WordSegment seg) {
    final hasEmoji = seg.modifier != null;
    // Rule: If two or more letters are using a single symbol, those letters need to be underlined.
    final autoUnderline = hasEmoji && seg.chars.length > 1;
    final hasUnderline = seg.underline || autoUnderline;

    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Letter(s) ──────────────────────────────────────────────────
          Text(
            seg.chars,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Century Gothic',
              fontSize: 80,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              height: 1.1,
            ),
          ),

          // ── Underline zone (sits directly under letter) ─────────────
          Container(
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: hasUnderline
                ? const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.black87, width: 5),
                    ),
                  )
                : null,
          ),

          // ── Spacing ─────────────────────────────────────────────────
          const SizedBox(height: 6),

          // ── Modifier zone (below underline) ──────────────────────────
          SizedBox(
            height: 40,
            child: hasEmoji
                ? Center(child: _buildModifier(seg.modifier!))
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildModifier(SegmentModifier mod) {
    if (mod == SegmentModifier.heart) {
      return const Text('❤️', style: TextStyle(fontSize: 30));
    }
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: _squareColor(mod),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Color _squareColor(SegmentModifier mod) {
    return switch (mod) {
      SegmentModifier.squareBlue => const Color(0xFF1565C0),
      SegmentModifier.squareLightBlue => const Color(0xFF4FC3F7),
      SegmentModifier.squareGreen => const Color(0xFF2E7D32),
      SegmentModifier.squareYellow => const Color(0xFFF9A825),
      SegmentModifier.squarePurple => const Color(0xFF6A1B9A),
      SegmentModifier.squareOrange => const Color(0xFFE65100),
      _ => Colors.transparent,
    };
  }
}
