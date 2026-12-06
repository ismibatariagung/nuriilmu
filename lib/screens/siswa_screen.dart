import 'package:material_ui/material_ui.dart';

import '../widgets/latar.dart';
import '../app_theme.dart';
import '../data/database.dart';
import '../data/models.dart';
import '../services/excel_service.dart';

class SiswaScreen extends StatefulWidget {
  const SiswaScreen({super.key, required this.kelas});

  final Kelas kelas;

  @override
  State<SiswaScreen> createState() => _SiswaScreenState();
}

class _SiswaScreenState extends State<SiswaScreen> {
  List<Siswa> _siswa = [];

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

  Future<void> _muat() async {
    final s = await AppDatabase.instance.getSiswa(widget.kelas.id);
    if (mounted) setState(() => _siswa = s);
  }

  void _pesan(String teks) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _tambah() async {
    final nama = TextEditingController();
    final nis = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Tambah siswa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nama,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nis,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'NIS (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    final n = nama.text.trim();
    final i = nis.text.trim();
    nama.dispose();
    nis.dispose();
    if (ok == true && n.isNotEmpty) {
      await AppDatabase.instance.tambahSiswa(widget.kelas.id, [
        (nama: n, nis: i.isEmpty ? null : i),
      ]);
    }
  }

  Future<void> _impor() async {
    try {
      final daftar = await ExcelService.pilihDaftarSiswa();
      if (daftar == null || !mounted) return;
      if (daftar.isEmpty) {
        _pesan('Tidak ada nama siswa yang terbaca. Pastikan ada kolom "Nama".');
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Impor ${daftar.length} siswa?'),
          content: Text(
            'Contoh: ${daftar.take(3).map((s) => s.nama).join(', ')}${daftar.length > 3 ? ', …' : ''}\n\n'
            'Siswa akan ditambahkan ke kelas ${widget.kelas.nama}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Impor'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final n = await AppDatabase.instance.tambahSiswa(widget.kelas.id, daftar);
      if (mounted) _pesan('$n siswa ditambahkan');
    } catch (e) {
      if (mounted) _pesan('Gagal membaca berkas Excel: $e');
    }
  }

  Future<void> _hapus(Siswa s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus ${s.nama}?'),
        content: const Text('Riwayat absensi siswa ini juga akan terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: StatusAbsen.alfa.warna,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) await AppDatabase.instance.hapusSiswa(s.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kelas ${widget.kelas.nama}'),
        actions: [
          TextButton.icon(
            onPressed: _impor,
            icon: const Icon(Icons.upload_file),
            label: const Text('Impor Excel'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambah,
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Tambah siswa'),
      ),
      body: LatarOrnamen(
        child: LebarBaca(
          child: _siswa.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada siswa.\nTambahkan satu per satu, atau impor dari Excel '
                      '(kolom: No, NIS, Nama).',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, height: 1.5),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  itemCount: _siswa.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final s = _siswa[i];
                    return Panel(
                      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${s.noAbsen}',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (s.nis != null)
                                  Text(
                                    'NIS ${s.nis}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus ${s.nama}',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _hapus(s),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
