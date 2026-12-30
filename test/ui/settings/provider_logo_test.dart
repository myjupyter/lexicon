import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/ui/settings/widgets/provider_logo.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final provider in aiProviders.where((each) => !each.hasCustomAddress)) {
    test('${provider.name} has a bundled logo', () async {
      final logo = await rootBundle.load(ProviderLogo.assetOf(provider));

      expect(logo.lengthInBytes, isPositive);
    });
  }

  testWidgets('tints only a monochrome logo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            ProviderLogo(openAiProvider),
            ProviderLogo(geminiProvider),
          ],
        ),
      ),
    );

    final colors = [
      for (final image in tester.widgetList<Image>(find.byType(Image)))
        image.color,
    ];

    expect(colors, [isNotNull, isNull]);
  });
}
