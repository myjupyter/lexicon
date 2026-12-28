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

String foldForSearch(String text) => text
    .toLowerCase()
    .replaceAll('и\u0306', 'й')
    .replaceAll(_ignoredCombiningMarks, '')
    .split('')
    .map((letter) => _replacements[letter] ?? letter)
    .join();

String searchKey(Iterable<String?> values) =>
    values.nonNulls.map(foldForSearch).join('\n');
