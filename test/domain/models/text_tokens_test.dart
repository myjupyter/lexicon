import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/text_tokens.dart';

void main() {
  List<String> words(String text) => [
    for (final token in tokenize(text)) token.text,
  ];

  test('splits English into words without punctuation', () {
    expect(words('"Don\'t stop," she said (twice) — 2 times!'), [
      "Don't",
      'stop',
      'she',
      'said',
      'twice',
      '2',
      'times',
    ]);
  });

  test('keeps French elision and hyphens inside a word', () {
    expect(words('L’homme n\'a-t-il pas vu l\'arc-en-ciel ?'), [
      'L’homme',
      "n'a-t-il",
      'pas',
      'vu',
      "l'arc-en-ciel",
    ]);
  });

  test('keeps combining accents inside a word', () {
    expect(words('e\u0301cole'), ['e\u0301cole']);
  });

  test('separates words at line breaks and leading marks', () {
    expect(words('first\nsecond\r\n-third- \'quoted\''), [
      'first',
      'second',
      'third',
      'quoted',
    ]);
  });

  test('joins separated words in the order of the text', () {
    const text = 'He gave it up.';
    final tokens = tokenize(text);

    final expression = SelectedExpression.of([tokens[3], tokens[1]]);

    expect(expression.text, 'gave up');
    expect(expression.spans, const [WordSpan(3, 7), WordSpan(11, 13)]);
    expect(
      [
        for (final span in expression.spans)
          text.substring(span.start, span.end),
      ],
      ['gave', 'up'],
    );
  });
}
