# Laporan Praktikum 14 — Deployment dan Monitoring

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Mata Kuliah** | Pemrograman Mobile |
| **Pertemuan** | Minggu 14 |

---

## Tujuan

1. Menyiapkan versi aplikasi serta artefak rilis Android (`app-release.aab` dan `app-release.apk`) untuk distribusi beta.
2. Mengintegrasikan pemantauan galat serta *crash* menggunakan `firebase_crashlytics`.
3. Mencatat perilaku pengguna pada jalur uji beta menggunakan `firebase_analytics`.
4. Memahami konfigurasi Firebase (`flutterfire configure`), penandatanganan rilis, serta evaluasi pascarilis pada perangkat fisik.

---

## Persiapan

Proyek Minggu 14 berada pada direktori `14-week-14-deployment-monitoring` hasil salinan dari `13-week-13-cicd-automation` tanpa menyertakan folder `build`, `.dart_tool`, `.gradle`, maupun berkas sensitif (`local.properties`, `key.properties`, `*.jks`, `*.keystore`).

Konfigurasi build Android & Firebase yang digunakan:
* **Gradle & Plugin:** `AGP 9.1.1`, `Kotlin 2.3.20`, `Gradle 9.5.0`, `com.google.gms.google-services` `4.4.4`, dan `com.google.firebase.crashlytics` `3.0.7` pada `android/settings.gradle.kts`.
* **Versi & Dependensi (`pubspec.yaml`):** `version: 1.0.0+1`, `firebase_core: ^4.15.0`, `firebase_crashlytics: ^5.4.1`, dan `firebase_analytics: ^12.6.1`.
* **Konfigurasi Proyek Firebase:** `campus-notify-92e50` (`com.example.campus_notify`) melalui `flutterfire configure` yang menghasilkan `lib/firebase_options.dart`.

---

## Rancangan Alur Rilis Beta

| Tahap | Aktivitas | Keluaran | Status |
| :---: | :--- | :--- | :---: |
| 1 | Penyiapan versi `1.0.0+1` dan paket Firebase | `pubspec.yaml` siap rilis | Selesai |
| 2 | Integrasi penangan galat dan tombol uji monitoring | `lib/monitoring.dart`, `lib/main.dart`, dan `lib/pages/debug_page.dart` | Selesai |
| 3 | Konfigurasi `flutterfire configure` untuk `campus-notify-92e50` | `lib/firebase_options.dart` | Selesai |
| 4 | Verifikasi kualitas kode dan build rilis | `app-release.aab` (`52.2MB`) dan `app-release.apk` (`52.5MB`) | Selesai |
| 5 | Instalasi ke `RMX3938` (`0O65115G28104B77`) & pemantauan Firebase | Laporan Crashlytics (`1.0.0 - 1.0.0`), Analytics, dan `docs/release-report.md` | **Selesai** |

---

## Praktikum 1 — Konfigurasi Versi dan Dependensi

Baris `version: 1.0.0+1` pada `pubspec.yaml` menetapkan nama versi `1.0.0` dan nomor build `1`. Paket `firebase_crashlytics` (`^5.4.1`) serta `firebase_analytics` (`^12.6.1`) ditambahkan bersama `firebase_core` (`^4.15.0`), lalu diunduh melalui `flutter pub get`.

## Praktikum 2 — Integrasi `lib/monitoring.dart`, `main.dart`, dan `debug_page.dart`

Kerangka pemantauan dibuat pada `lib/monitoring.dart` di dalam kelas `AppMonitoring`:
* `initializeErrorHandlers()`: memasang `FlutterError.onError` (`recordFlutterFatalError`) dan `PlatformDispatcher.instance.onError` (`recordError` dengan `fatal: true`), serta menonaktifkan pengumpulan otomatis saat mode debug (`!kDebugMode`).
* `logBetaFeedbackSent()`: mengirim event `beta_feedback_sent` melalui `FirebaseAnalytics.instance.logEvent`.
* `recordTestNonFatal()`: mengirim laporan pengecualian nonfatal menggunakan `FirebaseCrashlytics.instance.recordError`.
* `forceTestCrash()`: memicu *crash* uji melalui `FirebaseCrashlytics.instance.crash()`.

Pada `lib/main.dart`, `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` diikuti `await AppMonitoring.initializeErrorHandlers();`, dan tiga tombol aksi uji dipasang pada `lib/pages/debug_page.dart` agar dapat dijalankan langsung dari perangkat.

## Praktikum 3 — Build Rilis AAB dan APK

Kompilasi rilis dijalankan secara lokal menggunakan:
```bash
flutter build appbundle --release
flutter build apk --release
```
Kedua perintah berhasil menghasilkan `app-release.aab` (`52.2MB`) dan `app-release.apk` (`52.5MB`). Peringatan yang muncul hanya terkait plugin `firebase_analytics`, `firebase_core`, dan `firebase_crashlytics` yang masih menerapkan Kotlin Gradle Plugin secara langsung.

## Praktikum 4 — Pengujian Event Analytics dan Crashlytics

Pengujian dijalankan langsung pada perangkat fisik **RMX3938** (ID `0O65115G28104B77`) setelah instalasi via `adb -s 0O65115G28104B77 install -r`:
1. Membuka halaman `Debug FCM` (`lib/pages/debug_page.dart`) dan memicu `logBetaFeedbackSent()` (`beta_feedback_sent`), `recordTestNonFatal()`, serta `forceTestCrash()`.
2. Setelah aplikasi ditutup paksa oleh `forceTestCrash()` dan dibuka kembali, **Firebase Crashlytics** (`campus-notify-92e50`, versi `1.0.0 - 1.0.0`) mencatat **1 crash** (`FlutterFirebaseCrashlyticsPlugin.crash$lambda$0`) dan **1 nonfatal** (`AppMonitoring.recordTestNonFatal`).
3. **Google Analytics** untuk proyek `campus-notify-92e50` baru diaktifkan di konsol sehingga data event menunggu pengiriman *batch* dari SDK.

## Praktikum 5 — Evaluasi Rilis Beta

* Kendala awal peluncuran dari layar *installer*/keamanan Realme (`OplusAccessControlManagerService`) teratasi saat aplikasi dijalankan dari *launcher* atau `adb shell am start`.
* Setelah pengujian instalasi APK rilis selesai, **Google Play Protect** diaktifkan kembali pada perangkat uji.
* Ringkasan lengkap status rilis dan kendala dicatat pada [docs/release-report.md](docs/release-report.md).

---

## Hasil Pemeriksaan Akhir

| Pemeriksaan | Perintah / Target | Hasil |
| :--- | :--- | :--- |
| Analisis statis | `flutter analyze --fatal-infos` | `No issues found!` |
| Pengujian unit & widget | `flutter test -r compact` | `55 test lulus` (`All tests passed!`) |
| Build AAB rilis | `flutter build appbundle --release` | Berhasil (`52.2MB`) |
| Build APK rilis | `flutter build apk --release` | Berhasil (`52.5MB`) |
| Instalasi ADB perangkat | `adb -s 0O65115G28104B77 install -r` | `Success` (`RMX3938`, Play Protect aktif kembali) |
| Crashlytics | Konsol Crashlytics (`campus-notify-92e50`, `1.0.0 - 1.0.0`) | **1 crash** dan **1 nonfatal** tercatat |
| Analytics | Konsol Google Analytics | Baru diaktifkan / menunggu *batch* |

Bukti tangkapan layar pada direktori `docs/screenshots/` (arsip proses pada `docs/screenshots/archive/`):

| Bukti | Berkas |
| :--- | :--- |
| Ringkasan proyek Firebase (`campus-notify`) | ![Firebase Overview](docs/screenshots/firebase-overview.png) |
| Halaman Events Firebase Analytics | ![Analytics Event](docs/screenshots/analytics-event.png) |
| Laporan Crashlytics (`1.0.0 - 1.0.0`: 1 crash dan 1 nonfatal) | ![Crashlytics Report](docs/screenshots/crashlytics-report.png) |
| Halaman `Debug FCM` pada perangkat `RMX3938` | ![Device Debug FCM](docs/screenshots/device-debug-fcm.jpg) |
| *SnackBar* `Event beta_feedback_sent terkirim` di perangkat | ![Device Analytics SnackBar](docs/screenshots/device-analytics-snackbar.jpg) |
| *SnackBar* `Non-fatal error tercatat di Crashlytics` di perangkat | ![Device Crashlytics SnackBar](docs/screenshots/device-crashlytics-snackbar.jpg) |

---

## Refleksi

1. **Mengapa Crashlytics dan Analytics perlu dipisahkan pengelolaannya pada `lib/monitoring.dart`?**
   Pemisahan ke modul tersendiri menjaga `main.dart` tetap ringkas dan memudahkan pemanggilan aksi uji maupun pencatatan event bisnis dari berbagai halaman (seperti `lib/pages/debug_page.dart`) tanpa mengulang konfigurasi.
2. **Mengapa penyiapan *keystore* rilis dan berkas lokal sensitif tidak disematkan langsung ke repositori?**
   Berkas *keystore* produksi, `key.properties`, dan `local.properties` memuat kredensial maupun jalur lingkungan lokal yang harus dikelola secara aman di luar riwayat Git publik.
3. **Apa tindak lanjut dari peringatan Kotlin Gradle Plugin pada plugin Firebase dan hasil Analytics?**
   Memantau pembaruan paket `firebase_core`, `firebase_crashlytics`, dan `firebase_analytics` agar mendukung *Built in Kotlin*, serta memverifikasi kemunculan event `beta_feedback_sent` di konsol Google Analytics setelah siklus *batch* selesai.
