const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// "Senin, 7 Desember 2026"
String formatTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${namaBulan[d.month - 1]} ${d.year}';

/// "Desember 2026"
String formatBulan(DateTime d) => '${namaBulan[d.month - 1]} ${d.year}';

/// Kunci tanggal untuk database: "2026-12-07".
String tanggalKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime hariIni() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}
