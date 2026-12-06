import 'package:flutter_test/flutter_test.dart';
import 'package:nurilmu/data/database.dart';
import 'package:nurilmu/data/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    AppDatabase.pathOverride = inMemoryDatabasePath;
  });

  test('kelas, siswa, absensi, dan rekap', () async {
    final db = AppDatabase.instance;
    await db.tambahKelas('X-1', 10);
    final kelas = (await db.getKelas()).single;
    expect(kelas.nama, 'X-1');

    final n = await db.tambahSiswa(kelas.id, [
      (nama: 'Ahmad', nis: '1'),
      (nama: '  ', nis: null), // nama kosong diabaikan
      (nama: 'Aisyah', nis: null),
    ]);
    expect(n, 2);
    final siswa = await db.getSiswa(kelas.id);
    expect(siswa.map((s) => s.noAbsen), [1, 2]);
    final ahmad = siswa[0].id, aisyah = siswa[1].id;

    expect(await db.getAbsensi(kelas.id, '2026-12-07'), isNull);
    await db.simpanAbsensi(kelas.id, '2026-12-07', {
      ahmad: StatusAbsen.hadir,
      aisyah: StatusAbsen.sakit,
    });
    // Menyimpan ulang tanggal yang sama mengganti, bukan menambah.
    await db.simpanAbsensi(kelas.id, '2026-12-07', {
      ahmad: StatusAbsen.hadir,
      aisyah: StatusAbsen.izin,
    });
    await db.simpanAbsensi(kelas.id, '2026-12-14', {
      ahmad: StatusAbsen.alfa,
      aisyah: StatusAbsen.hadir,
    });
    // Di luar periode Desember: tidak boleh ikut terhitung.
    await db.simpanAbsensi(kelas.id, '2026-11-30', {
      ahmad: StatusAbsen.alfa,
      aisyah: StatusAbsen.alfa,
    });

    expect(
      (await db.getAbsensi(kelas.id, '2026-12-07'))![aisyah],
      StatusAbsen.izin,
    );
    expect(await db.kelasSudahAbsen('2026-12-14'), {kelas.id});
    expect(await db.jumlahPertemuan(kelas.id, '2026-12-01', '2026-12-31'), 2);

    final rekap = await db.rekap(kelas.id, '2026-12-01', '2026-12-31');
    final a = rekap.firstWhere((r) => r.siswa.id == ahmad);
    final b = rekap.firstWhere((r) => r.siswa.id == aisyah);
    expect([a.hadir, a.izin, a.sakit, a.alfa], [1, 0, 0, 1]);
    expect([b.hadir, b.izin, b.sakit, b.alfa], [1, 1, 0, 0]);
    expect(a.persenHadir, 50);

    // Menghapus kelas ikut menghapus siswa & absensinya.
    await db.hapusKelas(kelas.id);
    expect(await db.getKelas(), isEmpty);
    expect(await db.getSiswa(kelas.id), isEmpty);
  });
}
