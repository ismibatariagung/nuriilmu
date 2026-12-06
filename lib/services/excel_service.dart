import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../data/models.dart';
import '../utils/platform.dart';

class ExcelService {
  /// Membuat berkas Excel rekap absensi lalu membuka menu bagikan
  /// (WhatsApp, Drive, email, dll.).
  static Future<String?> eksporRekap({
    required Kelas kelas,
    required String periode,
    required int pertemuan,
    required List<RekapSiswa> data,
  }) async {
    final excel = xl.Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    excel.rename(defaultSheet, 'Rekap');
    final sheet = excel['Rekap'];

    xl.TextCellValue t(String s) => xl.TextCellValue(s);

    sheet.appendRow([t('Rekap Absensi PAI & Budi Pekerti')]);
    sheet.appendRow([t('Kelas'), t(kelas.nama)]);
    sheet.appendRow([t('Periode'), t(periode)]);
    sheet.appendRow([t('Jumlah pertemuan'), xl.IntCellValue(pertemuan)]);
    sheet.appendRow([]);
    sheet.appendRow([
      t('No'),
      t('NIS'),
      t('Nama'),
      t('Hadir'),
      t('Izin'),
      t('Sakit'),
      t('Alfa'),
      t('% Hadir'),
    ]);
    for (final r in data) {
      final persen = r.persenHadir;
      sheet.appendRow([
        xl.IntCellValue(r.siswa.noAbsen),
        t(r.siswa.nis ?? ''),
        t(r.siswa.nama),
        xl.IntCellValue(r.hadir),
        xl.IntCellValue(r.izin),
        xl.IntCellValue(r.sakit),
        xl.IntCellValue(r.alfa),
        persen == null
            ? t('-')
            : xl.DoubleCellValue(double.parse(persen.toStringAsFixed(1))),
      ]);
    }
    sheet.setColumnWidth(2, 32);

    final bytes = excel.encode();
    if (bytes == null) throw Exception('Gagal membuat berkas Excel');

    final aman = '${kelas.nama}_$periode'.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]+'),
      '_',
    );
    return _keluarkan(
      Uint8List.fromList(bytes),
      'Rekap_Absensi_$aman.xlsx',
      'Rekap absensi PAI ${kelas.nama} — $periode',
    );
  }

  /// Di laptop: dialog "Simpan sebagai". Di HP: menu bagikan.
  /// Mengembalikan pesan untuk ditampilkan, atau null bila dibatalkan.
  static Future<String?> _keluarkan(
    Uint8List bytes,
    String namaBerkas,
    String teks,
  ) async {
    if (isDesktop) {
      final uri = await FilePicker.saveFile(
        fileName: namaBerkas,
        bytes: bytes,
        dialogTitle: 'Simpan $namaBerkas',
      );
      if (uri == null) return null;
      final path = uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
      return 'Tersimpan di $path';
    }
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, namaBerkas));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: teks),
    );
    return null;
  }

  /// Memilih berkas .xlsx berisi daftar siswa. Kolom yang dikenali:
  /// "Nama" (wajib) dan "NIS" (opsional). Bila tidak ada baris judul,
  /// kolom berisi teks terpanjang dianggap sebagai nama.
  /// Mengembalikan null bila guru membatalkan.
  static Future<List<({String nama, String? nis})>?> pilihDaftarSiswa() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (files.isEmpty) return null;
    final bytes = await files.first.readAsBytes();
    return bacaDaftarSiswa(bytes);
  }

  static List<({String nama, String? nis})> bacaDaftarSiswa(List<int> bytes) {
    final excel = xl.Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) return [];
    final rows = excel.tables.values.first.rows
        .map((r) => r.map((c) => c?.value?.toString().trim() ?? '').toList())
        .where((r) => r.any((v) => v.isNotEmpty))
        .toList();
    if (rows.isEmpty) return [];

    var namaCol = -1;
    var nisCol = -1;
    var mulai = 0;
    for (var i = 0; i < rows.length && i < 5; i++) {
      final lower = rows[i].map((v) => v.toLowerCase()).toList();
      final n = lower.indexWhere((v) => v == 'nama' || v.startsWith('nama '));
      if (n >= 0) {
        namaCol = n;
        nisCol = lower.indexWhere((v) => v == 'nis' || v == 'nisn');
        mulai = i + 1;
        break;
      }
    }
    if (namaCol < 0) {
      // Tanpa baris judul: pilih kolom dengan teks rata-rata terpanjang.
      final lebar = rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
      var terbaik = 0.0;
      for (var c = 0; c < lebar; c++) {
        final isi = rows.map((r) => c < r.length ? r[c] : '').toList();
        final rata = isi.fold<int>(0, (s, v) => s + v.length) / isi.length;
        final angka = isi.every((v) => v.isEmpty || num.tryParse(v) != null);
        if (!angka && rata > terbaik) {
          terbaik = rata;
          namaCol = c;
        }
      }
      if (namaCol < 0) return [];
    }

    final hasil = <({String nama, String? nis})>[];
    for (final r in rows.skip(mulai)) {
      final nama = namaCol < r.length ? r[namaCol] : '';
      if (nama.isEmpty) continue;
      final nis = (nisCol >= 0 && nisCol < r.length) ? r[nisCol] : null;
      hasil.add((nama: nama, nis: (nis == null || nis.isEmpty) ? null : nis));
    }
    return hasil;
  }

  /// Menyimpan/membagikan salinan database agar data absensi tidak hilang.
  static Future<String?> cadangkanData() async {
    final src = File(await AppDatabase.instance.filePath);
    if (!await src.exists()) {
      throw Exception('Belum ada data untuk dicadangkan');
    }
    final n = DateTime.now();
    final nama =
        'nurilmu_cadangan_${n.year}${n.month.toString().padLeft(2, '0')}${n.day.toString().padLeft(2, '0')}.db';
    return _keluarkan(await src.readAsBytes(), nama, 'Cadangan data NurIlmu');
  }
}
