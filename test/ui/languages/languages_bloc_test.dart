import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';

import '../../../testing/fakes.dart';

void main() {
  test('sets and clears the level of a language', () async {
    final bloc = LanguagesBloc(fakeLanguages([Language.en, Language.fr]))
      ..add(const LanguagesRequested());
    addTearDown(bloc.close);
    await pumpEventQueue();
    expect(bloc.state.selection!.levels, isEmpty);

    bloc.add(const LanguageLevelSet(Language.fr, LanguageLevel.a2Plus));
    await pumpEventQueue();
    expect(bloc.state.selection!.levels, {Language.fr: LanguageLevel.a2Plus});

    bloc.add(const LanguageLevelSet(Language.fr, null));
    await pumpEventQueue();
    expect(bloc.state.selection!.levels, isEmpty);
  });
}
