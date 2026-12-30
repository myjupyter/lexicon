import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';

class LanguageFlag extends StatelessWidget {
  const LanguageFlag(this.language, {super.key, this.width = 24});

  static const _heightRatio = 2 / 3;

  final Language language;
  final double width;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width / 12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width / 12),
        child: CustomPaint(
          size: Size(width, width * _heightRatio),
          painter: _FlagPainter(language),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.language);

  static const _white = Color(0xFFFFFFFF);
  static const _usRed = Color(0xFFB22234);
  static const _usBlue = Color(0xFF3C3B6E);
  static const _frenchBlue = Color(0xFF0055A4);
  static const _frenchRed = Color(0xFFEF4135);
  static const _russianBlue = Color(0xFF0039A6);
  static const _russianRed = Color(0xFFD52B1E);

  final Language language;

  @override
  void paint(Canvas canvas, Size size) => switch (language) {
    Language.en => _paintAmerican(canvas, size),
    Language.fr => _paintColumns(canvas, size, const [
      _frenchBlue,
      _white,
      _frenchRed,
    ]),
    Language.ru => _paintRows(canvas, size, const [
      _white,
      _russianBlue,
      _russianRed,
    ]),
  };

  void _paintAmerican(Canvas canvas, Size size) {
    _paintRows(canvas, size, [
      for (var stripe = 0; stripe < 13; stripe++)
        stripe.isEven ? _usRed : _white,
    ]);
    final canton = Size(size.width * 0.4, size.height * 7 / 13);
    canvas.drawRect(Offset.zero & canton, Paint()..color = _usBlue);
    final star = Paint()..color = _white;
    for (var row = 0; row < 9; row++) {
      for (var column = row % 2; column < 11; column += 2) {
        canvas.drawCircle(
          Offset(
            canton.width * (column + 1) / 12,
            canton.height * (row + 1) / 10,
          ),
          canton.height / 28,
          star,
        );
      }
    }
  }

  void _paintColumns(Canvas canvas, Size size, List<Color> colors) {
    final width = size.width / colors.length;
    for (final (index, color) in colors.indexed) {
      canvas.drawRect(
        Rect.fromLTWH(width * index, 0, width, size.height),
        Paint()..color = color,
      );
    }
  }

  void _paintRows(Canvas canvas, Size size, List<Color> colors) {
    final height = size.height / colors.length;
    for (final (index, color) in colors.indexed) {
      canvas.drawRect(
        Rect.fromLTWH(0, height * index, size.width, height),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) =>
      oldDelegate.language != language;
}
