import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/text_draft.dart';

import '../../../testing/fakes.dart';

void main() {
  const draft = TextDraft(
    text: 'He gave it up.',
    confirmedText: 'He gave it up.',
    items: [
      {1, 3},
    ],
    open: {0},
    translation: (text: 'Он сдался.', native: Language.ru),
    isSelecting: true,
  );

  late FakePreferences preferences;
  late DraftRepository drafts;

  setUp(() {
    preferences = FakePreferences();
    drafts = DraftRepository(preferences);
  });

  test('loads what was saved, also after a restart', () async {
    await drafts.saveWord(Language.en, 'oven');
    await drafts.saveTextDraft(Language.en, draft);

    final reopened = DraftRepository(preferences);

    expect(await reopened.word(Language.en), 'oven');
    expect(await reopened.textDraft(Language.en), draft);
  });

  test('forgets cleared drafts', () async {
    await drafts.saveWord(Language.en, 'oven');
    await drafts.saveTextDraft(Language.en, draft);

    await drafts.saveWord(Language.en, '');
    await drafts.saveTextDraft(Language.en, const TextDraft());

    expect(preferences.values, isEmpty);
    expect(await drafts.word(Language.en), '');
    expect(await drafts.textDraft(Language.en), const TextDraft());
  });

  test('keeps each language apart', () async {
    await drafts.saveWord(Language.en, 'oven');
    await drafts.saveTextDraft(Language.en, draft);

    expect(await drafts.word(Language.fr), '');
    expect(await drafts.textDraft(Language.fr), const TextDraft());
  });

  test('reads the last of the writes not yet finished', () async {
    final writes = [
      for (final word in ['o', 'ov', 'ove']) drafts.saveWord(Language.en, word),
    ];

    expect(await drafts.word(Language.en), 'ove');
    await Future.wait(writes);
  });

  for (final damaged in ['{', '[]', '{"text": 1}']) {
    test('treats the damaged entry $damaged as empty', () async {
      preferences.values['draft_text_en'] = damaged;

      expect(await drafts.textDraft(Language.en), const TextDraft());
    });
  }
}
