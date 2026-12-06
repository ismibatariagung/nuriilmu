import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../data/materi_repository.dart';
import '../widgets/elemen.dart';
import '../widgets/latar.dart';
import 'materi_detail_screen.dart';

class MateriListScreen extends StatelessWidget {
  const MateriListScreen({super.key, required this.tingkat});

  /// Tingkat kelas yang sedang dipilih (10, 11, atau 12).
  final ValueNotifier<int> tingkat;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<KelasMateri>>(
        future: MateriRepository.instance.semua(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Materi gagal dimuat: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final semua = snap.data!;
          return ValueListenableBuilder<int>(
            valueListenable: tingkat,
            builder: (context, t, _) {
              final km = semua.firstWhere(
                (k) => k.tingkat == t,
                orElse: () => semua.first,
              );
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  _Judul(
                    semua: semua,
                    km: km,
                    onPilih: (v) => tingkat.value = v,
                  ),
                  const SizedBox(height: 16),
                  _LegendaElemen(km: km),
                  const SizedBox(height: 14),
                  for (final b in km.bab) ...[
                    _KartuBab(bab: b),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Kartu hijau: judul, pemilih kelas, dan ringkasan isi.
class _Judul extends StatelessWidget {
  const _Judul({required this.semua, required this.km, required this.onPilih});

  final List<KelasMateri> semua;
  final KelasMateri km;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    final jumlahSoal = km.bab.fold<int>(0, (s, b) => s + b.soal.length);
    final jumlahElemen = km.bab.map((b) => b.elemen).toSet().length;
    return KartuHijau(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAI & BUDI PEKERTI · KURIKULUM MERDEKA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Materi Pembelajaran',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          // Pemilih kelas berbentuk pil di atas latar hijau.
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.greenDark,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                for (final k in semua)
                  Expanded(
                    child: _PilKelas(
                      label: 'Kelas ${k.tingkat}',
                      aktif: k.tingkat == km.tingkat,
                      onTap: () => onPilih(k.tingkat),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Angka(nilai: km.fase.replaceFirst('Fase ', ''), label: 'Fase'),
              _Angka(nilai: '${km.bab.length}', label: 'Bab'),
              _Angka(nilai: '$jumlahElemen', label: 'Elemen'),
              _Angka(nilai: '$jumlahSoal', label: 'Soal latihan'),
            ],
          ),
        ],
      ),
    );
  }
}

class _PilKelas extends StatelessWidget {
  const _PilKelas({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: aktif,
      child: Material(
        color: aktif ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: SizedBox(
            height: 42,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: aktif ? AppColors.green : AppColors.mint,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka({required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nilai,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.mint),
          ),
        ],
      ),
    );
  }
}

/// Keterangan warna elemen yang ada di kelas ini.
class _LegendaElemen extends StatelessWidget {
  const _LegendaElemen({required this.km});

  final KelasMateri km;

  @override
  Widget build(BuildContext context) {
    final gaya = <String, GayaElemen>{};
    for (final b in km.bab) {
      final g = GayaElemen.dari(b.elemen);
      gaya[g.singkat] = g;
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final g in gaya.values)
          Container(
            padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
            decoration: BoxDecoration(
              color: g.latar,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(g.ikon, size: 16, color: g.warna),
                const SizedBox(width: 6),
                Text(
                  g.singkat,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: g.warna,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KartuBab extends StatelessWidget {
  const _KartuBab({required this.bab});

  final Bab bab;

  @override
  Widget build(BuildContext context) {
    final g = GayaElemen.dari(bab.elemen);
    final jumlahDalil = bab.bagian.where((x) => x.arab != null).length;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => MateriDetailScreen(bab: bab)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Garis warna elemen di sisi kiri kartu.
              Container(width: 5, color: g.warna),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: g.latar,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(g.ikon, color: g.warna, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BAB ${bab.no} · ${bab.elemen.toUpperCase()}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                                color: g.warna,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bab.judul,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bab.ringkasan,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _Label(
                                  ikon: Icons.flag_outlined,
                                  teks: '${bab.tujuan.length} tujuan',
                                ),
                                if (jumlahDalil > 0)
                                  _Label(
                                    ikon: Icons.format_quote,
                                    teks: '$jumlahDalil dalil',
                                  ),
                                if (bab.soal.isNotEmpty)
                                  _Label(
                                    ikon: Icons.quiz_outlined,
                                    teks: '${bab.soal.length} soal',
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Icon(
                          Icons.chevron_right,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.ground,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 13, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(
            teks,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
