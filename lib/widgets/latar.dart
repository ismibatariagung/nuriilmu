import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// Menggambar satu bintang 8 sudut (dua persegi bertumpuk) bergaris tipis.
void _gambarBintang(Canvas canvas, Offset c, double sisi, Paint paint) {
  final kotak = Rect.fromCenter(center: Offset.zero, width: sisi, height: sisi);
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.drawRect(kotak, paint);
  canvas.rotate(math.pi / 4);
  canvas.drawRect(kotak, paint);
  canvas.restore();
}

/// Ornamen bintang besar seperti di splash screen: dua bintang bertumpuk
/// di dalam lingkaran.
class OrnamenBintangPainter extends CustomPainter {
  const OrnamenBintangPainter({this.warna = Colors.white, this.alpha = 0.07});

  final Color warna;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = warna.withValues(alpha: alpha);
    for (final skala in [1.0, 0.78]) {
      _gambarBintang(canvas, c, size.width * 0.62 * skala, paint);
    }
    canvas.drawCircle(c, size.width * 0.47, paint);
  }

  @override
  bool shouldRepaint(OrnamenBintangPainter old) =>
      old.warna != warna || old.alpha != alpha;
}

/// Kartu hijau berornamen bintang (gaya splash screen) untuk bagian atas halaman.
class KartuHijau extends StatelessWidget {
  const KartuHijau({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(
            top: -90,
            right: -90,
            child: IgnorePointer(
              child: CustomPaint(
                size: Size.square(280),
                painter: OrnamenBintangPainter(alpha: 0.10),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

/// Pola bintang 8 sudut berulang yang sangat samar, untuk latar halaman.
class _PolaPainter extends CustomPainter {
  const _PolaPainter({
    required this.warna,
    required this.alpha,
    required this.jarak,
  });

  final Color warna;
  final double alpha;
  final double jarak;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = warna.withValues(alpha: alpha);
    final titik = Paint()..color = warna.withValues(alpha: alpha * 1.4);
    final sisi = jarak * 0.36;
    var baris = 0;
    for (var y = 0.0; y < size.height + jarak; y += jarak * 0.5, baris++) {
      // Baris selang-seling digeser setengah jarak → pola belah ketupat.
      final geser = baris.isOdd ? jarak / 2 : 0.0;
      for (var x = -jarak + geser; x < size.width + jarak; x += jarak) {
        if (baris.isEven) {
          _gambarBintang(canvas, Offset(x, y), sisi, paint);
        } else {
          canvas.drawCircle(Offset(x, y), 1.6, titik);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PolaPainter old) =>
      old.warna != warna || old.alpha != alpha || old.jarak != jarak;
}

/// Latar halaman: warna krem + pola bintang samar, ditambah ornamen bintang
/// besar di pojok kanan atas dan kiri bawah (mengikuti gaya splash screen).
class LatarOrnamen extends StatelessWidget {
  const LatarOrnamen({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.ground,
      child: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PolaPainter(
                  warna: AppColors.green,
                  alpha: 0.055,
                  jarak: 64,
                ),
              ),
            ),
          ),
          const Positioned(
            top: -120,
            right: -120,
            child: IgnorePointer(
              child: CustomPaint(
                size: Size.square(360),
                painter: OrnamenBintangPainter(
                  warna: AppColors.green,
                  alpha: 0.10,
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: -140,
            left: -140,
            child: IgnorePointer(
              child: CustomPaint(
                size: Size.square(380),
                painter: OrnamenBintangPainter(
                  warna: AppColors.green,
                  alpha: 0.08,
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
