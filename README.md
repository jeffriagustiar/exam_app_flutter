# Ujian Online App (exam_test_app2)

A Flutter application designed for secure online exams with "Hard Validation" for Lock Task Mode.

## Fitur Utama
- **Auto-Kiosk Mode**: Mencoba mengunci aplikasi saat dijalankan.
- **Hard Validation**: Menutup aplikasi atau memblokir akses jika siswa tidak memilih "Got It" pada prompt sistem.
- **Real-time Monitoring**: Memantau status penguncian setiap 2 detik.
- **Lifecycle Protection**: Menutup aplikasi jika kehilangan fokus sebelum dikunci.

## Konfigurasi untuk Komputer Baru

Jika Anda memindahkan proyek ini ke laptop/komputer lain, ikuti langkah berikut:

### 1. Prasyarat (Prerequisites)
- **Flutter SDK**: [Instal Flutter](https://docs.flutter.dev/get-started/install) versi terbaru.
- **Android Studio / VS Code**: Gunakan salah satu untuk pengembangan.
- **Java JDK**: Pastikan JDK 17 atau yang terbaru sudah terinstal dan diatur di `JAVA_HOME`.
- **Android SDK**: Pastikan SDK Platform dan Build Tools sudah terinstal via Android Studio.

### 2. Instalasi Dependensi
Jalankan perintah berikut di folder root proyek:
```bash
flutter pub get
```

### 3. Konfigurasi Android
- Pastikan file `android/local.properties` sudah ada (biasanya otomatis dibuat saat `flutter run`). Jika tidak, buat manual dan arahkan ke lokasi SDK Anda:
  ```properties
  sdk.dir=C:/Users/USERNAME/AppData/Local/Android/Sdk
  ```

### 4. Menjalankan Aplikasi
Hubungkan HP Android atau aktifkan Emulator, lalu jalankan:
```bash
flutter run
```
**PENTING**: Karena ada perubahan pada kode Native (`MainActivity.kt`), jangan hanya menggunakan Hot Reload. Gunakan **Full Restart** jika mengubah logika penguncian.

## Struktur Penting
- `lib/main.dart`: Logika Flutter, Timer Monitoring, dan Lifecycle Observer.
- `android/app/src/main/kotlin/com/example/exam_test_app2/MainActivity.kt`: Logika Native untuk `startLockTask`, `isTargetLocked`, dan `closeApp`.

---
© 2026 Ujian Online Secure
