import 'package:material_ui/material_ui.dart';

/// Decorative culturally-inspired header band: a teal→amber gradient with a
/// subtle diamond (bandhani/tile-like) pattern. Purely decorative —
/// excluded from semantics so screen readers skip it.
class CulturalBand extends StatelessWidget {
  const CulturalBand({super.key, this.height = 72});

  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary,
                Color.lerp(scheme.primary, scheme.secondary, 0.55)!,
                scheme.secondary,
              ],
            ),
          ),
          child: CustomPaint(
            painter: _DiamondPatternPainter(),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _DiamondPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    const step = 28.0;
    const r = 8.0;
    for (var y = -step; y < size.height + step; y += step) {
      for (var x = -step; x < size.width + step; x += step) {
        final cx = x + ((y ~/ step).isEven ? 0.0 : step / 2);
        final path = Path()
          ..moveTo(cx, y - r)
          ..lineTo(cx + r, y)
          ..lineTo(cx, y + r)
          ..lineTo(cx - r, y)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawCircle(
          Offset(cx, y),
          1.6,
          paint..style = PaintingStyle.fill,
        );
        paint.style = PaintingStyle.stroke;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
