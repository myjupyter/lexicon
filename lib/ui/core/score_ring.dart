import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/theme.dart';

enum ScoreRingSize {
  small(28),
  large(48);

  const ScoreRingSize(this.diameter);

  final double diameter;
}

class ScoreRing extends StatelessWidget {
  const ScoreRing(
    this.score, {
    super.key,
    required this.goal,
    this.isLearned = false,
    this.size = ScoreRingSize.small,
  });

  static const _maxScore = 10;

  final int score;
  final int goal;
  final bool isLearned;
  final ScoreRingSize size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = switch (score) {
      _ when isLearned => colors.scoreFull,
      <= 3 => colors.scoreLow,
      <= 7 => colors.scoreMiddle,
      _ => colors.scoreHigh,
    };
    final isLarge = size == ScoreRingSize.large;
    return Semantics(
      label: 'Score $score of $_maxScore${isLearned ? ', learned' : ''}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size.diameter,
        child: isLearned
            ? DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(
                  Icons.check,
                  color: colors.onPrimary,
                  size: size.diameter * 0.6,
                ),
              )
            : CustomPaint(
                painter: ScoreRingPainter(
                  fraction: min(score / goal, 1),
                  color: color,
                  track: colors.outline,
                ),
                child: Center(
                  child: Text(
                    '$score',
                    textScaler: TextScaler.noScaling,
                    style: isLarge ? theme.sectionStyle : theme.scoreStyle,
                  ),
                ),
              ),
      ),
    );
  }
}

@visibleForTesting
class ScoreRingPainter extends CustomPainter {
  const ScoreRingPainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  static const _stroke = 3.0;

  final double fraction;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = track;
    canvas.drawArc(bounds, 0, 2 * pi, false, paint);
    if (fraction == 0) return;
    canvas.drawArc(
      bounds,
      -pi / 2,
      2 * pi * fraction,
      false,
      paint
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(ScoreRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}
