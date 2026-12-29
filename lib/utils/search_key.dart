const _lettersByReplacement = {
  'a': 'àáâãäåāăą',
  'c': 'çćĉċč',
  'd': 'ď',
  'e': 'èéêëēĕėęě',
  'g': 'ĝğġģ',
  'h': 'ĥ',
  'i': 'ìíîïĩīĭįı',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľ',
  'n': 'ñńņň',
  'o': 'òóôõöōŏő',
  'r': 'ŕŗř',
  's': 'śŝşš',
  't': 'ţť',
  'u': 'ùúûüũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
  'oe': 'œ',
  'ae': 'æ',
  'е': 'ё',
  "'": '’',
};

final _replacements = {
  for (final MapEntry(key: replacement, value: letters)
      in _lettersByReplacement.entries)
    for (final letter in letters.split('')) letter: replacement,
};

final _ignoredCombiningMarks = RegExp('[\u0300\u0301\u0302\u0308\u0327]');
final _combiningMark = RegExp('[\u0300\u0301\u0302\u0306\u0308\u0327]');

typedef MatchRange = ({int start, int end});

String foldForSearch(String text) => text
    .toLowerCase()
    .replaceAll('и\u0306', 'й')
    .replaceAll(_ignoredCombiningMarks, '')
    .split('')
    .map((letter) => _replacements[letter] ?? letter)
    .join();

String searchKey(Iterable<String?> values) =>
    values.nonNulls.map(foldForSearch).join('\n');

List<MatchRange> findMatches(String text, String query) {
  final needle = foldForSearch(query.trim());
  if (needle.isEmpty) return const [];
  final (folded, sources) = _foldWithSources(text);
  final matches = <MatchRange>[];
  for (
    var at = folded.indexOf(needle);
    at >= 0;
    at = folded.indexOf(needle, at + needle.length)
  ) {
    final start = sources[at].start;
    final end = sources[at + needle.length - 1].end;
    if (matches.isNotEmpty && start < matches.last.end) {
      matches.last = (start: matches.last.start, end: end);
    } else {
      matches.add((start: start, end: end));
    }
  }
  return matches;
}

(String, List<MatchRange>) _foldWithSources(String text) {
  final folded = StringBuffer();
  final sources = <MatchRange>[];
  var start = 0;
  while (start < text.length) {
    var end = start + 1;
    while (end < text.length && _combiningMark.hasMatch(text[end])) {
      end++;
    }
    final piece = foldForSearch(text.substring(start, end));
    folded.write(piece);
    sources.addAll(List.filled(piece.length, (start: start, end: end)));
    start = end;
  }
  return (folded.toString(), sources);
}
