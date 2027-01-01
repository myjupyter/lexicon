import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';

const hiddenWord = '…';

typedef UsedSense = ({WordGroup group, WordSense sense});

UsedSense? usedSense(Word word, List<ContextLink> links) =>
    _markedSense(word, links) ?? _firstSense(word);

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

UsedSense? _markedSense(Word word, List<ContextLink> links) {
  for (final ContextLink(:senseId) in links) {
    for (final group in word.groups) {
      for (final sense in group.senses ?? const <WordSense>[]) {
        if (sense.id == senseId) return (group: group, sense: sense);
      }
    }
  }
  return null;
}

UsedSense? _firstSense(Word word) {
  for (final group in word.groups) {
    if (group.senses case [final first, ...]) {
      return (group: group, sense: first);
    }
  }
  return null;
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
