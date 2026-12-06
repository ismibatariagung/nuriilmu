import 'package:material_ui/material_ui.dart';

class Kelas {
  const Kelas({
    required this.id,
    required this.nama,
    required this.tingkat,
    this.jumlahSiswa = 0,
  });

  final int id;
  final String nama;
  final int tingkat;
  final int jumlahSiswa;

  String get fase => tingkat == 10 ? 'Fase E' : 'Fase F';

  factory Kelas.fromMap(Map<String, Object?> m) => Kelas(
    id: m['id'] as int,
    nama: m['nama'] as String,
    tingkat: m['tingkat'] as int,
    jumlahSiswa: (m['jumlah_siswa'] as int?) ?? 0,
  );
}

class Siswa {
  const Siswa({
    required this.id,
    required this.kelasId,
    required this.noAbsen,
    required this.nama,
    this.nis,
  });

  final int id;
  final int kelasId;
  final int noAbsen;
  final String nama;
  final String? nis;

  factory Siswa.fromMap(Map<String, Object?> m) => Siswa(
    id: m['id'] as int,
    kelasId: m['kelas_id'] as int,
    noAbsen: (m['no_absen'] as int?) ?? 0,
    nama: m['nama'] as String,
    nis: m['nis'] as String?,
  );
}

enum StatusAbsen {
  hadir('H', 'Hadir', Color(0xFF0E6B4F), Colors.white),
  izin('I', 'Izin', Color(0xFF1F5F8B), Colors.white),
  sakit('S', 'Sakit', Color(0xFFB7851F), Color(0xFF14231D)),
  alfa('A', 'Alfa', Color(0xFFB4400A), Colors.white);

  const StatusAbsen(this.kode, this.label, this.warna, this.warnaTeks);

  final String kode;
  final String label;
  final Color warna;
  final Color warnaTeks;

  /// Warna teks yang cukup gelap untuk dibaca di atas latar terang.
  Color get warnaGelap => switch (this) {
    hadir => const Color(0xFF0A4A37),
    izin => const Color(0xFF1F4B6E),
    sakit => const Color(0xFF6B4E0E),
    alfa => const Color(0xFF9A3412),
  };

  static StatusAbsen dariKode(String kode) =>
      values.firstWhere((s) => s.kode == kode, orElse: () => hadir);
}

class RekapSiswa {
  const RekapSiswa({
    required this.siswa,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alfa,
  });

  final Siswa siswa;
  final int hadir;
  final int izin;
  final int sakit;
  final int alfa;

  int get total => hadir + izin + sakit + alfa;

  /// Persentase hadir dari pertemuan yang tercatat; null bila belum ada data.
  double? get persenHadir => total == 0 ? null : hadir / total * 100;
}
