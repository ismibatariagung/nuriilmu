import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/database.dart';
import '../data/models.dart';
import '../services/excel_service.dart';
import '../utils/tanggal.dart';
import '../widgets/latar.dart';

enum _Mode { bulanan, semester }

class RekapScreen extends StatefulWidget {
  const RekapScreen({super.key});

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  final _db = AppDatabase.instance;
  List<Kelas> _kelas = [];
  Kelas? _aktif;
  _Mode _mode = _Mode.bulanan;
  DateTime _bulan = DateTime(hariIni().year, hariIni().month);
  List<RekapSiswa> _data = [];
  int _pertemuan = 0;
  bool _mengekspor = false;

  @override
  void initState() {
    super.initState();
    dataVersion.addListener(_muat);
    _muat();
  }

  @override
  void dispose() {
    dataVersion.removeListener(_muat);
    super.dispose();
  }

  /// Rentang tanggal periode yang dipilih (inklusif).
  (DateTime, DateTime, String) get _periode {
    if (_mode == _Mode.bulanan) {
      final akhir = DateTime(_bulan.year, _bulan.month + 1, 0);
      return (_bulan, akhir, formatBulan(_bulan));
    }
    // Semester ganjil: Juli–Desember; genap: Januari–Juni.
    final ganjil = _bulan.month >= 7;
    final y = _bulan.year;
    return ganjil
        ? (
            DateTime(y, 7, 1),
            DateTime(y, 12, 31),
            'Semester Ganjil $y/${y + 1}',
          )
        : (DateTime(y, 1, 1), DateTime(y, 6, 30), 'Semester Genap ${y - 1}/$y');
  }

  void _geser(int arah) {
    setState(() {
      _bulan = _mode == _Mode.bulanan
          ? DateTime(_bulan.year, _bulan.month + arah)
          : DateTime(_bulan.year, _bulan.month + 6 * arah);
    });
    _muat();
  }

  Future<void> _muat() async {
    final kelas = await _db.getKelas();
    final aktif =
        kelas.where((k) => k.id == _aktif?.id).firstOrNull ?? kelas.firstOrNull;
    var data = <RekapSiswa>[];
    var pertemuan = 0;
    if (aktif != null) {
      final (dari, sampai, _) = _periode;
      data = await _db.rekap(aktif.id, tanggalKey(dari), tanggalKey(sampai));
      pertemuan = await _db.jumlahPertemuan(
        aktif.id,
        tanggalKey(dari),
        tanggalKey(sampai),
      );
    }
    if (!mounted) return;
    setState(() {
      _kelas = kelas;
      _aktif = aktif;
      _data = data;
      _pertemuan = pertemuan;
    });
  }

  Future<void> _ekspor() async {
    final k = _aktif;
    if (k == null) return;
    setState(() => _mengekspor = true);
    try {
      final pesan = await ExcelService.eksporRekap(
        kelas: k,
        periode: _periode.$3,
        pertemuan: _pertemuan,
        data: _data,
      );
      if (pesan != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(pesan)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal mengekspor: $e')));
      }
    } finally {
      if (mounted) setState(() => _mengekspor = false);
    }
  }

  static String _inisial(String nama) {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return kata.take(2).map((k) => k[0].toUpperCase()).join();
  }

  /// Hijau ≥ 90%, emas ≥ 75%, merah di bawahnya.
  static (Color, Color) _warnaPersen(double? p) {
    if (p == null) return (AppColors.muted, AppColors.ground);
    if (p >= 90) return (StatusAbsen.hadir.warnaGelap, AppColors.mint);
    if (p >= 75) return (StatusAbsen.sakit.warnaGelap, const Color(0xFFFBF1DC));
    return (StatusAbsen.alfa.warnaGelap, const Color(0xFFFDE4D8));
  }

  bool _perluPerhatian(RekapSiswa r) =>
      r.total > 0 && (r.alfa > 0 || (r.persenHadir ?? 100) < 80);

  @override
  Widget build(BuildContext context) {
    final tercatat = _data.where((r) => r.total > 0).toList();
    final rata = tercatat.isEmpty
        ? null
        : tercatat.map((r) => r.persenHadir!).reduce((a, b) => a + b) /
              tercatat.length;
    final perhatian = _data.where(_perluPerhatian).toList()
      ..sort((a, b) => (a.persenHadir ?? 0).compareTo(b.persenHadir ?? 0));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          _kartuJudul(),
          const SizedBox(height: 14),
          if (_kelas.isEmpty)
            const Panel(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada kelas. Tambahkan kelas di menu Beranda › Kelas & siswa.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else ...[
            _kartuRingkasan(rata),
            const SizedBox(height: 14),
            if (tercatat.isNotEmpty) ...[
              _bagianPerhatian(perhatian),
              const SizedBox(height: 14),
            ],
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kehadiran per siswa',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  '${_data.length} siswa',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_data.isEmpty)
              const Panel(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Belum ada siswa di kelas ini.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            for (final r in _data) ...[
              _kartuSiswa(r),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _data.isEmpty || _mengekspor ? null : _ekspor,
                icon: const Icon(Icons.file_download_outlined),
                label: Text(
                  _mengekspor ? 'Menyiapkan…' : 'Ekspor Excel',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kartuJudul() {
    return KartuHijau(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REKAP KEHADIRAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Rekap Absensi',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          if (_kelas.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final k in _kelas)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _pil(k.nama, k.id == _aktif?.id, () {
                        setState(() => _aktif = k);
                        _muat();
                      }, latarMati: AppColors.greenDark),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.greenDark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  for (final (m, label) in [
                    (_Mode.bulanan, 'Bulanan'),
                    (_Mode.semester, 'Semester'),
                  ])
                    Expanded(
                      child: _pil(label, _mode == m, () {
                        setState(() => _mode = m);
                        _muat();
                      }, bulat: 11),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Periode sebelumnya',
                    color: Colors.white,
                    onPressed: () => _geser(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      _periode.$3,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Periode berikutnya',
                    color: Colors.white,
                    onPressed: () => _geser(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _pil(
    String label,
    bool aktif,
    VoidCallback onTap, {
    Color latarMati = Colors.transparent,
    double bulat = 99,
  }) {
    return Semantics(
      button: true,
      selected: aktif,
      child: Material(
        color: aktif ? Colors.white : latarMati,
        borderRadius: BorderRadius.circular(bulat),
        child: InkWell(
          borderRadius: BorderRadius.circular(bulat),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: aktif ? AppColors.green : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuRingkasan(double? rata) {
    final jumlah = {
      for (final s in StatusAbsen.values)
        s: _data.fold<int>(
          0,
          (t, r) =>
              t +
              switch (s) {
                StatusAbsen.hadir => r.hadir,
                StatusAbsen.izin => r.izin,
                StatusAbsen.sakit => r.sakit,
                StatusAbsen.alfa => r.alfa,
              },
        ),
    };
    final (warnaRata, _) = _warnaPersen(rata);
    return Panel(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: (rata ?? 0) / 100,
                      strokeWidth: 10,
                      backgroundColor: AppColors.line,
                      color: rata == null ? AppColors.line : warnaRata,
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            rata == null ? '–' : '${rata.round()}%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: warnaRata,
                            ),
                          ),
                          const Text(
                            'rata-rata',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelas ${_aktif?.nama ?? ''}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _baris(Icons.event_note, '$_pertemuan pertemuan tercatat'),
                    const SizedBox(height: 4),
                    _baris(Icons.groups_outlined, '${_data.length} siswa'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _bilah(jumlah, tinggi: 12),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final s in StatusAbsen.values)
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: s.warna,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${s.label} ${jumlah[s]}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: s.warnaGelap,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _baris(IconData ikon, String teks) => Row(
    children: [
      Icon(ikon, size: 16, color: AppColors.muted),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          teks,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ),
    ],
  );

  /// Bilah bertumpuk H/I/S/A sesuai proporsinya.
  Widget _bilah(Map<StatusAbsen, int> jumlah, {double tinggi = 8}) {
    final total = jumlah.values.fold<int>(0, (a, b) => a + b);
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: tinggi,
        child: total == 0
            ? const ColoredBox(color: AppColors.line)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final s in StatusAbsen.values)
                    if (jumlah[s]! > 0)
                      Expanded(
                        flex: jumlah[s]!,
                        child: ColoredBox(color: s.warna),
                      ),
                ],
              ),
      ),
    );
  }

  Widget _bagianPerhatian(List<RekapSiswa> daftar) {
    if (daftar.isEmpty) {
      return Panel(
        color: AppColors.mint,
        child: Row(
          children: [
            Icon(Icons.verified, color: StatusAbsen.hadir.warnaGelap),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Alhamdulillah, kehadiran semua siswa baik pada periode ini.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: StatusAbsen.hadir.warnaGelap,
                ),
              ),
            ),
          ],
        ),
      );
    }
    final merah = StatusAbsen.alfa.warnaGelap;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: StatusAbsen.alfa.warna.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.priority_high, color: merah, size: 20),
              const SizedBox(width: 6),
              Text(
                'Perlu perhatian (${daftar.length})',
                style: TextStyle(fontWeight: FontWeight.w800, color: merah),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Kehadiran di bawah 80% atau pernah alfa.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in daftar)
                Container(
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: StatusAbsen.alfa.warna,
                        child: Text(
                          _inisial(r.siswa.nama),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        r.siswa.nama,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${r.persenHadir!.round()}%'
                        '${r.alfa > 0 ? ' · A${r.alfa}' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: merah,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuSiswa(RekapSiswa r) {
    final p = r.persenHadir;
    final (warna, latar) = _warnaPersen(p);
    return Panel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: latar == AppColors.ground ? AppColors.mint : latar,
            child: Text(
              _inisial(r.siswa.nama),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: p == null ? AppColors.greenDark : warna,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.siswa.nama,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _bilah({
                  StatusAbsen.hadir: r.hadir,
                  StatusAbsen.izin: r.izin,
                  StatusAbsen.sakit: r.sakit,
                  StatusAbsen.alfa: r.alfa,
                }),
                const SizedBox(height: 5),
                Text(
                  r.total == 0
                      ? 'Belum ada data'
                      : 'H ${r.hadir} · I ${r.izin} · S ${r.sakit} · A ${r.alfa}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            constraints: const BoxConstraints(minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: latar,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              p == null ? '–' : '${p.round()}%',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: warna,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
