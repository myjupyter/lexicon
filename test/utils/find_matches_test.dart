import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/utils/search_key.dart';

void main() {
  List<String> marked(String text, String query) => [
    for (final match in findMatches(text, query))
      text.substring(match.start, match.end),
  ];

  for (final (name, text, query, expected) in [
    ('ignores case', 'Apple', 'aP', ['Ap']),
    ('ignores diacritics', 'école', 'ecole', ['école']),
    ('keeps a separate combining mark', 'e\u0301cole', 'ec', ['e\u0301c']),
    ('keeps a trailing combining mark', 'cafe\u0301', 'fe', ['fe\u0301']),
    ('matches ё by е', 'ёлка', 'ел', ['ёл']),
    ('matches œ by oe', 'sœur', 'oeu', ['œu']),
    ('marks œ whole for a half of it', 'sœur', 'e', ['œ']),
    ('matches й in either form', 'мои\u0306', 'ой', ['ои\u0306']),
    ('does not match й by и', 'йод', 'и', <String>[]),
    ('does not match a composed й by и', 'и\u0306од', 'и', <String>[]),
    ('finds every repeat', 'banana', 'an', ['an', 'an']),
    ('does not overlap repeats', 'aaa', 'aa', ['aa']),
    ('trims the query', 'run', ' ru ', ['ru']),
    ('marks nothing for a blank query', 'run', '  ', <String>[]),
    ('marks nothing without a match', 'run', 'z', <String>[]),
  ]) {
    test(name, () => expect(marked(text, query), expected));
  }
}
