import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../data/dolch_words.dart';
import '../data/ufli_words.dart';
import '../models/sight_word.dart';

import '../models/word_list.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

// ── Dolch toggle ──────────────────────────────────────────────────────────────
const _dolchEnabledKey = 'dolch_enabled';

final dolchEnabledProvider = NotifierProvider<DolchEnabledNotifier, bool>(() {
  return DolchEnabledNotifier();
});

class DolchEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    // Default to TRUE as requested
    return prefs.getBool(_dolchEnabledKey) ?? true;
  }

  Future<void> toggle() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final next = !state;
    state = next;
    await prefs.setBool(_dolchEnabledKey, next);

    final notifier = ref.read(sightWordsProvider.notifier);
    if (next) {
      notifier.addDolchWords();
    } else {
      notifier.removeDolchWords();
    }
  }
}

// ── UFLI toggle ───────────────────────────────────────────────────────────────
const _wordListsKey = 'word_lists_v1';

final wordListsProvider =
    NotifierProvider<WordListNotifier, List<WordListModel>>(() {
      return WordListNotifier();
    });

class WordListNotifier extends Notifier<List<WordListModel>> {
  @override
  List<WordListModel> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final listsJson = prefs.getStringList(_wordListsKey) ?? [];
    if (listsJson.isEmpty) {
      return [const WordListModel(id: 'custom', title: 'My Words')];
    }
    return listsJson.map((e) => WordListModel.fromJson(e)).toList();
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(
      _wordListsKey,
      state.map((e) => e.toJson()).toList(),
    );
  }

  void addList(String title) {
    final newList = WordListModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
    );
    state = [...state, newList];
    _save();
  }

  void toggleList(String id) {
    state = [
      for (final l in state)
        if (l.id == id) l.copyWith(enabled: !l.enabled) else l,
    ];
    _save();
  }

  void deleteList(String id) {
    if (id == 'custom') return; // Don't delete the default list
    state = state.where((l) => l.id != id).toList();
    _save();
    // Words in this list will be orphaned or we can delete them too
    ref.read(sightWordsProvider.notifier).deleteWordsByListId(id);
  }

  void renameList(String id, String newTitle) {
    state = [
      for (final l in state)
        if (l.id == id) l.copyWith(title: newTitle) else l,
    ];
    _save();
  }
}

// ── UFLI toggle ───────────────────────────────────────────────────────────────
const _ufliEnabledKey = 'ufli_enabled';

final ufliEnabledProvider = NotifierProvider<UfliEnabledNotifier, bool>(() {
  return UfliEnabledNotifier();
});

class UfliEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_ufliEnabledKey) ?? false;
  }

  Future<void> toggle() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final next = !state;
    state = next;
    await prefs.setBool(_ufliEnabledKey, next);

    // Sync UFLI words into / out of the main word list
    final notifier = ref.read(sightWordsProvider.notifier);
    if (next) {
      notifier.addUfliWords();
    } else {
      notifier.removeUfliWords();
    }
  }
}

final sightWordsProvider = NotifierProvider<SightWordNotifier, List<SightWord>>(
  () {
    return SightWordNotifier();
  },
);

class SightWordNotifier extends Notifier<List<SightWord>> {
  static const _storageKey = 'sight_words_v2';
  static const _initializedKey = 'app_initialized_v2';
  final _uuid = const Uuid();

  @override
  List<SightWord> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final isInitialized = prefs.getBool(_initializedKey) ?? false;
    final wordsJson = prefs.getStringList(_storageKey) ?? [];
    final loaded = wordsJson.map((e) => SightWord.fromJson(e)).toList();

    if (!isInitialized && loaded.isEmpty) {
      final defaults = _defaultWords();
      _saveInitial(defaults);
      return defaults;
    }
    return loaded;
  }

  Future<void> _saveInitial(List<SightWord> words) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_initializedKey, true);
    await prefs.setStringList(
      _storageKey,
      words.map((e) => e.toJson()).toList(),
    );
  }

  List<SightWord> _defaultWords() {
    return [
      ...DolchWords.buildAll(),
      SightWord(
        id: _uuid.v4(),
        listId: 'custom',
        displayText: 'said',
        segments: const [
          WordSegment(chars: 's'),
          WordSegment(
            chars: 'ai',
            underline: true,
            modifier: SegmentModifier.heart,
          ),
          WordSegment(chars: 'd'),
        ],
      ),
    ];
  }

  Future<void> _save() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(
      _storageKey,
      state.map((e) => e.toJson()).toList(),
    );
  }

  void addWord(
    String displayText,
    List<WordSegment> segments, {
    String listId = 'custom',
  }) {
    state = [
      ...state,
      SightWord(
        id: _uuid.v4(),
        listId: listId,
        displayText: displayText,
        segments: segments,
      ),
    ];
    _save();
  }

  void updateWord(SightWord updated) {
    state = [
      for (final w in state)
        if (w.id == updated.id) updated else w,
    ];
    _save();
  }

  void deleteWord(String id) {
    state = state.where((w) => w.id != id).toList();
    _save();
  }

  void deleteWordsByListId(String listId) {
    state = state.where((w) => w.listId != listId).toList();
    _save();
  }

  void markAsKnown(String id) {
    final w = state.firstWhere((w) => w.id == id);
    updateWord(
      w.copyWith(status: WordStatus.known, lastReviewed: DateTime.now()),
    );
  }

  void markAsPractice(String id) {
    final w = state.firstWhere((w) => w.id == id);
    updateWord(
      w.copyWith(status: WordStatus.practice, lastReviewed: DateTime.now()),
    );
  }

  void addUfliWords() {
    final existingIds = state.map((w) => w.id).toSet();
    final toAdd = UfliWords.buildAll()
        .where((w) => !existingIds.contains(w.id))
        .toList();
    if (toAdd.isEmpty) return;
    state = [...state, ...toAdd];
    _save();
  }

  void removeUfliWords() {
    state = state.where((w) => !w.id.startsWith('ufli_')).toList();
    _save();
  }

  void addDolchWords() {
    final existingIds = state.map((w) => w.id).toSet();
    final toAdd = DolchWords.buildAll()
        .where((w) => !existingIds.contains(w.id))
        .toList();
    if (toAdd.isEmpty) return;
    state = [...state, ...toAdd];
    _save();
  }

  void removeDolchWords() {
    state = state.where((w) => !w.id.startsWith('dolch_')).toList();
    _save();
  }
}

final flashcardQueueProvider = Provider<List<SightWord>>((ref) {
  final allWords = ref.watch(sightWordsProvider);
  final lists = ref.watch(wordListsProvider);
  final ufliEnabled = ref.watch(ufliEnabledProvider);
  final dolchEnabled = ref.watch(dolchEnabledProvider);

  final enabledListIds = lists.where((l) => l.enabled).map((l) => l.id).toSet();

  // Filter words: check system toggles (UFLI, Dolch) and custom list toggles
  final words = allWords.where((w) {
    if (w.id.startsWith('ufli_')) return ufliEnabled;
    if (w.id.startsWith('dolch_')) return dolchEnabled;
    return enabledListIds.contains(w.listId);
  }).toList();

  if (words.isEmpty) return [];

  final practice = words.where((w) => w.status == WordStatus.practice).toList()
    ..sort(
      (a, b) => (a.lastReviewed ?? DateTime(0)).compareTo(
        b.lastReviewed ?? DateTime(0),
      ),
    );
  final known = words.where((w) => w.status == WordStatus.known).toList()
    ..sort(
      (a, b) => (a.lastReviewed ?? DateTime(0)).compareTo(
        b.lastReviewed ?? DateTime(0),
      ),
    );

  final queue = <SightWord>[];
  int p = 0, k = 0;
  while (p < practice.length || k < known.length) {
    for (int i = 0; i < 4 && p < practice.length; i++) {
      queue.add(practice[p++]);
    }
    if (k < known.length) queue.add(known[k++]);
  }
  return queue;
});
