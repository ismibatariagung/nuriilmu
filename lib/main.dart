import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app_theme.dart';
import 'screens/splash_screen.dart';
import 'utils/platform.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (isDesktop) {
    // Di Windows, SQLite dijalankan lewat FFI (pustakanya ikut dalam aplikasi).
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const NurIlmuApp());
}

class NurIlmuApp extends StatelessWidget {
  const NurIlmuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NurIlmu',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
