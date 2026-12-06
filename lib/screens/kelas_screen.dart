import 'package:material_ui/material_ui.dart';

import '../widgets/latar.dart';
import '../app_theme.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'siswa_screen.dart';

class KelasScreen extends StatefulWidget {
  const KelasScreen({super.key});

  @override
  State<KelasScreen> createState() => _KelasScreenState();
}

class _KelasScreenState extends State<KelasScreen> {
  List<Kelas> _kelas = [];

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
    final k = await AppDatabase.instance.getKelas();
    if (mounted) setState(() => _kelas = k);
  }

  Future<void> _tambahKelas() async {
    final nama = TextEditingController();
    var tingkat = 10;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setD) => AlertDialog(
          title: const Text('Tambah kelas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tingkat'),
              const SizedBox(height: 6),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10')),
                  ButtonSegment(value: 11, label: Text('11')),
                  ButtonSegment(value: 12, label: Text('12')),
                ],
                selected: {tingkat},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setD(() => tingkat = s.first),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nama,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Nama kelas',
                  hintText: 'mis. X-1 atau XI IPA 2',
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
      ),
    );
    final teks = nama.text.trim();
    nama.dispose();
    if (ok == true && teks.isNotEmpty) {
      await AppDatabase.instance.tambahKelas(teks, tingkat);
    }
  }

  Future<void> _hapus(Kelas k) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus kelas ${k.nama}?'),
        content: Text(
          '${k.jumlahSiswa} siswa dan seluruh data absensi kelas ini akan ikut terhapus.',
        ),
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
    if (ok == true) await AppDatabase.instance.hapusKelas(k.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelas & Siswa')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahKelas,
        icon: const Icon(Icons.add),
        label: const Text('Tambah kelas'),
      ),
      body: LatarOrnamen(
        child: LebarBaca(
          child: _kelas.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada kelas.\nKetuk "Tambah kelas" untuk memulai.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  children: [
                    for (final t in [10, 11, 12])
                      if (_kelas.any((k) => k.tingkat == t)) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 8),
                          child: Text(
                            'KELAS $t · ${t == 10 ? 'FASE E' : 'FASE F'}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        for (final k in _kelas.where(
                          (k) => k.tingkat == t,
                        )) ...[
                          Panel(
                            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SiswaScreen(kelas: k),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.mint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.class_outlined,
                                    color: AppColors.greenDark,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Kelas ${k.nama}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${k.jumlahSiswa} siswa',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Pilihan',
                                  onSelected: (_) => _hapus(k),
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus kelas'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                  ],
                ),
        ),
      ),
    );
  }
}
