import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/language_selection.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;

  LanguageRepository repository() => LanguageRepository(preferences);

  setUp(() => preferences = FakePreferences());

  test('nothing is studied until chosen', () async {
    expect(await repository().selection(), const LanguageSelection());
    expect(await repository().hidden(), {Language.en, Language.fr});
  });

  test('the first studied language becomes active', () async {
    await repository().choose({Language.fr, Language.en});

    expect(
      await repository().selection(),
      const LanguageSelection(
        studied: [Language.en, Language.fr],
        active: Language.en,
      ),
    );
  });

  test('the active language persists', () async {
    await repository().choose({Language.en, Language.fr});
    await repository().activate(Language.fr);

    expect((await repository().selection()).active, Language.fr);
  });

  test('hiding the active language activates another', () async {
    await repository().choose({Language.en, Language.fr});
    await repository().activate(Language.fr);

    await repository().choose({Language.en});

    expect(
      await repository().selection(),
      const LanguageSelection(studied: [Language.en], active: Language.en),
    );
    expect(await repository().hidden(), {Language.fr});
  });

  test('keeps at least one studiable language', () async {
    await expectLater(repository().choose({}), throwsArgumentError);
    await expectLater(repository().choose({Language.ru}), throwsArgumentError);
    await repository().choose({Language.en});
    await expectLater(repository().activate(Language.fr), throwsArgumentError);
  });

  test('streams the selection and announces studied set changes', () async {
    final languages = repository();
    final selections = <LanguageSelection>[];
    var studiedChanges = 0;
    languages.changes.listen(selections.add);
    languages.studiedChanges.listen((_) => studiedChanges++);

    await languages.choose({Language.en, Language.fr});
    await languages.activate(Language.fr);
    await pumpEventQueue();

    expect(selections.map((each) => each.active), [Language.en, Language.fr]);
    expect(studiedChanges, 1);
  });

  test('keeps a level per language across restarts', () async {
    await repository().choose({Language.en, Language.fr});

    await repository().setLevel(Language.en, LanguageLevel.b1Plus);
    await repository().setLevel(Language.fr, LanguageLevel.a1);

    expect((await repository().selection()).levels, {
      Language.en: LanguageLevel.b1Plus,
      Language.fr: LanguageLevel.a1,
    });
  });

  test('clears a level', () async {
    await repository().choose({Language.en});
    await repository().setLevel(Language.en, LanguageLevel.c2);

    await repository().setLevel(Language.en, null);

    expect((await repository().selection()).levels, isEmpty);
  });

  test('keeps the level of a hidden language', () async {
    await repository().choose({Language.en, Language.fr});
    await repository().setLevel(Language.fr, LanguageLevel.a2);

    await repository().choose({Language.en});
    expect((await repository().selection()).levels, isEmpty);
    await repository().choose({Language.en, Language.fr});

    expect((await repository().selection()).levels, {
      Language.fr: LanguageLevel.a2,
    });
  });

  test('a level change does not change the studied languages', () async {
    final languages = repository();
    await languages.choose({Language.en});
    final selections = <LanguageSelection>[];
    var studiedChanges = 0;
    languages.changes.listen(selections.add);
    languages.studiedChanges.listen((_) => studiedChanges++);

    await languages.setLevel(Language.en, LanguageLevel.b2);
    await pumpEventQueue();

    expect(selections.single.levels, {Language.en: LanguageLevel.b2});
    expect(studiedChanges, 0);
    await expectLater(
      languages.setLevel(Language.fr, LanguageLevel.b2),
      throwsArgumentError,
    );
  });
}
