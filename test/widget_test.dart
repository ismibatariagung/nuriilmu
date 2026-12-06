import 'dart:io';

import 'package:excel/excel.dart' as xl;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurilmu/app_theme.dart';
import 'package:nurilmu/data/materi_repository.dart';
import 'package:nurilmu/screens/splash_screen.dart';
import 'package:nurilmu/services/excel_service.dart';
import 'package:nurilmu/utils/tanggal.dart';
import 'package:nurilmu/widgets/logo.dart';

void main() {
  test('materi.json terbaca: 3 kelas, kunci soal valid', () {
    final materi = parseMateri(
      File('assets/data/materi.json').readAsStringSync(),
    );
    expect(materi.map((k) => k.tingkat), [10, 11, 12]);
    for (final k in materi) {
      expect(k.bab, isNotEmpty);
      for (final b in k.bab) {
        expect(b.tujuan, isNotEmpty, reason: b.id);
        expect(b.lengkap, isTrue, reason: b.id);
        expect(b.aktivitas, isNotEmpty, reason: b.id);
        expect(b.soal.length, 5, reason: b.id);
        expect(
          b.bagian.where((x) => x.arab != null),
          isNotEmpty,
          reason: '${b.id} tanpa dalil',
        );
        for (final s in b.soal) {
          expect(
            s.kunci,
            inInclusiveRange(0, s.pilihan.length - 1),
            reason: b.id,
          );
        }
      }
    }
    final bab1 = materi.first.bab.first;
    expect(bab1.lengkap, isTrue);
    expect(bab1.soal.length, 5);
  });

  test('format tanggal Indonesia', () {
    final d = DateTime(2026, 12, 7);
    expect(formatTanggal(d), 'Senin, 7 Desember 2026');
    expect(tanggalKey(d), '2026-12-07');
  });

  test('impor siswa membaca kolom Nama dan NIS', () {
    final excel = xl.Excel.createExcel();
    final sheet = excel[excel.getDefaultSheet()!];
    xl.TextCellValue t(String s) => xl.TextCellValue(s);
    sheet.appendRow([t('No'), t('NIS'), t('Nama')]);
    sheet.appendRow([xl.IntCellValue(1), t('1001'), t('Ahmad Fauzan')]);
    sheet.appendRow([xl.IntCellValue(2), t(''), t('Aisyah Putri')]);
    final hasil = ExcelService.bacaDaftarSiswa(excel.encode()!);
    expect(hasil.map((s) => s.nama), ['Ahmad Fauzan', 'Aisyah Putri']);
    expect(hasil.first.nis, '1001');
    expect(hasil.last.nis, isNull);
  });

  testWidgets('splash screen menampilkan nama aplikasi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const SplashScreen(duration: Duration(hours: 1)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('NurIlmu'), findsOneWidget);
    expect(find.text('Kelas 10–12 · Kurikulum Merdeka'), findsOneWidget);
    // Logo harus tepat di tengah layar (sama dengan splash bawaan Android).
    final logo = tester.getCenter(find.byType(NurIlmuLogo));
    final layar = tester.getCenter(find.byType(Scaffold));
    expect(logo, layar);
  });
}
