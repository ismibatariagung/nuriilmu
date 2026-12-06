// Membuat screenshot untuk README (data contoh, nama siswa fiktif).
//
// Jalankan dari folder proyek:
//   flutter test tool/screenshots_test.dart --update-goldens
// Hasil: docs/screenshots/*.png
//
// Sengaja diletakkan di luar folder test/ agar tidak ikut `flutter test`.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nurilmu/app_theme.dart';
import 'package:nurilmu/data/database.dart';
import 'package:nurilmu/data/models.dart';
import 'package:nurilmu/screens/home_shell.dart';
import 'package:nurilmu/screens/splash_screen.dart';
import 'package:nurilmu/utils/tanggal.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _hp = (Size(1080, 2388), 2.75);
const _laptop = (Size(1440, 900), 1.0);
final _akar = GlobalKey();

Future<void> _muatFont(String family, List<String> paths) async {
  final ada = paths.where((f) => File(f).existsSync()).toList();
  if (ada.isEmpty) return;
  final loader = FontLoader(family);
  for (final f in ada) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

Future<void> _siapkanFont() async {
  // Huruf UI: Segoe UI (Windows) sebagai pengganti Roboto.
  const ui = ['C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/segoeuib.ttf'];
  await _muatFont('Roboto', ui);
  // Teks tanpa fontFamily memakai huruf uji bawaan (kotak-kotak) → ganti.
  await _muatFont('FlutterTest', ui);
  await _muatFont('Amiri', ['assets/fonts/Amiri-Regular.ttf', 'assets/fonts/Amiri-Bold.ttf']);
  // Ikon Material: ada di cache Flutter SDK, cari dari lokasi flutter_tester.
  var dir = File(Platform.resolvedExecutable).parent;
  while (p.basename(dir.path) != 'artifacts' && dir.parent.path != dir.path) {
    dir = dir.parent;
  }
  await _muatFont('MaterialIcons', [
    p.join(dir.path, 'material_fonts', 'materialicons-regular.otf'),
    p.join(dir.path, 'material_fonts', 'MaterialIcons-Regular.otf'),
  ]);
}

Future<void> _isiDataContoh() async {
  final db = AppDatabase.instance;
  await db.tambahKelas('X-1', 10);
  await db.tambahKelas('X-2', 10);
  await db.tambahKelas('XI-1', 11);
  await db.tambahKelas('XII-1', 12);
  final kelas = (await db.getKelas()).first;
  await db.tambahSiswa(kelas.id, [
    for (final n in [
      'Ahmad Fauzan', 'Aisyah Putri', 'Bilal Ramadhan', 'Dewi Lestari',
      'Fikri Hidayat', 'Hana Salsabila', 'Ilham Maulana', 'Khalisa Zahra',
    ])
      (nama: n, nis: null),
  ]);
  final s = await db.getSiswa(kelas.id);
  const h = StatusAbsen.hadir, i = StatusAbsen.izin, sk = StatusAbsen.sakit, a = StatusAbsen.alfa;
  final pola = [
    [h, h, h, h, h, h, h, h],
    [h, i, h, sk, a, h, h, h],
    [h, h, h, sk, a, h, h, i],
    [h, h, h, h, h, h, h, h],
  ];
  // Pertemuan sebelumnya di bulan ini + hari ini.
  final hari = hariIni();
  for (var k = 0; k < pola.length; k++) {
    final tgl = hari.subtract(Duration(days: 7 * (pola.length - k)));
    final tanggal = tgl.month == hari.month ? tgl : DateTime(hari.year, hari.month, 1 + k);
    await db.simpanAbsensi(kelas.id, tanggalKey(tanggal), {
      for (var j = 0; j < s.length; j++) s[j].id: pola[k][j],
    });
  }
  await db.simpanAbsensi(kelas.id, tanggalKey(hari), {
    for (var j = 0; j < s.length; j++)
      s[j].id: j == 1 ? i : (j == 3 ? sk : h),
  });
}

void _ukuran(WidgetTester t, (Size, double) u) {
  t.view.physicalSize = u.$1;
  t.view.devicePixelRatio = u.$2;
}

Future<void> _tunggu(WidgetTester t) async {
  for (var k = 0; k < 6; k++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await t.pump();
  }
  await t.pump(const Duration(seconds: 1));
}

Widget _app(Widget home) => RepaintBoundary(
  key: _akar,
  child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(), home: home),
);

Future<void> _foto(String nama) =>
    expectLater(find.byKey(_akar), matchesGoldenFile('../docs/screenshots/$nama.png'));

void main() {
  testWidgets('screenshot README', (tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    // Skrip ini dijalankan lewat `flutter test`, jadi memang boleh memakainya.
    // ignore: invalid_use_of_visible_for_testing_member
    AppDatabase.pathOverride = inMemoryDatabasePath;
    await tester.runAsync(() async {
      await _siapkanFont();
      await _isiDataContoh();
    });
    addTearDown(tester.view.reset);

    // ---------- HP ----------
    _ukuran(tester, _hp);
    await tester.pumpWidget(_app(const SplashScreen(duration: Duration(hours: 1))));
    await tester.pump(const Duration(milliseconds: 1600));
    await _foto('01-splash');

    await tester.pumpWidget(_app(const HomeShell()));
    await _tunggu(tester);
    await _foto('02-beranda');

    await tester.tap(find.text('Materi').last);
    await _tunggu(tester);
    await _foto('03-materi');

    await tester.tap(find.text('Berlomba dalam Kebaikan dan Etos Kerja'));
    await _tunggu(tester);
    await _foto('04-detail-materi');
    await tester.pageBack();
    await _tunggu(tester);

    await tester.tap(find.text('Absensi').last);
    await _tunggu(tester);
    await _foto('05-absensi');

    await tester.tap(find.text('Rekap').last);
    await _tunggu(tester);
    await _foto('06-rekap');

    // ---------- Laptop ----------
    _ukuran(tester, _laptop);
    await tester.pumpWidget(_app(const HomeShell()));
    await _tunggu(tester);
    await _foto('07-laptop-beranda');

    await tester.tap(find.text('Materi').last);
    await _tunggu(tester);
    await tester.tap(find.text('Berlomba dalam Kebaikan dan Etos Kerja'));
    await _tunggu(tester);
    await _foto('08-laptop-materi');
  });
}
