import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/categories/view_models/category_form_bloc.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakeCategoryRepository categories;

  CategoryFormBloc form({Category? edited}) {
    categories = FakeCategoryRepository(categories: [?edited]);
    return CategoryFormBloc(
      categories: categories,
      catalog: FakeEmojiCatalog(),
      language: Language.en,
      edited: edited,
    );
  }

  Future<void> send(
    CategoryFormBloc bloc,
    List<CategoryFormEvent> events,
  ) async {
    for (final event in [const CategoryFormStarted(), ...events]) {
      bloc.add(event);
      await pumpEventQueue();
    }
  }

  void chooses(
    String description,
    List<CategoryFormEvent> events,
    EmojiChoice expected, {
    Category? edited,
  }) => blocTest(
    description,
    build: () => form(edited: edited),
    act: (bloc) => send(bloc, events),
    verify: (bloc) => expect(bloc.state.emoji, expected),
  );

  const travel = EmojiChoice(
    offered: ['✈️', '🧳', '🗺️'],
    selected: '✈️',
    suggestedFor: 'travel',
  );

  chooses('offers the defaults without a name', [], const EmojiChoice());

  chooses('selects the first suggestion', const [
    CategoryFormNameChanged('travel'),
  ], travel);

  chooses('returns to no emoji when nothing matches', const [
    CategoryFormNameChanged('travel'),
    CategoryFormNameChanged('qwzx'),
  ], const EmojiChoice());

  chooses('keeps a chosen emoji in the last place after a rename', const [
    CategoryFormNameChanged('travel'),
    CategoryFormEmojiChosen('🧳'),
    CategoryFormNameChanged('qwzx'),
  ], const EmojiChoice(offered: ['📚', '🏠', '🧳'], selected: '🧳'));

  chooses(
    'keeps a chosen emoji where it is while it is suggested',
    const [CategoryFormEmojiChosen('🧳'), CategoryFormNameChanged('travel')],
    const EmojiChoice(
      offered: ['✈️', '🧳', '🗺️'],
      selected: '🧳',
      suggestedFor: 'travel',
    ),
  );

  chooses('keeps no emoji once it is chosen', const [
    CategoryFormEmojiChosen(null),
    CategoryFormNameChanged('travel'),
  ], const EmojiChoice(offered: ['✈️', '🧳', '🗺️'], suggestedFor: 'travel'));

  chooses(
    'keeps the emoji of an edited category',
    const [CategoryFormNameChanged('travel')],
    const EmojiChoice(
      offered: ['✈️', '🧳', '🍕'],
      selected: '🍕',
      suggestedFor: 'travel',
    ),
    edited: const Category(id: 'food', name: 'Food', icon: '🍕'),
  );

  chooses(
    'keeps an edited category without emoji',
    const [CategoryFormNameChanged('travel')],
    const EmojiChoice(offered: ['✈️', '🧳', '🗺️'], suggestedFor: 'travel'),
    edited: const Category(id: 'food', name: 'Food'),
  );

  blocTest(
    'saves the selected emoji',
    build: form,
    act: (bloc) => send(bloc, const [
      CategoryFormNameChanged('travel'),
      CategoryFormSubmitted('travel'),
    ]),
    verify: (bloc) => expect(categories.categories.single.icon, '✈️'),
  );
}
