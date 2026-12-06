import 'dart:io';

/// True saat berjalan sebagai aplikasi laptop/PC (Windows, Linux, macOS).
bool get isDesktop =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;
