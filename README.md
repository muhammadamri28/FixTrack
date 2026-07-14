# FixTrack Flutter CRUD Full — Windows Stable Build

FixTrack adalah aplikasi Flutter untuk mencatat dan memantau laporan kerusakan/perbaikan. Data disimpan lokal menggunakan SQLite dan dapat digunakan tanpa internet.

## Fitur

- Dashboard statistik total, menunggu, diproses, dan selesai
- Tambah, tampilkan, edit, dan hapus laporan
- Ubah status laporan dari halaman detail
- Foto laporan melalui kamera atau galeri
- Pencarian dan filter berdasarkan status
- Penyimpanan lokal SQLite dengan Provider
- Tampilan Material 3 dan navigasi bawah

## Perbaikan pada versi 1.0.1

Versi ini memperbaiki dua masalah build Windows:

1. Kotlin incremental cache gagal karena project berada di `D:` sedangkan Pub Cache berada di `C:`.
2. Dependency dengan operator `^` ter-upgrade otomatis dan menarik kompilasi native `jni` yang dapat terkunci oleh proses lain.

Perbaikannya meliputi:

- `sqflite` dikunci ke `2.3.3+1`
- `image_picker` dikunci ke `1.1.2`
- `image_picker_android` dikunci ke `0.8.12+25`
- Kotlin incremental compilation dinonaktifkan
- Parallel Gradle/CMake build dinonaktifkan
- Pub Cache otomatis dipindahkan ke drive yang sama dengan project
- Tersedia skrip pembersihan cache dan menjalankan aplikasi

## Cara menjalankan di Windows

Tutup Android Studio dan VS Code terlebih dahulu pada proses perbaikan pertama. Emulator Android boleh tetap terbuka.

Cara termudah:

1. Ekstrak ZIP ke folder baru.
2. Klik dua kali `RUN_FIXTRACK_WINDOWS.bat`.
3. Skrip akan membersihkan cache, menjalankan `flutter pub get`, lalu `flutter run`.

Atau melalui PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\repair_and_run_windows.ps1
```

Setelah build pertama berhasil, aplikasi dapat dijalankan seperti biasa:

```powershell
flutter run
```

## Build APK

```powershell
flutter build apk --release
```

APK tersedia di:

```text
build\app\outputs\flutter-apk\app-release.apk
```

## Versi Android build

- Android Gradle Plugin: `8.9.2`
- Gradle Wrapper: `8.11.1`
- Kotlin Gradle Plugin: `2.2.10`
- JDK: `17`

Pastikan pemeriksaan berikut menunjukkan Java 17:

```powershell
java -version
flutter doctor -v
```

## Jika file masih terkunci

Restart Windows, jangan buka Android Studio terlebih dahulu, lalu klik `RUN_FIXTRACK_WINDOWS.bat`. Antivirus atau Windows Defender juga dapat menahan file `.cxx`; tambahkan folder project dan folder `D:\FlutterPubCache` ke pengecualian hanya bila error file-lock tetap muncul.

## Catatan kompatibilitas Flutter SDK terbaru

Project menggunakan `path: 1.9.1` karena `flutter_test` pada Flutter SDK terbaru mengunci paket `path` ke versi tersebut. Jangan menurunkannya ke `1.9.0`, karena akan menyebabkan `version solving failed` saat menjalankan `flutter pub get`.
