import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sight_word.dart';
import '../providers/sight_word_provider.dart';
import '../widgets/word_card.dart';

// ─── Internal editor character state ─────────────────────────────────────────

class _EditChar {
  final String char;
  bool underline;
  SegmentModifier? modifier;
  // Chars sharing the same non-null groupId will be merged into one segment.
  // Chars with different groupIds (even with the same modifier) stay separate.
  int? groupId;
  bool selected = false;

  _EditChar({
    required this.char,
    this.underline = false,
    this.modifier,
    this.groupId,
  });
}

// ─── Pack editor chars → WordSegments ────────────────────────────────────────

List<WordSegment> _pack(List<_EditChar> chars) {
  if (chars.isEmpty) return [];
  final segments = <WordSegment>[];
  int i = 0;
  while (i < chars.length) {
    final cur = chars[i];
    final buf = StringBuffer(cur.char);
    int j = i + 1;
    // Only merge if same modifier, same underline, AND they share the same groupId
    while (j < chars.length &&
        chars[j].underline == cur.underline &&
        chars[j].modifier == cur.modifier &&
        cur.groupId != null &&
        chars[j].groupId == cur.groupId) {
      buf.write(chars[j].char);
      j++;
    }
    segments.add(
      WordSegment(
        chars: buf.toString(),
        underline: cur.underline,
        modifier: cur.modifier,
      ),
    );
    i = j;
  }
  return segments;
}

// ─── Unpack WordSegments → editor chars ──────────────────────────────────────

List<_EditChar> _unpack(List<WordSegment> segments) {
  final result = <_EditChar>[];
  int gid = 1;
  for (final seg in segments) {
    final segGid = seg.chars.length > 1 ? gid++ : gid++;
    for (final ch in seg.chars.characters) {
      result.add(
        _EditChar(
          char: ch,
          underline: seg.underline,
          modifier: seg.modifier,
          groupId: seg.modifier != null || seg.underline ? segGid : null,
        ),
      );
    }
  }
  return result;
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class WordManagementScreen extends ConsumerStatefulWidget {
  const WordManagementScreen({super.key});

  @override
  ConsumerState<WordManagementScreen> createState() =>
      _WordManagementScreenState();
}

class _WordManagementScreenState extends ConsumerState<WordManagementScreen> {
  final _textCtrl = TextEditingController();
  List<_EditChar> _editChars = [];
  String? _editingId;
  String _selectedListId = 'custom';
  bool _editMode = false; // true = show editor full screen, false = show list
  int _nextGroupId = 1;

  // ── text field → edit chars ───────────────────────────────────────────────
  void _onTextChanged(String value) {
    setState(() {
      final newChars = value.characters.toList();
      // Preserve modifiers for chars at the same position if length unchanged
      final updated = <_EditChar>[];
      for (int i = 0; i < newChars.length; i++) {
        if (i < _editChars.length && _editChars[i].char == newChars[i]) {
          updated.add(_editChars[i]);
        } else {
          updated.add(_EditChar(char: newChars[i]));
        }
      }
      _editChars = updated;
    });
  }

  // ── modifier application ──────────────────────────────────────────────────
  void _applyModifier(SegmentModifier? mod) {
    final selectedIndices = [
      for (int i = 0; i < _editChars.length; i++)
        if (_editChars[i].selected) i,
    ];
    if (selectedIndices.isEmpty) return;

    // Multiple chars selected at once → shared groupId (render as one unit).
    // Single char → unique groupId (never auto-merges with neighbours).
    final gid = _nextGroupId++;

    setState(() {
      for (final i in selectedIndices) {
        _editChars[i].modifier = mod;
        _editChars[i].groupId = mod != null ? gid : null;
      }
    });
  }

  void _applyUnderline(bool value) {
    setState(() {
      for (final c in _editChars) {
        if (c.selected) c.underline = value;
      }
    });
  }

  void _clearSelected() {
    setState(() {
      for (final c in _editChars) {
        if (c.selected) {
          c.modifier = null;
          c.underline = false;
          c.groupId = null;
        }
      }
    });
  }

  void _toggleSelect(int index) {
    setState(() => _editChars[index].selected = !_editChars[index].selected);
  }

  // ── save / cancel ─────────────────────────────────────────────────────────
  void _save() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    final segments = _pack(_editChars);
    if (_editingId != null) {
      final existing = ref
          .read(sightWordsProvider)
          .firstWhere((w) => w.id == _editingId);
      ref
          .read(sightWordsProvider.notifier)
          .updateWord(
            existing.copyWith(
              displayText: text,
              segments: segments,
              listId: _selectedListId,
            ),
          );
    } else {
      ref
          .read(sightWordsProvider.notifier)
          .addWord(text, segments, listId: _selectedListId);
    }
    _resetEditor();
  }

  void _startEdit(SightWord word) {
    setState(() {
      _editingId = word.id;
      _selectedListId = word.listId;
      _textCtrl.text = word.displayText;
      _editChars = _unpack(word.segments);
      _editMode = true;
    });
  }

  void _resetEditor() {
    setState(() {
      _editingId = null;
      _textCtrl.clear();
      _editChars = [];
      _editMode = false;
    });
  }

  SightWord get _previewWord => SightWord(
    id: '__preview__',
    displayText: _textCtrl.text,
    segments: _pack(_editChars),
  );

  // ── build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final words = ref.watch(sightWordsProvider);
    final hasText = _editChars.isNotEmpty;
    final anySelected = _editChars.any((c) => c.selected);

    return Scaffold(
      backgroundColor: Colors.blueGrey[50],
      appBar: AppBar(
        title: Text(
          _editMode
              ? (_editingId != null ? 'Edit Word' : 'Add Word')
              : 'Manage Words',
          style: const TextStyle(
            fontFamily: 'Century Gothic',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.blueGrey[900],
        leading: _editMode
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _resetEditor,
              )
            : null,
      ),
      // ── FAB: only show in list mode ────────────────────────────────────
      floatingActionButton: !_editMode
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _editMode = true),
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Word',
                style: TextStyle(fontFamily: 'Century Gothic'),
              ),
            )
          : null,
      body: _editMode
          ? _buildEditorBody(hasText, anySelected)
          : _buildListBody(words),
    );
  }

  // ── LIST MODE ─────────────────────────────────────────────────────────────
  Widget _buildListBody(List<SightWord> words) {
    final ufliEnabled = ref.watch(ufliEnabledProvider);
    final dolchEnabled = ref.watch(dolchEnabledProvider);
    final lists = ref.watch(wordListsProvider);

    return Column(
      children: [
        // ── Lists Management ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Word Lists',
                    style: TextStyle(
                      fontFamily: 'Century Gothic',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _showAddListDialog,
                    icon: const Icon(Icons.add_box),
                    label: const Text('New List'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // System Dolch list
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Dolch High Frequency',
                  style: TextStyle(fontFamily: 'Century Gothic', fontSize: 15),
                ),
                subtitle: const Text(
                  'System list',
                  style: TextStyle(fontSize: 11),
                ),
                value: dolchEnabled,
                onChanged: (v) =>
                    ref.read(dolchEnabledProvider.notifier).toggle(),
                activeThumbColor: Colors.blueAccent,
              ),
              // System UFLI list
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'UFLI Heart Words',
                  style: TextStyle(fontFamily: 'Century Gothic', fontSize: 15),
                ),
                subtitle: const Text(
                  'System list',
                  style: TextStyle(fontSize: 11),
                ),
                value: ufliEnabled,
                onChanged: (v) =>
                    ref.read(ufliEnabledProvider.notifier).toggle(),
                activeThumbColor: Colors.redAccent,
              ),
              // Custom user lists
              ...lists.map(
                (l) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l.title,
                    style: const TextStyle(
                      fontFamily: 'Century Gothic',
                      fontSize: 15,
                    ),
                  ),
                  subtitle: const Text(
                    'Custom list',
                    style: TextStyle(fontSize: 11),
                  ),
                  value: l.enabled,
                  onChanged: (v) =>
                      ref.read(wordListsProvider.notifier).toggleList(l.id),
                  secondary: l.id != 'custom'
                      ? IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => ref
                              .read(wordListsProvider.notifier)
                              .deleteList(l.id),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: words.isEmpty
              ? Center(
                  child: Text(
                    'No words yet!\nTap + to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Century Gothic',
                      fontSize: 20,
                      color: Colors.blueGrey[400],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: words.length,
                  itemBuilder: (context, index) {
                    final word = words[index];
                    final isUfli = word.id.startsWith('ufli_');
                    final isDolch = word.id.startsWith('dolch_');

                    final listName = isUfli
                        ? 'UFLI'
                        : (isDolch
                              ? 'Dolch'
                              : (lists.any((l) => l.id == word.listId)
                                    ? lists
                                          .firstWhere(
                                            (l) => l.id == word.listId,
                                          )
                                          .title
                                    : 'Unknown'));

                    return ListTile(
                      leading: isUfli || isDolch
                          ? Icon(
                              isUfli ? Icons.favorite : Icons.star,
                              color: isUfli
                                  ? Colors.redAccent
                                  : Colors.blueAccent,
                            )
                          : const Icon(Icons.label_outline, color: Colors.blue),
                      title: Text(
                        word.displayText,
                        style: const TextStyle(
                          fontFamily: 'Century Gothic',
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        'List: $listName • Status: ${word.status.name}',
                        style: const TextStyle(fontFamily: 'Century Gothic'),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _startEdit(word),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => ref
                                .read(sightWordsProvider.notifier)
                                .deleteWord(word.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddListDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Word List'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Week 1 Words'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                ref.read(wordListsProvider.notifier).addList(ctrl.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  // ── EDITOR MODE ───────────────────────────────────────────────────────────
  Widget _buildEditorBody(bool hasText, bool anySelected) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── List Selector ────────────────────────────────────────────────
          DropdownButtonFormField<String>(
            initialValue: _selectedListId,
            decoration: const InputDecoration(
              labelText: 'Target List',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: ref.watch(wordListsProvider).map((l) {
              return DropdownMenuItem(value: l.id, child: Text(l.title));
            }).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedListId = v);
            },
          ),
          const SizedBox(height: 16),

          // ── Text field ─────────────────────────────────────────────────
          TextField(
            controller: _textCtrl,
            onChanged: _onTextChanged,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Type the sight word',
              border: OutlineInputBorder(),
              hintText: 'e.g. said',
              filled: true,
              fillColor: Colors.white,
            ),
            style: const TextStyle(fontFamily: 'Century Gothic', fontSize: 22),
          ),

          if (hasText) ...[
            const SizedBox(height: 20),

            // ── Char chips ───────────────────────────────────────────────
            const Text(
              '1. Tap letters to select, then apply a style:',
              style: TextStyle(
                fontFamily: 'Century Gothic',
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            _buildCharChips(),

            const SizedBox(height: 16),

            // ── Modifier toolbar ─────────────────────────────────────────
            _buildModifierToolbar(anySelected),

            const SizedBox(height: 20),

            // ── Live preview ─────────────────────────────────────────────
            const Text(
              'Preview:',
              style: TextStyle(
                fontFamily: 'Century Gothic',
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            AspectRatio(
              aspectRatio: 16 / 7,
              child: WordCard(word: _previewWord),
            ),
          ],

          const SizedBox(height: 24),

          // ── Save button ───────────────────────────────────────────────
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: hasText ? _save : null,
            child: Text(
              _editingId != null ? 'Update Word' : 'Save Word',
              style: const TextStyle(
                fontFamily: 'Century Gothic',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _resetEditor,
            child: const Text(
              'Cancel',
              style: TextStyle(fontFamily: 'Century Gothic', fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_editChars.length, (i) {
          final c = _editChars[i];
          return GestureDetector(
            onTap: () => _toggleSelect(i),
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Letter chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.selected ? Colors.blueAccent : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: c.selected ? Colors.blue : Colors.grey[400]!,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: Text(
                      c.char,
                      style: TextStyle(
                        fontFamily: 'Century Gothic',
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: c.selected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  // Underline indicator
                  Container(
                    height: 4,
                    width: 40,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      color: c.underline ? Colors.black87 : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Modifier dot
                  const SizedBox(height: 3),
                  SizedBox(
                    height: 18,
                    width: 18,
                    child: c.modifier != null
                        ? _buildSmallMod(c.modifier!)
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSmallMod(SegmentModifier mod) {
    if (mod == SegmentModifier.heart) {
      return const Text('❤️', style: TextStyle(fontSize: 14));
    }
    return Container(
      decoration: BoxDecoration(
        color: _squareColor(mod),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildModifierToolbar(bool anySelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '2. Apply style to selected:',
          style: TextStyle(
            fontFamily: 'Century Gothic',
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _toolBtn(
                label: 'Underline',
                icon: Icons.format_underline,
                color: Colors.black87,
                enabled: anySelected,
                onTap: () => _applyUnderline(true),
              ),
              const SizedBox(width: 8),
              _toolBtn(
                label: '❤️ Heart',
                color: Colors.red[400]!,
                enabled: anySelected,
                onTap: () => _applyModifier(SegmentModifier.heart),
              ),
              const SizedBox(width: 8),
              _toolBtn(
                label: 'Clear',
                icon: Icons.clear,
                color: Colors.grey,
                enabled: anySelected,
                onTap: _clearSelected,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _sqBtn(
                'Blue',
                const Color(0xFF1565C0),
                SegmentModifier.squareBlue,
                anySelected,
              ),
              const SizedBox(width: 8),
              _sqBtn(
                'Lt.Blue',
                const Color(0xFF4FC3F7),
                SegmentModifier.squareLightBlue,
                anySelected,
              ),
              const SizedBox(width: 8),
              _sqBtn(
                'Green',
                const Color(0xFF2E7D32),
                SegmentModifier.squareGreen,
                anySelected,
              ),
              const SizedBox(width: 8),
              _sqBtn(
                'Yellow',
                const Color(0xFFF9A825),
                SegmentModifier.squareYellow,
                anySelected,
              ),
              const SizedBox(width: 8),
              _sqBtn(
                'Purple',
                const Color(0xFF6A1B9A),
                SegmentModifier.squarePurple,
                anySelected,
              ),
              const SizedBox(width: 8),
              _sqBtn(
                'Orange',
                const Color(0xFFE65100),
                SegmentModifier.squareOrange,
                anySelected,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolBtn({
    required String label,
    IconData? icon,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: enabled ? color.withValues(alpha: 0.12) : Colors.grey[100],
          border: Border.all(color: enabled ? color : Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: enabled ? color : Colors.grey),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Century Gothic',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: enabled ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sqBtn(String label, Color color, SegmentModifier mod, bool enabled) {
    return GestureDetector(
      onTap: enabled ? () => _applyModifier(mod) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: enabled ? color.withValues(alpha: 0.12) : Colors.grey[100],
          border: Border.all(color: enabled ? color : Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: enabled ? color : Colors.grey[400],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Century Gothic',
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: enabled ? color : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _squareColor(SegmentModifier mod) => switch (mod) {
    SegmentModifier.squareBlue => const Color(0xFF1565C0),
    SegmentModifier.squareLightBlue => const Color(0xFF4FC3F7),
    SegmentModifier.squareGreen => const Color(0xFF2E7D32),
    SegmentModifier.squareYellow => const Color(0xFFF9A825),
    SegmentModifier.squarePurple => const Color(0xFF6A1B9A),
    SegmentModifier.squareOrange => const Color(0xFFE65100),
    _ => Colors.transparent,
  };

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }
}
