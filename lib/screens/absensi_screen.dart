import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/database.dart';
import '../data/models.dart';
import '../utils/tanggal.dart';
import '../widgets/latar.dart';
import 'kelas_screen.dart';

/// Guru mengisi absensi: pilih kelas & tanggal, semua siswa otomatis
/// Hadir, lalu ubah yang tidak hadir menjadi Izin/Sakit/Alfa.
class AbsensiScreen extends StatefulWidget {
  const AbsensiScreen({super.key});

  @override
  State<AbsensiScreen> createState() => _AbsensiScreenState();
}

class _AbsensiScreenState extends State<AbsensiScreen> {
  final _db = AppDatabase.instance;
  List<Kelas> _kelas = [];
  Kelas? _aktif;
  DateTime _tanggal = hariIni();
  List<Siswa> _siswa = [];
  Map<int, StatusAbsen> _status = {};
  bool _sudahTersimpan = false;
  bool _berubah = false;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    dataVersion.addListener(_muatKelas);
    _muatKelas();
  }

  @override
  void dispose() {
    dataVersion.removeListener(_muatKelas);
    super.dispose();
  }

  Future<void> _muatKelas() async {
    final kelas = await _db.getKelas();
    if (!mounted) return;
    final aktifId = _aktif?.id;
    setState(() {
      _kelas = kelas;
      _aktif =
          kelas.where((k) => k.id == aktifId).firstOrNull ?? kelas.firstOrNull;
    });
    // Jangan menimpa isian yang belum disimpan.
    if (!_berubah) await _muatAbsensi();
  }

  Future<void> _muatAbsensi() async {
    final k = _aktif;
    if (k == null) {
      setState(() {
        _siswa = [];
        _memuat = false;
      });
      return;
    }
    setState(() => _memuat = true);
    final siswa = await _db.getSiswa(k.id);
    final tersimpan = await _db.getAbsensi(k.id, tanggalKey(_tanggal));
    if (!mounted) return;
    setState(() {
      _siswa = siswa;
      _status = {
        for (final s in siswa) s.id: tersimpan?[s.id] ?? StatusAbsen.hadir,
      };
      _sudahTersimpan = tersimpan != null;
      _berubah = false;
      _memuat = false;
    });
  }

  Future<bool> _bolehPindah() async {
    if (!_berubah) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Perubahan belum disimpan'),
        content: const Text('Tinggalkan isian absensi ini tanpa menyimpan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Tinggalkan'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _pilihKelas(Kelas k) async {
    if (k.id == _aktif?.id || !await _bolehPindah()) return;
    setState(() => _aktif = k);
    await _muatAbsensi();
  }

  Future<void> _pilihTanggal() async {
    final t = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: hariIni().add(const Duration(days: 365)),
      helpText: 'Pilih tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (t == null || !mounted || !await _bolehPindah()) return;
    setState(() => _tanggal = t);
    await _muatAbsensi();
  }

  Future<void> _simpan() async {
    final k = _aktif;
    if (k == null || _siswa.isEmpty) return;
    await _db.simpanAbsensi(k.id, tanggalKey(_tanggal), _status);
    if (!mounted) return;
    setState(() {
      _sudahTersimpan = true;
      _berubah = false;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Absensi ${k.nama} tersimpan ✓')));
  }

  int _hitung(StatusAbsen s) => _status.values.where((v) => v == s).length;

  static String _inisial(String nama) {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return kata.take(2).map((k) => k[0].toUpperCase()).join();
  }

  void _bukaKelas() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const KelasScreen()));

  @override
  Widget build(BuildContext context) {
    final total = _siswa.length;
    final hadir = _hitung(StatusAbsen.hadir);
    final persen = total == 0 ? 0 : (hadir / total * 100).round();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _kartuJudul(),
          ),
          if (_kelas.isEmpty && !_memuat)
            Expanded(child: _kosong('Belum ada kelas.', 'Tambah kelas & siswa'))
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  for (final s in StatusAbsen.values) ...[
                    Expanded(child: _kotakStatus(s)),
                    if (s != StatusAbsen.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kehadiran $persen% · $hadir dari $total siswa',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : hadir / total,
                            minHeight: 8,
                            backgroundColor: AppColors.line,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _siswa.isEmpty
                        ? null
                        : () => setState(() {
                            _status = {
                              for (final s in _siswa) s.id: StatusAbsen.hadir,
                            };
                            _berubah = true;
                          }),
                    icon: const Icon(Icons.done_all, size: 18),
                    label: const Text('Semua hadir'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _memuat
                  ? const Center(child: CircularProgressIndicator())
                  : _siswa.isEmpty
                  ? _kosong(
                      'Kelas ${_aktif?.nama ?? ''} belum punya siswa.',
                      'Tambah siswa',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      itemCount: _siswa.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => _barisSiswa(_siswa[i]),
                    ),
            ),
            _barSimpan(),
          ],
        ],
      ),
    );
  }

  Widget _kartuJudul() {
    return KartuHijau(
      padding: const EdgeInsets.fromLTRB(20, 16, 10, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ABSENSI SISWA',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.gold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Isi Absensi',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Kelola kelas & siswa',
                color: Colors.white,
                icon: const Icon(Icons.groups_outlined),
                onPressed: _bukaKelas,
              ),
            ],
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
                      child: _pilKelas(k),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Material(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pilihTanggal,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          formatTanggal(_tanggal),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Text(
                        'Ubah',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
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
    );
  }

  Widget _pilKelas(Kelas k) {
    final aktif = k.id == _aktif?.id;
    return Semantics(
      button: true,
      selected: aktif,
      child: Material(
        color: aktif ? Colors.white : AppColors.greenDark,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => _pilihKelas(k),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              k.nama,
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

  Widget _kotakStatus(StatusAbsen s) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: s.warna.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: s.warna,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  s.kode,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: s.warnaTeks,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_hitung(s)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: s.warnaGelap,
                  height: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            s.label,
            maxLines: 1,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _barSimpan() {
    final tersimpan = _sudahTersimpan && !_berubah;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        children: [
          if (tersimpan || _berubah) ...[
            Icon(
              tersimpan ? Icons.check_circle : Icons.edit_note,
              color: tersimpan ? AppColors.green : StatusAbsen.alfa.warnaGelap,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              tersimpan ? 'Tersimpan' : 'Belum disimpan',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: tersimpan
                    ? AppColors.green
                    : StatusAbsen.alfa.warnaGelap,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _siswa.isEmpty ? null : _simpan,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  _sudahTersimpan ? 'Simpan perubahan' : 'Simpan absensi',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisSiswa(Siswa s) {
    final st = _status[s.id] ?? StatusAbsen.hadir;
    final hadir = st == StatusAbsen.hadir;
    return Material(
      color: hadir
          ? Colors.white
          : Color.alphaBlend(st.warna.withValues(alpha: 0.08), Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: hadir ? AppColors.line : st.warna.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: hadir ? AppColors.mint : st.warna,
              child: Text(
                _inisial(s.nama),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: hadir ? AppColors.greenDark : st.warnaTeks,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.nama,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'No. ${s.noAbsen} · ${st.label}',
                    style: TextStyle(
                      fontSize: 12,
                      color: hadir ? AppColors.muted : st.warnaGelap,
                    ),
                  ),
                ],
              ),
            ),
            for (final opsi in StatusAbsen.values)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Semantics(
                  button: true,
                  selected: st == opsi,
                  label: '${opsi.label} untuk ${s.nama}',
                  child: Material(
                    color: st == opsi ? opsi.warna : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: st == opsi ? opsi.warna : AppColors.line,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() {
                        _status[s.id] = opsi;
                        _berubah = true;
                      }),
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: Center(
                          child: Text(
                            opsi.kode,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: st == opsi
                                  ? opsi.warnaTeks
                                  : AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kosong(String pesan, String tombol) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _bukaKelas, child: Text(tombol)),
          ],
        ),
      ),
    );
  }
}
