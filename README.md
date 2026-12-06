# NurIlmu — Aplikasi Guru PAI Kelas 10–12

Aplikasi Android dan Windows sederhana untuk satu guru Pendidikan Agama Islam & Budi Pekerti:

- **Materi** Kurikulum Merdeka kelas 10 (Fase E), 11 dan 12 (Fase F), 6 bab per kelas.
  Ada mode tampilan besar untuk proyektor.
- **Absensi** diisi oleh guru: pilih kelas dan tanggal, semua siswa otomatis Hadir,
  ketuk I/S/A untuk yang tidak hadir, lalu simpan.
- **Rekap** bulanan atau per semester, ekspor ke Excel.
- **Kelas & siswa**: tambah manual atau impor dari Excel (kolom `No`, `NIS`, `Nama`).
- **Cadangkan data**: di HP dibagikan ke Drive/WhatsApp; di laptop disimpan lewat "Simpan sebagai".

Semua data tersimpan di perangkat masing-masing (SQLite), tanpa server atau internet.
Data di HP dan di laptop **terpisah** (tidak tersinkron).

## Tampilan

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-splash.png" width="200" alt="Splash screen"><br><sub>Splash screen</sub></td>
    <td align="center"><img src="docs/screenshots/02-beranda.png" width="200" alt="Beranda"><br><sub>Beranda</sub></td>
    <td align="center"><img src="docs/screenshots/03-materi.png" width="200" alt="Daftar materi"><br><sub>Daftar materi</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-detail-materi.png" width="200" alt="Detail materi"><br><sub>Detail materi</sub></td>
    <td align="center"><img src="docs/screenshots/05-absensi.png" width="200" alt="Isi absensi"><br><sub>Isi absensi</sub></td>
    <td align="center"><img src="docs/screenshots/06-rekap.png" width="200" alt="Rekap absensi"><br><sub>Rekap absensi</sub></td>
  </tr>
</table>

**Versi laptop (Windows)** — menu samping otomatis muncul di layar lebar:

<img src="docs/screenshots/07-laptop-beranda.png" width="49%" alt="Beranda versi laptop"> <img src="docs/screenshots/08-laptop-materi.png" width="49%" alt="Detail materi versi laptop">

<sub>Screenshot memakai data contoh (nama siswa fiktif). Dibuat ulang dengan
`flutter test tool/screenshots_test.dart --update-goldens`.</sub>

## Menjalankan

```bash
flutter pub get
flutter run            # HP Android tersambung / emulator
flutter build apk --release --split-per-abi --target-platform android-arm64
```

## Versi Windows (laptop)

Syarat sekali pasang: **Visual Studio 2022 Build Tools** dengan workload
**"Desktop development with C++"**, dan (opsional, untuk membuat installer)
**Inno Setup 6 atau 7** (dicari otomatis di semua drive, atau set `$env:ISCC`). Lalu dari folder proyek:

```powershell
powershell -ExecutionPolicy Bypass -File tool\build_windows.ps1
```

Hasilnya di `build\windows\installer\`:

- `NurIlmu-Setup-<versi>.exe` — installer (tanpa hak admin; pintasan Start Menu & desktop).
- `NurIlmu-<versi>-portabel.zip` — cukup diekstrak lalu jalankan `nurilmu.exe`.

Di laptop, data tersimpan di `%APPDATA%\NurIlmu\NurIlmu\nurilmu.db` (nama folder diambil
dari `CompanyName` dan `ProductName` di `windows\runner\Runner.rc` — jangan diubah setelah
aplikasi dipakai, agar data lama tetap ditemukan).
Tampilan otomatis berganti ke menu samping bila jendela lebar.

## Struktur

```
lib/
  main.dart                  titik awal → SplashScreen
  app_theme.dart             warna, tema, Panel, ArabicText
  widgets/logo.dart          logo NurIlmu (digambar dengan CustomPainter)
  data/database.dart         SQLite: kelas, siswa, absensi
  data/materi_repository.dart  membaca assets/data/materi.json
  services/excel_service.dart  ekspor rekap, impor siswa, cadangan
  screens/                   splash, beranda, materi, absensi, rekap, kelas, siswa
assets/
  data/materi.json           ISI MATERI (edit di sini)
  fonts/Amiri-*.ttf          huruf Arab (lisensi OFL, lihat assets/fonts/OFL.txt)
  icon/, splash/             sumber ikon & splash
docs/materi-pai-kelas-10-12.md  materi dalam bentuk teks
```

## Splash screen & ikon

- Splash bawaan Android (warna hijau + logo) dibuat oleh `flutter_native_splash`,
  lalu dilanjutkan splash beranimasi di `lib/screens/splash_screen.dart`.
- Setelah mengganti gambar di `assets/icon/` atau `assets/splash/`, jalankan:

```bash
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

## Menambah / melengkapi materi

Buka `assets/data/materi.json`. Ke-18 bab (6 per kelas) sudah berisi tujuan, dalil,
materi, aktivitas, dan 5 soal. Untuk menambah atau mengubah bab, ikuti pola bab `10-1`:

- `bagian`: daftar blok; tiap blok boleh berisi `arab`, `terjemah`, dan/atau `poin`.
- `aktivitas`: daftar kegiatan kelas.
- `soal`: `tanya`, `pilihan` (4 opsi), `kunci` (indeks 0–3).

Lalu ubah `"lengkap"` menjadi `true`. Jalankan `flutter test` untuk memastikan JSON valid.

> Teks ayat, hadis, dan terjemah wajib diperiksa guru PAI. Urutan bab adalah rancangan
> berdasarkan CP Fase E–F dan perlu disesuaikan dengan buku siswa yang dipakai.
