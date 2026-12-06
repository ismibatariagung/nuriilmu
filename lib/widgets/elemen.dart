import 'package:material_ui/material_ui.dart';

/// Warna & ikon khas tiap elemen PAI agar daftar materi mudah dikenali.
class GayaElemen {
  const GayaElemen(this.warna, this.latar, this.ikon, this.singkat);

  /// Warna utama (cukup gelap untuk teks di atas [latar] dan di atas putih).
  final Color warna;

  /// Warna latar lembut.
  final Color latar;
  final IconData ikon;
  final String singkat;

  static GayaElemen dari(String elemen) {
    final e = elemen.toLowerCase();
    if (e.contains("qur")) return _quran;
    if (e.contains('akidah')) return _akidah;
    if (e.contains('akhlak')) return _akhlak;
    if (e.contains('fikih')) return _fikih;
    if (e.contains('sejarah')) return _sejarah;
    return _quran;
  }

  static const _quran = GayaElemen(
    Color(0xFF0E6B4F),
    Color(0xFFE3F1EA),
    Icons.menu_book,
    "Al-Qur'an Hadis",
  );
  static const _akidah = GayaElemen(
    Color(0xFF1F5F8B),
    Color(0xFFE1ECF5),
    Icons.auto_awesome,
    'Akidah',
  );
  static const _akhlak = GayaElemen(
    Color(0xFFA23B5C),
    Color(0xFFF8E3EA),
    Icons.favorite,
    'Akhlak',
  );
  static const _fikih = GayaElemen(
    Color(0xFF7A5A12),
    Color(0xFFFBF1DC),
    Icons.mosque,
    'Fikih',
  );
  static const _sejarah = GayaElemen(
    Color(0xFF5B3E96),
    Color(0xFFECE6F6),
    Icons.history_edu,
    'Sejarah Peradaban',
  );
}
