import 'package:material_ui/material_ui.dart';

/// Warna identitas NurIlmu (sama dengan mockup).
class AppColors {
  static const green = Color(0xFF0E6B4F);
  static const greenDark = Color(0xFF0A4A37);
  static const gold = Color(0xFFD9A23A);
  static const goldText = Color(0xFF7A5A12);
  static const mint = Color(0xFFE3F1EA);
  static const ground = Color(0xFFF4F6F1);
  static const text = Color(0xFF14231D);
  static const muted = Color(0xFF4A5D55);
  static const line = Color(0xFFDCE3DE);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.ground,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.ground,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.mint,
    ),
  );
}

/// Kartu putih bergaris tipis yang dipakai di banyak layar.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: color == Colors.white
            ? const BorderSide(color: AppColors.line)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Membatasi lebar isi halaman agar tetap nyaman dibaca di layar laptop.
class LebarBaca extends StatelessWidget {
  const LebarBaca({super.key, required this.child, this.maxWidth = 860});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Teks Arab dengan huruf Amiri, rata kanan.
class ArabicText extends StatelessWidget {
  const ArabicText(this.text, {super.key, this.fontSize = 26});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      style: TextStyle(
        fontFamily: 'Amiri',
        fontSize: fontSize,
        height: 2.0,
        // Harakat & tanda waqaf Amiri tinggi: bagi ruang baris sama rata
        // di atas dan bawah agar tidak menimpa teks di atasnya.
        leadingDistribution: TextLeadingDistribution.even,
        color: AppColors.text,
      ),
    );
  }
}
