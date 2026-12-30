import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _forbidden = ['FontWeight.', 'BorderRadius.circular', 'Radius.circular'];

const _exceptions = [
  (
    file: 'lib/ui/from_text/widgets/selectable_words.dart',
    code: 'BorderRadius.circular(size.radius)',
    reason: 'the radius is computed from the word size',
  ),
  (
    file: 'lib/ui/word_details/widgets/highlighted_text.dart',
    code: 'Radius.circular(6)',
    reason: 'the word mark is painted by hand',
  ),
  (
    file: 'lib/ui/practice/widgets/session_summary_view.dart',
    code: 'BorderRadius.circular(4)',
    reason: 'the share bar is thinner than any control',
  ),
];

void main() {
  test('widgets take font weights and radii from ui/core', () {
    final unused = {..._exceptions};
    final found = <String>[];
    final sources = Directory('lib/ui')
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => (path: file.path.replaceAll(r'\', '/'), file: file))
        .where((source) => source.path.endsWith('.dart'))
        .where((source) => !source.path.startsWith('lib/ui/core/'));

    for (final (:path, :file) in sources) {
      for (final (index, line) in file.readAsLinesSync().indexed) {
        if (!_forbidden.any(line.contains)) continue;
        final allowed = _exceptions.where(
          (each) => each.file == path && line.contains(each.code),
        );
        if (allowed.isEmpty) {
          found.add('$path:${index + 1}: ${line.trim()}');
        } else {
          unused.removeAll(allowed);
        }
      }
    }

    expect(found, isEmpty, reason: 'Name the style or radius in lib/ui/core');
    expect(unused, isEmpty, reason: 'Remove exceptions that match nothing');
  });
}
