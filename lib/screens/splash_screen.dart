import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../widgets/latar.dart';
import '../widgets/logo.dart';
import 'home_shell.dart';

/// Splash screen beranimasi.
///
/// Logo diletakkan tepat di tengah layar dengan ukuran yang mendekati splash
/// bawaan Android (flutter_native_splash), sehingga saat Flutter mengambil
/// alih logo tidak terlihat "meloncat". Setelah itu nama aplikasi muncul
/// perlahan di bawahnya.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2600),
  });

  final Duration duration;

  /// Ukuran kotak logo; mendekati ukuran logo di splash bawaan Android 12+.
  static const double logoSize = 148;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  late final AnimationController _putar = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  // Logo "bernapas" sedikit agar terasa hidup, tanpa menghilang.
  late final Animation<double> _logoScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.06,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.06,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 1,
    ),
  ]).animate(CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.5)));

  late final Animation<double> _ornamen = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
  );
  late final Animation<double> _judul = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.3, 0.75, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _arab = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.45, 0.9, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _bawah = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _lanjut);
  }

  void _lanjut() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const HomeShell(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _putar.dispose();
    super.dispose();
  }

  Widget _muncul(Animation<double> a, Widget child, {double geser = 16}) {
    return AnimatedBuilder(
      animation: a,
      builder: (_, c) => Opacity(
        opacity: a.value,
        child: Transform.translate(
          offset: Offset(0, geser * (1 - a.value)),
          child: c,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    const logo = SplashScreen.logoSize;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.green,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.green,
        body: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ornamen bintang 8 sudut yang berputar pelan di belakang logo.
              Center(
                child: FadeTransition(
                  opacity: _ornamen,
                  child: RotationTransition(
                    turns: _putar,
                    child: const CustomPaint(
                      size: Size.square(260),
                      painter: OrnamenBintangPainter(),
                    ),
                  ),
                ),
              ),

              // Logo tepat di tengah layar.
              Center(
                child: ScaleTransition(
                  scale: _logoScale,
                  child: const NurIlmuLogo(size: logo, withBackground: false),
                ),
              ),

              // Nama aplikasi di bawah logo: dihitung dari titik tengah layar
              // (bagian bawah buku ada di ±0,28 × ukuran logo di bawah tengah).
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) => Padding(
                    padding: EdgeInsets.only(
                      top: box.maxHeight / 2 + logo * 0.28 + 28,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _muncul(
                            _judul,
                            const Text(
                              'NurIlmu',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                          ),
                          _muncul(
                            _arab,
                            const Text(
                              'نُورُ الْعِلْمِ',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 26,
                                color: AppColors.gold,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bagian bawah: indikator memuat + keterangan.
              Positioned(
                left: 24,
                right: 24,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: _muncul(
                      _bawah,
                      geser: 8,
                      const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.mint,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Pendidikan Agama Islam & Budi Pekerti',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Kelas 10–12 · Kurikulum Merdeka',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.mint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
