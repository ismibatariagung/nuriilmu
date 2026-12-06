import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/latar.dart';
import '../app_theme.dart';
import '../widgets/logo.dart';
import 'absensi_screen.dart';
import 'beranda_screen.dart';
import 'materi_list_screen.dart';
import 'rekap_screen.dart';

/// Kerangka utama: Beranda, Materi, Absensi, Rekap.
/// Layar sempit (HP) memakai navigasi bawah; layar lebar (laptop) memakai
/// menu samping dan isi halaman dibatasi lebarnya.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static const double batasLebar = 800;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final _tingkatMateri = ValueNotifier<int>(10);

  static const _menu = [
    (Icons.home_outlined, Icons.home, 'Beranda'),
    (Icons.menu_book_outlined, Icons.menu_book, 'Materi'),
    (Icons.event_available_outlined, Icons.event_available, 'Absensi'),
    (Icons.bar_chart_outlined, Icons.bar_chart, 'Rekap'),
  ];

  void _buka(int tab, {int? tingkat}) {
    if (tingkat != null) _tingkatMateri.value = tingkat;
    setState(() => _tab = tab);
  }

  @override
  void dispose() {
    _tingkatMateri.dispose();
    super.dispose();
  }

  Widget _isi() => IndexedStack(
    index: _tab,
    children: [
      BerandaScreen(
        onBukaMateri: (t) => _buka(1, tingkat: t),
        onBukaAbsensi: () => _buka(2),
      ),
      MateriListScreen(tingkat: _tingkatMateri),
      const AbsensiScreen(),
      const RekapScreen(),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width >= HomeShell.batasLebar;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Latar terang: ikon status bar & navigasi sistem dibuat gelap.
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: lebar ? _tataLetakLebar() : _tataLetakHp(),
    );
  }

  Widget _tataLetakHp() {
    return Scaffold(
      body: LatarOrnamen(child: _isi()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          for (final m in _menu)
            NavigationDestination(
              icon: Icon(m.$1),
              selectedIcon: Icon(m.$2),
              label: m.$3,
            ),
        ],
      ),
    );
  }

  Widget _tataLetakLebar() {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            backgroundColor: Colors.white,
            indicatorColor: AppColors.mint,
            labelType: NavigationRailLabelType.all,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  NurIlmuLogo(size: 44),
                  SizedBox(height: 6),
                  Text(
                    'NurIlmu',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
            destinations: [
              for (final m in _menu)
                NavigationRailDestination(
                  icon: Icon(m.$1),
                  selectedIcon: Icon(m.$2),
                  label: Text(m.$3),
                ),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
          Expanded(
            child: LatarOrnamen(child: LebarBaca(maxWidth: 900, child: _isi())),
          ),
        ],
      ),
    );
  }
}
