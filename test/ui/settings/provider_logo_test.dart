import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/ui/settings/widgets/provider_logo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final provider in aiProviders.where((each) => !each.hasCustomAddress)) {
    test('${provider.name} has a bundled logo', () async {
      final logo = await rootBundle.load(ProviderLogo.assetOf(provider));

      expect(logo.lengthInBytes, isPositive);
    });
  }
}
