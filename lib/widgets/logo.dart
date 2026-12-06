import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// Logo NurIlmu (buku terbuka + bintang 8 sudut), digambar langsung
/// dari bentuk yang sama dengan assets/logo/nurilmu-logo.svg.
class NurIlmuLogo extends StatelessWidget {
  const NurIlmuLogo({super.key, this.size = 48, this.withBackground = true});

  final double size;
  final bool withBackground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo NurIlmu',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _LogoPainter(withBackground),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.withBackground);

  final bool withBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 120;
    canvas.scale(k);

    if (withBackground) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 120, 120),
          const Radius.circular(30),
        ),
        Paint()..color = AppColors.green,
      );
    }

    final left = Path()
      ..moveTo(60, 94)
      ..cubicTo(48, 86, 34, 84, 22, 86)
      ..lineTo(22, 48)
      ..cubicTo(34, 46, 48, 48, 60, 56)
      ..close();
    final right = Path()
      ..moveTo(60, 94)
      ..cubicTo(72, 86, 86, 84, 98, 86)
      ..lineTo(98, 48)
      ..cubicTo(86, 46, 72, 48, 60, 56)
      ..close();
    canvas.drawPath(left, Paint()..color = Colors.white);
    canvas.drawPath(right, Paint()..color = AppColors.mint);

    final gold = Paint()..color = AppColors.gold;
    const square = Rect.fromLTWH(51, 17, 18, 18);
    canvas.drawRect(square, gold);
    canvas.save();
    canvas.translate(60, 26);
    canvas.rotate(0.785398); // 45 derajat
    canvas.translate(-60, -26);
    canvas.drawRect(square, gold);
    canvas.restore();

    canvas.drawCircle(
      const Offset(60, 26),
      4.5,
      Paint()..color = withBackground ? AppColors.green : AppColors.green,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) =>
      oldDelegate.withBackground != withBackground;
}
