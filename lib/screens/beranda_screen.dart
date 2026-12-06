import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/database.dart';
import '../data/materi_repository.dart';
import '../data/models.dart';
import '../services/excel_service.dart';
import '../utils/tanggal.dart';
import '../widgets/latar.dart';
import '../widgets/logo.dart';
import 'kelas_screen.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({
    super.key,
    required this.onBukaMateri,
    required this.onBukaAbsensi,
  });

  final void Function(int tingkat) onBukaMateri;
  final VoidCallback onBukaAbsensi;

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  List<Kelas> _kelas = [];
  Set<int> _sudah = {};
  List<KelasMateri> _materi = [];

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
    final kelas = await AppDatabase.instance.getKelas();
    final sudah = await AppDatabase.instance.kelasSudahAbsen(
      tanggalKey(hariIni()),
    );
    final materi = await MateriRepository.instance.semua();
    if (!mounted) return;
    setState(() {
      _kelas = kelas;
      _sudah = sudah;
      _materi = materi;
    });
  }

  Future<void> _cadangkan() async {
    try {
      final pesan = await ExcelService.cadangkanData();
      if (pesan != null && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(pesan)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSiswa = _kelas.fold<int>(0, (s, k) => s + k.jumlahSiswa);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          _kartuSambutan(),
          const SizedBox(height: 20),
          const Text(
            'Materi',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final m in _materi) ...[
            Panel(
              onTap: () => widget.onBukaMateri(m.tingkat),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${m.tingkat}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.greenDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kelas ${m.tingkat} · ${m.fase}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${m.bab.length} bab',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          Panel(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const KelasScreen()),
            ),
            child: Row(
              children: [
                const Icon(Icons.groups_outlined, color: AppColors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kelas & siswa',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${_kelas.length} kelas · $totalSiswa siswa',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Panel(
            onTap: _cadangkan,
            child: const Row(
              children: [
                Icon(Icons.backup_outlined, color: AppColors.green),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cadangkan data',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Simpan salinan data agar tidak hilang',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu hijau ala splash screen: salam, tanggal, dan absensi hari ini.
  Widget _kartuSambutan() {
    return Panel(
      color: AppColors.green,
      padding: const EdgeInsets.all(20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            top: -90,
            right: -90,
            child: IgnorePointer(
              child: CustomPaint(
                size: Size.square(280),
                painter: OrnamenBintangPainter(alpha: 0.10),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  NurIlmuLogo(size: 52, withBackground: false),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Assalamu'alaikum,",
                          style: TextStyle(fontSize: 13, color: AppColors.mint),
                        ),
                        Text(
                          'Bapak/Ibu Guru PAI',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: Color(0x33FFFFFF)),
              ),
              ..._isiAbsensi(),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _isiAbsensi() {
    return [
      Text(
        formatTanggal(hariIni()).toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.gold,
        ),
      ),
      const SizedBox(height: 2),
      const Text(
        'Absensi hari ini',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 12),
      if (_kelas.isEmpty)
        const Text(
          'Belum ada kelas. Tambahkan kelas dan siswa terlebih dahulu.',
          style: TextStyle(color: AppColors.mint),
        )
      else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in _kelas)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _sudah.contains(k.id)
                      ? Colors.white
                      : AppColors.greenDark,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${k.nama} · ${_sudah.contains(k.id) ? 'sudah' : 'belum'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _sudah.contains(k.id)
                            ? AppColors.greenDark
                            : Colors.white,
                      ),
                    ),
                    if (_sudah.contains(k.id)) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check_circle,
                        size: 15,
                        color: AppColors.green,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.green,
          ),
          onPressed: widget.onBukaAbsensi,
          child: const Text(
            'Isi absensi',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ];
  }
}
