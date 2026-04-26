import '../models/sight_word.dart';

// UFLI Heart Words – irregular sight words with heart markers on the
// irregular letter(s). Based on UFLI Foundations Heart Word curriculum.
// Each WordSegment encodes which letters are phonetically irregular (heart).

// ignore_for_file: prefer_const_literals_to_create_immutables
class UfliWords {
  static List<SightWord> buildAll() {
    return [
      // ── Kindergarten / Level 1 Heart Words ──────────────────────────────
      _make('the', [_r('th'), _h('e')]), // 'e' says /uh/
      _make('a', [_h('a')]), // 'a' says /uh/
      _make('I', [_r('I')]), // 'I' is regular long vowel
      _make('is', [_r('i'), _h('s')]), // 's' says /z/
      _make('as', [_r('a'), _h('s')]), // 's' says /z/
      _make('and', [_r('and')]), // regular
      _make('has', [_r('ha'), _h('s')]), // 's' says /z/
      _make('his', [_r('hi'), _h('s')]), // 's' says /z/
      _make('to', [_r('t'), _h('o')]), // 'o' says /oo/
      _make('into', [_r('in'), _r('t'), _h('o')]),
      _make('do', [_r('d'), _h('o')]), // 'o' says /oo/
      _make('of', [_h('o'), _h('f')]), // 'o' says /u/, 'f' says /v/
      _make('are', [_h('are')]), // whole word irregular
      _make('for', [_r('for')]), // regular
      _make('or', [_r('or')]), // regular
      _make('from', [_r('fr'), _h('o'), _r('m')]), // 'o' says /u/
      _make('have', [_r('hav'), _h('e')]), // silent 'e' doesn't make 'a' long
      _make('some', [_r('s'), _h('o'), _r('m'), _h('e')]), // 'o' says /u/
      _make('come', [_r('c'), _h('o'), _r('m'), _h('e')]), // 'o' says /u/
      _make('said', [_r('s'), _h('ai'), _r('d')]), // 'ai' says /e/
      _make('says', [_r('s'), _h('ay'), _r('s')]), // 'ay' says /e/
      _make('was', [_r('w'), _h('as')]), // 'a' says /o/, 's' says /z/
      _make('you', [_h('you')]), // 'ou' says /oo/
      _make('your', [_h('your')]), // whole word
      _make('they', [_r('th'), _h('ey')]), // 'ey' says /A/
      _make('their', [_r('th'), _h('eir')]), // 'eir' says /air/
      _make('there', [_r('th'), _h('ere')]), // 'ere' says /air/
      _make('where', [_r('wh'), _h('ere')]), // 'ere' says /air/
      _make('were', [_r('w'), _h('ere')]), // 'ere' says /er/
      _make('here', [_r('h'), _h('ere')]), // 'ere' says /ear/
      _make('she', [_r('sh'), _h('e')]), // 'e' says /E/
      _make('he', [_r('h'), _h('e')]),
      _make('we', [_r('w'), _h('e')]),
      _make('be', [_r('b'), _h('e')]),
      _make('me', [_r('m'), _h('e')]),
      _make('my', [_r('m'), _h('y')]), // 'y' says /I/
      _make('by', [_r('b'), _h('y')]),
      _make('who', [_h('wh'), _h('o')]), // 'wh' says /h/, 'o' says /oo/
      _make('what', [
        _h('wh'),
        _h('a'),
        _r('t'),
      ]), // 'wh' says /w/, 'a' says /o/
      _make('when', [_h('wh'), _r('en')]), // 'wh' says /w/
      _make('why', [_r('wh'), _h('y')]), // 'wh' says /w/, 'y' says /I/
      // ── Grade 1 Heart Words ──────────────────────────────────────────
      _make('look', [_r('l'), _h('oo'), _r('k')]), // 'oo' says /uu/
      _make('good', [_r('g'), _h('oo'), _r('d')]), // 'oo' says /uu/
      _make('book', [_r('b'), _h('oo'), _r('k')]),
      _make('would', [_r('w'), _h('oul'), _r('d')]), // 'oul' says /uu/
      _make('could', [_r('c'), _h('oul'), _r('d')]),
      _make('should', [_r('sh'), _h('oul'), _r('d')]),
      _make('one', [_h('o'), _r('n'), _h('e')]), // 'o' says /w/+/u/
      _make('once', [_h('o'), _r('nce')]), // 'o' says /w/+/u/
      _make('two', [_r('t'), _h('wo')]), // 'wo' says /oo/
      _make('give', [_r('giv'), _h('e')]), // silent 'e' doesn't make 'i' long
      _make('live', [_r('liv'), _h('e')]),
      _make('other', [_h('o'), _r('th'), _h('er')]), // 'o' says /u/
      _make('another', [_h('a'), _r('n'), _h('o'), _r('th'), _h('er')]),
      _make('mother', [_r('m'), _h('o'), _r('th'), _h('er')]),
      _make('father', [_r('f'), _h('a'), _r('th'), _h('er')]), // 'a' says /ah/
      _make('brother', [_r('br'), _h('o'), _r('th'), _h('er')]),
      _make('love', [_r('l'), _h('o'), _r('v'), _h('e')]), // 'o' says /u/
      _make('done', [_r('d'), _h('o'), _r('n'), _h('e')]), // 'o' says /u/
      _make('been', [_r('b'), _h('ee'), _r('n')]), // 'ee' says /i/
      _make('any', [_h('a'), _r('n'), _h('y')]), // 'a' says /e/, 'y' says /E/
      _make('many', [_r('m'), _h('a'), _r('n'), _h('y')]),
      _make('only', [_h('o'), _r('nl'), _h('y')]), // 'o' says /O/
      _make('very', [
        _r('v'),
        _h('e'),
        _r('r'),
        _h('y'),
      ]), // 'e' says /e/, 'y' says /E/
      _make('want', [_r('w'), _h('a'), _r('nt')]), // 'a' says /o/
      _make('water', [_r('w'), _h('a'), _r('t'), _h('er')]), // 'a' says /o/
      _make('walk', [_r('w'), _h('al'), _r('k')]), // 'al' says /aw/
      _make('talk', [_r('t'), _h('al'), _r('k')]),
      _make('both', [_r('b'), _h('o'), _r('th')]), // 'o' says /O/
      _make('move', [_r('m'), _h('o'), _r('v'), _h('e')]), // 'o' says /oo/
      _make('shoe', [_r('sh'), _h('oe')]), // 'oe' says /oo/
      _make('four', [_r('f'), _h('our')]), // 'our' says /or/
      _make('door', [_r('d'), _h('oo'), _r('r')]), // 'oo' says /or/
      _make('floor', [_r('fl'), _h('oo'), _r('r')]),
      _make('door', [_r('d'), _h('oo'), _r('r')]),
      _make('pour', [_r('p'), _h('our')]),

      // ── Grade 2 / More Advanced ──────────────────────────────────────
      _make('about', [_h('a'), _r('b'), _r('out')]), // 'a' says /uh/
      _make('again', [
        _h('a'),
        _r('g'),
        _h('ai'),
        _r('n'),
      ]), // 'a' says /uh/, 'ai' says /e/
      _make('against', [_h('a'), _r('g'), _h('ai'), _r('nst')]),
      _make('always', [_r('al'), _r('w'), _r('ays')]), // regular
      _make('answer', [
        _h('a'),
        _r('n'),
        _h('sw'),
        _r('er'),
      ]), // 'a' says /ah/, 'sw' says /s/
      _make('bought', [_r('b'), _h('ough'), _r('t')]), // 'ough' says /aw/
      _make('brought', [_r('br'), _h('ough'), _r('t')]),
      _make('thought', [_r('th'), _h('ough'), _r('t')]),
      _make('caught', [_r('c'), _h('augh'), _r('t')]), // 'augh' says /aw/
      _make('taught', [_r('t'), _h('augh'), _r('t')]),
      _make('build', [_r('b'), _h('ui'), _r('ld')]), // 'ui' says /i/
      _make('busy', [
        _r('b'),
        _h('u'),
        _r('s'),
        _h('y'),
      ]), // 'u' says /i/, 's' says /z/, 'y' says /E/
      _make('early', [_h('ear'), _r('l'), _h('y')]), // 'ear' says /er/
      _make('eye', [_h('eye')]), // whole word
      _make('friend', [_r('fr'), _h('ie'), _r('nd')]), // 'ie' says /e/
      _make('guess', [_r('g'), _h('ue'), _r('ss')]), // 'ue' says /e/ or silent
      _make('half', [_r('h'), _h('al'), _r('f')]), // 'al' says /ah/
      _make('island', [
        _h('i'),
        _h('s'),
        _r('land'),
      ]), // 'i' says /I/, 's' is silent
      _make('know', [_h('kn'), _r('ow')]), // 'kn' says /n/
      _make('laugh', [_r('l'), _h('augh')]), // 'augh' says /af/
      _make('listen', [
        _r('l'),
        _r('i'),
        _h('s'),
        _h('t'),
        _r('en'),
      ]), // 't' is silent
      _make('money', [
        _r('m'),
        _h('o'),
        _r('n'),
        _h('ey'),
      ]), // 'o' says /u/, 'ey' says /E/
      _make('month', [_r('m'), _h('o'), _r('nth')]), // 'o' says /u/
      _make('ocean', [_r('o'), _h('ce'), _r('an')]), // 'ce' says /sh/
      _make('often', [_r('o'), _r('f'), _h('t'), _r('en')]), // 't' is silent
      _make('pretty', [_r('pr'), _h('e'), _r('tt'), _h('y')]), // 'e' says /i/
      _make('pull', [_r('p'), _h('u'), _r('ll')]), // 'u' says /uu/
      _make('push', [_r('p'), _h('u'), _r('sh')]),
      _make('sugar', [_h('s'), _r('u'), _r('g'), _h('ar')]), // 's' says /sh/
      _make('sure', [_h('s'), _r('ure')]), // 's' says /sh/
      _make('though', [_r('th'), _h('ough')]), // 'ough' says /O/
      _make('through', [_r('th'), _h('rough')]), // 'ough' says /oo/
      _make('woman', [
        _r('w'),
        _h('o'),
        _r('m'),
        _h('a'),
        _r('n'),
      ]), // 'o' says /uu/, 'a' says /uh/
      _make('women', [_r('w'), _h('o'), _r('m'), _r('en')]), // 'o' says /i/
      _make('write', [_h('wr'), _r('ite')]), // 'wr' says /r/
      _make('young', [_r('y'), _h('ou'), _r('ng')]), // 'ou' says /u/
      _make('because', [_r('b'), _h('e'), _r('c'), _h('au'), _r('se')]),
      _make('built', [_r('b'), _h('ui'), _r('lt')]),
      _make('honest', [_h('h'), _r('on'), _r('est')]),
      _make('honor', [_h('h'), _r('on'), _r('or')]),
      _make('truth', [_r('tr'), _h('u'), _r('th')]),
      _make('truly', [_r('tr'), _h('u'), _r('ly')]),
      _make('every', [_r('ev'), _h('er'), _r('y')]),
      _make('everyone', [_r('ev'), _h('er'), _r('y'), _r('one')]),
      _make('everything', [_r('ev'), _h('er'), _r('y'), _r('thing')]),
      _make('everywhere', [_r('ev'), _h('er'), _r('y'), _r('where')]),
    ];
  }

  // Heart segment (irregular letters)
  static WordSegment _h(String chars) =>
      WordSegment(chars: chars, modifier: SegmentModifier.heart);

  // Regular segment (no modifier)
  static WordSegment _r(String chars) => WordSegment(chars: chars);

  static SightWord _make(String text, List<WordSegment> segments) => SightWord(
    id: 'ufli_$text',
    displayText: text,
    segments: segments,
    status: WordStatus.practice,
  );
}
