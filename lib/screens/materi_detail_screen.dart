import 'package:material_ui/material_ui.dart';

import '../widgets/latar.dart';
import '../app_theme.dart';
import '../data/materi_repository.dart';

class MateriDetailScreen extends StatefulWidget {
  const MateriDetailScreen({super.key, required this.bab});

  final Bab bab;

  @override
  State<MateriDetailScreen> createState() => _MateriDetailScreenState();
}

class _MateriDetailScreenState extends State<MateriDetailScreen> {
  /// Mode tampilan besar untuk ditayangkan lewat proyektor.
  bool _besar = false;

  @override
  Widget build(BuildContext context) {
    final bab = widget.bab;
    final mq = MediaQuery.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          // Ikuti tipografi tema agar hurufnya sama dengan teks lain.
          titleTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.mint,
          ),
          title: Text(
            'KELAS ${bab.tingkat} · BAB ${bab.no} · ${bab.elemen.toUpperCase()}',
          ),
          actions: [
            IconButton(
              tooltip: _besar ? 'Ukuran normal' : 'Tampilan besar (proyektor)',
              icon: Icon(_besar ? Icons.fullscreen_exit : Icons.fullscreen),
              onPressed: () => setState(() => _besar = !_besar),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Text(
                    bab.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Color(0xFFB9D8CA),
                  indicatorColor: AppColors.gold,
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: 'Materi'),
                    Tab(text: 'Aktivitas'),
                    Tab(text: 'Soal'),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: LatarOrnamen(
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(_besar ? 1.6 : 1.0),
            ),
            child: LebarBaca(
              maxWidth: _besar ? 1400 : 960,
              child: TabBarView(
                children: [
                  _TabMateri(bab: bab),
                  _TabDaftar(
                    judul: 'Aktivitas kelas & refleksi',
                    isi: bab.aktivitas,
                    kosong: 'Aktivitas untuk bab ini belum diisi.',
                  ),
                  _TabSoal(soal: bab.soal),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerBelumLengkap extends StatelessWidget {
  const _BannerBelumLengkap();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF1DC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'Bab ini baru berisi tujuan dan pokok bahasan. Isi lengkap (ayat, penjelasan, soal) dapat ditambahkan di assets/data/materi.json.',
        style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF4D3809)),
      ),
    );
  }
}

class _TabMateri extends StatelessWidget {
  const _TabMateri({required this.bab});

  final Bab bab;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!bab.lengkap) ...[
          const _BannerBelumLengkap(),
          const SizedBox(height: 12),
        ],
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tujuan Pembelajaran',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < bab.tujuan.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${i + 1}. ${bab.tujuan[i]}',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.55,
                      color: Color(0xFF33463F),
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final b in bab.bagian) ...[
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  b.judul.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldText,
                  ),
                ),
                if (b.arab != null) ...[
                  // Ruang ekstra: tanda waqaf Amiri menjulang di atas baris.
                  const SizedBox(height: 22),
                  ArabicText(b.arab!),
                ],
                if (b.terjemah != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    b.terjemah!,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Color(0xFF33463F),
                    ),
                  ),
                ],
                for (final p in b.poin)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7, right: 10),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: AppColors.green,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            p,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: Color(0xFF33463F),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TabDaftar extends StatelessWidget {
  const _TabDaftar({
    required this.judul,
    required this.isi,
    required this.kosong,
  });

  final String judul;
  final List<String> isi;
  final String kosong;

  @override
  Widget build(BuildContext context) {
    if (isi.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            kosong,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              for (final s in isi)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    '• $s',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Color(0xFF33463F),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabSoal extends StatefulWidget {
  const _TabSoal({required this.soal});

  final List<Soal> soal;

  @override
  State<_TabSoal> createState() => _TabSoalState();
}

class _TabSoalState extends State<_TabSoal> {
  final Map<int, int> _jawaban = {};
  bool _tampilKunci = false;

  @override
  Widget build(BuildContext context) {
    if (widget.soal.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Soal latihan untuk bab ini belum diisi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }
    final benar = _jawaban.entries
        .where((e) => widget.soal[e.key].kunci == e.value)
        .length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Benar $benar dari ${widget.soal.length}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _tampilKunci = !_tampilKunci),
              child: Text(
                _tampilKunci ? 'Sembunyikan kunci' : 'Tampilkan kunci',
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _jawaban.clear();
                _tampilKunci = false;
              }),
              child: const Text('Ulangi'),
            ),
          ],
        ),
        for (var i = 0; i < widget.soal.length; i++) ...[
          const SizedBox(height: 8),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${i + 1}. ${widget.soal[i].tanya}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                for (var j = 0; j < widget.soal[i].pilihan.length; j++)
                  _pilihan(i, j),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _pilihan(int i, int j) {
    final s = widget.soal[i];
    final dipilih = _jawaban[i];
    final sudahJawab = dipilih != null || _tampilKunci;
    Color border = AppColors.line;
    Color bg = Colors.white;
    if (sudahJawab && j == s.kunci) {
      border = AppColors.green;
      bg = AppColors.mint;
    } else if (dipilih == j) {
      border = const Color(0xFFB45309);
      bg = const Color(0xFFFDEBD8);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _jawaban[i] = j),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              '${String.fromCharCode(65 + j)}. ${s.pilihan[j]}',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}
