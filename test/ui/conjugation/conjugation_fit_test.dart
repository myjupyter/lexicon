import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/languages/fr/conjugation.dart';
import 'package:lexicon/ui/conjugation/widgets/tense_tabs.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

typedef FrenchVerb = ({
  String lemma,
  String auxiliary,
  bool isPronominal,
  String participle,
  Map<String, String> tables,
});

const verbs = <FrenchVerb>[
  (
    lemma: 'avoir',
    auxiliary: 'avoir',
    isPronominal: false,
    participle: 'eu',
    tables: {
      'present': "j'ai,tu as,il a,nous avons,vous avez,ils ont",
      'subjonctif_imparfait':
          "j'eusse,tu eusses,il eût,nous eussions,vous eussiez,ils eussent",
      'imperatif': 'aie,ayons,ayez',
    },
  ),
  (
    lemma: 'être',
    auxiliary: 'avoir',
    isPronominal: false,
    participle: 'été',
    tables: {
      'conditionnel':
          'je serais,tu serais,il serait,nous serions,vous seriez,'
          'ils seraient',
      'subjonctif_present':
          'je sois,tu sois,il soit,nous soyons,vous soyez,ils soient',
      'imperatif': 'sois,soyons,soyez',
    },
  ),
  (
    lemma: 'descendre',
    auxiliary: 'both',
    isPronominal: false,
    participle: 'descendu',
    tables: {
      'present':
          'je descends,tu descends,il descend,nous descendons,'
          'vous descendez,ils descendent',
      'subjonctif_imparfait':
          'je descendisse,tu descendisses,il descendît,nous descendissions,'
          'vous descendissiez,ils descendissent',
      'imperatif': 'descends,descendons,descendez',
    },
  ),
  (
    lemma: 'se souvenir',
    auxiliary: 'être',
    isPronominal: true,
    participle: 'souvenu',
    tables: {
      'imparfait':
          'je me souvenais,tu te souvenais,il se souvenait,'
          'nous nous souvenions,vous vous souveniez,ils se souvenaient',
      'conditionnel':
          'je me souviendrais,tu te souviendrais,il se souviendrait,'
          'nous nous souviendrions,vous vous souviendriez,'
          'ils se souviendraient',
      'imperatif': 'souviens-toi,souvenons-nous,souvenez-vous',
    },
  ),
];

void main() {
  setUpAll(() async {
    final bytes = File('assets/fonts/Nunito.ttf').readAsBytesSync();
    await (FontLoader(
      fontFamily,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  void expectUnbroken(WidgetTester tester, Finder within) {
    final texts = find.descendant(of: within, matching: find.byType(RichText));
    for (final element in texts.evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      expect(
        paragraph.getMinIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(paragraph.size.width + 0.5),
        reason: paragraph.text.toPlainText(),
      );
    }
  }

  testWidgets('keeps both aspect chips on one line on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const cell = WordForm(text: 'go');
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: const Scaffold(
          body: TenseTabs(
            lemma: 'go',
            tenses: [
              Tense(
                tab: 'Present',
                group: 'Simple · Continuous',
                name: 'Simple',
                persons: ['I'],
                cells: [cell],
              ),
              Tense(
                tab: 'Present',
                group: 'Perfect · Continuous',
                name: 'Perfect',
                persons: ['I'],
                cells: [cell],
              ),
            ],
          ),
        ),
      ),
    );

    Rect chip(String label) =>
        tester.getRect(find.widgetWithText(ChoiceChip, label));
    expect(chip('Perfect · Continuous').top, chip('Simple · Continuous').top);
  });

  for (final verb in verbs) {
    testWidgets('fits the tables of ${verb.lemma} on a phone', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final tenses = const FrenchConjugation().build(
        lemma: verb.lemma,
        details: GroupDetails(
          attributes: {
            'auxiliary': verb.auxiliary,
            'pronominal': verb.isPronominal ? 'yes' : 'no',
          },
          forms: {'past_participle': WordForm(text: verb.participle)},
        ),
        fetched: {
          for (final MapEntry(:key, :value) in verb.tables.entries)
            key: [for (final text in value.split(',')) WordForm(text: text)],
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(Brightness.light),
          home: Scaffold(
            body: TenseTabs(lemma: verb.lemma, tenses: tenses),
          ),
        ),
      );

      for (final tab in {for (final tense in tenses) tense.tab}) {
        await tester.tap(find.widgetWithText(Tab, tab));
        await tester.pumpAndSettle();
        final label = tester.renderObject<RenderParagraph>(find.text(tab));
        expect(
          label.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(label.size.width + 0.5),
          reason: tab,
        );
        final groups = {
          for (final tense in tenses)
            if (tense.tab == tab) tense.group,
        };
        for (final group in groups) {
          if (groups.length > 1) {
            await tester.tap(find.widgetWithText(ChoiceChip, group));
            await tester.pumpAndSettle();
          }
          final table = tester.getRect(find.byType(Table));
          expect(table.left, 16);
          expect(table.right, 374);
          expectUnbroken(tester, find.byType(Table));
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
