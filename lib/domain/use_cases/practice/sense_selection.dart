import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';

const hiddenWord = '…';

typedef UsedSense = ({WordGroup group, WordSense sense});

List<UsedSense> sensesOf(Word word) => [
  for (final group in word.groups)
    for (final sense in group.senses ?? const <WordSense>[])
      (group: group, sense: sense),
];

UsedSense? senseById(Word word, String senseId) =>
    sensesOf(word).where((used) => used.sense.id == senseId).firstOrNull;

String senseClue(
  Word word,
  UsedSense used, {
  List<String> alsoHidden = const [],
}) {
  final (:group, :sense) = used;
  return _hide(
    sense.translations.isEmpty ? sense.meaning : sense.translations.join(', '),
    [
      word.headword,
      word.enteredWord,
      ...?group.details?.forms.values.map((form) => form.text),
      ...alsoHidden,
    ],
  );
}

String _hide(String text, List<String> forms) {
  final alternatives =
      forms.where((form) => form.trim().isNotEmpty).toSet().toList()
        ..sort((a, b) => b.length.compareTo(a.length));
  final pattern = alternatives
      .map((form) => RegExp.escape(form).replaceAll(RegExp("['’]"), "['’]"))
      .join('|');
  return text.replaceAll(
    RegExp(
      '(?<![\\p{L}\\p{M}])(?:$pattern)(?![\\p{L}\\p{M}])',
      caseSensitive: false,
      unicode: true,
    ),
    hiddenWord,
  );
}
