import 'package:lexicon/domain/models/language.dart';

enum AnswerCheck { correct, accentOnly, wrong }

final _apostrophes = RegExp('[’‘ʼ′`´]');
final _spaces = RegExp(r'\s+');
final _frenchArticle = RegExp(
  r"^(?:(?:le|la|les|un|une|des|du|de la)\s+|(?:de )?l'\s*)",
);
final _combiningMarks = RegExp('[\u0300-\u036f]');
const _accented = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
const _plain = 'aaaaaaceeeeiiiinooooouuuuyy';

String normalizeApostrophes(String text) =>
    text.toLowerCase().replaceAll(_apostrophes, "'");

String normalizeAnswer(String text) =>
    normalizeApostrophes(text).trim().replaceAll(_spaces, ' ');

String withoutArticle(String text, Language language) =>
    language == Language.fr ? text.replaceFirst(_frenchArticle, '') : text;

String _withoutDiacritics(String text) =>
    text.replaceAll(_combiningMarks, '').split('').map((letter) {
      final index = _accented.indexOf(letter);
      return index < 0 ? letter : _plain[index];
    }).join();

AnswerCheck checkAnswer(
  String input, {
  required String answer,
  required Language language,
}) {
  final expected = normalizeAnswer(answer);
  final typed = normalizeAnswer(input);
  final candidates = {typed, withoutArticle(typed, language)};
  if (candidates.contains(expected)) return AnswerCheck.correct;
  if (language != Language.fr) return AnswerCheck.wrong;
  final folded = _withoutDiacritics(expected);
  return candidates.map(_withoutDiacritics).contains(folded)
      ? AnswerCheck.accentOnly
      : AnswerCheck.wrong;
}
