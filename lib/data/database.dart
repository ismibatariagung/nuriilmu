import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/platform.dart';
import 'models.dart';

/// Naik setiap kali data kelas/siswa/absensi berubah, agar layar lain
/// (mis. Beranda dan Rekap) memuat ulang datanya.
final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

void _changed() => dataVersion.value++;

/// Penyimpanan lokal di HP guru (SQLite). Tidak memerlukan internet.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const fileName = 'nurilmu.db';

  Database? _db;

  /// Hanya untuk pengujian: lokasi database pengganti (mis. inMemoryDatabasePath).
  @visibleForTesting
  static String? pathOverride;

  /// Lokasi berkas database. Di HP memakai folder database bawaan Android;
  /// di laptop memakai folder data aplikasi milik pengguna
  /// (mis. %APPDATA%\NurIlmu\NurIlmu\).
  Future<String> get filePath async {
    if (pathOverride != null) return pathOverride!;
    if (isDesktop) {
      final dir = await getApplicationSupportDirectory();
      await dir.create(recursive: true);
      return p.join(dir.path, fileName);
    }
    return p.join(await getDatabasesPath(), fileName);
  }

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    return openDatabase(
      await filePath,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kelas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            tingkat INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE siswa (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kelas_id INTEGER NOT NULL REFERENCES kelas(id) ON DELETE CASCADE,
            no_absen INTEGER NOT NULL,
            nama TEXT NOT NULL,
            nis TEXT
          )''');
        await db.execute('''
          CREATE TABLE absensi (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kelas_id INTEGER NOT NULL REFERENCES kelas(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            UNIQUE (kelas_id, tanggal)
          )''');
        await db.execute('''
          CREATE TABLE absensi_detail (
            absensi_id INTEGER NOT NULL REFERENCES absensi(id) ON DELETE CASCADE,
            siswa_id INTEGER NOT NULL REFERENCES siswa(id) ON DELETE CASCADE,
            status TEXT NOT NULL,
            PRIMARY KEY (absensi_id, siswa_id)
          )''');
      },
    );
  }

  // ---------------- Kelas ----------------

  Future<List<Kelas>> getKelas() async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT k.id, k.nama, k.tingkat, COUNT(s.id) AS jumlah_siswa
      FROM kelas k LEFT JOIN siswa s ON s.kelas_id = k.id
      GROUP BY k.id
      ORDER BY k.tingkat, k.nama''');
    return rows.map(Kelas.fromMap).toList();
  }

  Future<void> tambahKelas(String nama, int tingkat) async {
    final d = await db;
    await d.insert('kelas', {'nama': nama.trim(), 'tingkat': tingkat});
    _changed();
  }

  Future<void> hapusKelas(int id) async {
    final d = await db;
    await d.delete('kelas', where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  // ---------------- Siswa ----------------

  Future<List<Siswa>> getSiswa(int kelasId) async {
    final d = await db;
    final rows = await d.query(
      'siswa',
      where: 'kelas_id = ?',
      whereArgs: [kelasId],
      orderBy: 'no_absen, nama',
    );
    return rows.map(Siswa.fromMap).toList();
  }

  /// Menambah siswa di akhir daftar (nomor absen berikutnya).
  Future<int> tambahSiswa(
    int kelasId,
    List<({String nama, String? nis})> daftar,
  ) async {
    final d = await db;
    var ditambah = 0;
    await d.transaction((txn) async {
      final maxRow = await txn.rawQuery(
        'SELECT COALESCE(MAX(no_absen), 0) AS m FROM siswa WHERE kelas_id = ?',
        [kelasId],
      );
      var no = maxRow.first['m'] as int;
      for (final s in daftar) {
        final nama = s.nama.trim();
        if (nama.isEmpty) continue;
        no++;
        await txn.insert('siswa', {
          'kelas_id': kelasId,
          'no_absen': no,
          'nama': nama,
          'nis': (s.nis == null || s.nis!.trim().isEmpty)
              ? null
              : s.nis!.trim(),
        });
        ditambah++;
      }
    });
    _changed();
    return ditambah;
  }

  Future<void> hapusSiswa(int id) async {
    final d = await db;
    await d.delete('siswa', where: 'id = ?', whereArgs: [id]);
    _changed();
  }

  // ---------------- Absensi ----------------

  /// Status absensi yang sudah tersimpan untuk kelas & tanggal tertentu,
  /// atau null bila belum pernah diisi.
  Future<Map<int, StatusAbsen>?> getAbsensi(int kelasId, String tanggal) async {
    final d = await db;
    final head = await d.query(
      'absensi',
      columns: ['id'],
      where: 'kelas_id = ? AND tanggal = ?',
      whereArgs: [kelasId, tanggal],
    );
    if (head.isEmpty) return null;
    final rows = await d.query(
      'absensi_detail',
      where: 'absensi_id = ?',
      whereArgs: [head.first['id']],
    );
    return {
      for (final r in rows)
        r['siswa_id'] as int: StatusAbsen.dariKode(r['status'] as String),
    };
  }

  Future<void> simpanAbsensi(
    int kelasId,
    String tanggal,
    Map<int, StatusAbsen> data,
  ) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.insert('absensi', {
        'kelas_id': kelasId,
        'tanggal': tanggal,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      final rows = await txn.query(
        'absensi',
        columns: ['id'],
        where: 'kelas_id = ? AND tanggal = ?',
        whereArgs: [kelasId, tanggal],
      );
      final absensiId = rows.first['id'] as int;
      await txn.delete(
        'absensi_detail',
        where: 'absensi_id = ?',
        whereArgs: [absensiId],
      );
      final batch = txn.batch();
      data.forEach((siswaId, status) {
        batch.insert('absensi_detail', {
          'absensi_id': absensiId,
          'siswa_id': siswaId,
          'status': status.kode,
        });
      });
      await batch.commit(noResult: true);
    });
    _changed();
  }

  /// Id kelas yang absensinya sudah diisi pada tanggal tertentu.
  Future<Set<int>> kelasSudahAbsen(String tanggal) async {
    final d = await db;
    final rows = await d.query(
      'absensi',
      columns: ['kelas_id'],
      where: 'tanggal = ?',
      whereArgs: [tanggal],
    );
    return rows.map((r) => r['kelas_id'] as int).toSet();
  }

  Future<int> jumlahPertemuan(int kelasId, String dari, String sampai) async {
    final d = await db;
    final rows = await d.rawQuery(
      'SELECT COUNT(*) AS n FROM absensi WHERE kelas_id = ? AND tanggal BETWEEN ? AND ?',
      [kelasId, dari, sampai],
    );
    return rows.first['n'] as int;
  }

  Future<List<RekapSiswa>> rekap(
    int kelasId,
    String dari,
    String sampai,
  ) async {
    final d = await db;
    final rows = await d.rawQuery(
      '''
      SELECT s.id, s.kelas_id, s.no_absen, s.nama, s.nis,
        SUM(CASE WHEN x.status = 'H' THEN 1 ELSE 0 END) AS h,
        SUM(CASE WHEN x.status = 'I' THEN 1 ELSE 0 END) AS i,
        SUM(CASE WHEN x.status = 'S' THEN 1 ELSE 0 END) AS s_,
        SUM(CASE WHEN x.status = 'A' THEN 1 ELSE 0 END) AS a
      FROM siswa s
      LEFT JOIN (
        SELECT dt.siswa_id, dt.status
        FROM absensi_detail dt JOIN absensi ab ON ab.id = dt.absensi_id
        WHERE ab.kelas_id = ? AND ab.tanggal BETWEEN ? AND ?
      ) x ON x.siswa_id = s.id
      WHERE s.kelas_id = ?
      GROUP BY s.id
      ORDER BY s.no_absen, s.nama''',
      [kelasId, dari, sampai, kelasId],
    );
    return rows
        .map(
          (r) => RekapSiswa(
            siswa: Siswa.fromMap(r),
            hadir: (r['h'] as int?) ?? 0,
            izin: (r['i'] as int?) ?? 0,
            sakit: (r['s_'] as int?) ?? 0,
            alfa: (r['a'] as int?) ?? 0,
          ),
        )
        .toList();
  }
}
