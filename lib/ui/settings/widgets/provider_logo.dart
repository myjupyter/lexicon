import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/ai_provider.dart';

class ProviderLogo extends StatelessWidget {
  const ProviderLogo(this.provider, {super.key});

  static const _size = 24.0;

  static String assetOf(AiProvider provider) =>
      'assets/images/providers/${provider.id}.png';

  final AiProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.hasCustomAddress) return const Icon(Icons.dns_outlined);
    return Image.asset(
      assetOf(provider),
      width: _size,
      height: _size,
      color: provider.hasMonochromeLogo ? IconTheme.of(context).color : null,
      excludeFromSemantics: true,
    );
  }
}
