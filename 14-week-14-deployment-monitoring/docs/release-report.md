# Laporan Rilis Beta & Pemantauan — Minggu 14

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Proyek** | `campus_notify` (`14-week-14-deployment-monitoring`) |
| **Versi** | `1.0.0+1` |

---

## 1. Ringkasan Persiapan Rilis

1. Struktur proyek disalin dari `13-week-13-cicd-automation` tanpa menyertakan folder `build`, `.dart_tool`, `.gradle`, maupun berkas rahasia lokal (`local.properties`, `key.properties`, `*.jks`, `*.keystore`).
2. Konfigurasi Gradle tetap mempertahankan `AGP 9.1.1`, `Kotlin 2.3.20`, dan `Gradle 9.5.0`, dengan penambahan plugin `com.google.firebase.crashlytics` versi `3.0.7` dan pembaruan `com.google.gms.google-services` versi `4.4.4` di `android/settings.gradle.kts`.
3. Dependensi pemantauan dipasang pada `pubspec.yaml`: `firebase_core: ^4.15.0`, `firebase_crashlytics: ^5.4.1`, dan `firebase_analytics: ^12.6.1`.

---

## 2. Alur Rilis Beta & Pemantauan

| Tahap | Kegiatan | Status |
| :---: | :--- | :--- |
| 1 | Penyiapan versi `1.0.0+1` dan paket Firebase | Selesai |
| 2 | Penyiapan penangan galat di `lib/monitoring.dart` dan `lib/main.dart` | Selesai |
| 3 | Konfigurasi `flutterfire configure` untuk proyek `campus-notify-92e50` (Android) | Selesai |
| 4 | Verifikasi statis, pengujian unit/widget, serta kompilasi AAB dan APK rilis | Selesai |
| 5 | Distribusi ke perangkat uji (`0O65115G28104B77`) dan uji `beta_feedback_sent`, `recordTestNonFatal`, serta `forceTestCrash` | **Selesai** |

---

## 3. Hasil Kompilasi, Pengujian Perangkat, & Pemantauan

| Pemeriksaan | Perintah / Target | Hasil |
| :--- | :--- | :--- |
| Analisis statis | `flutter analyze --fatal-infos` | `No issues found!` (`7.2s`) |
| Pengujian | `flutter test -r compact` | `55 test lulus` (`All tests passed!`) |
| Build AAB rilis | `flutter build appbundle --release` | Berhasil (`app-release.aab`, `52.2MB`) |
| Build APK rilis | `flutter build apk --release` | Berhasil (`app-release.apk`, `52.5MB`) |
| Instalasi & uji perangkat | `adb -s 0O65115G28104B77 install -r` | `Success` (`RMX3938`, Play Protect aktif kembali setelah uji) |
| Firebase Crashlytics | Konsol Crashlytics (`campus-notify-92e50`, versi `1.0.0 - 1.0.0`) | Terverifikasi **1 crash** (`FlutterFirebaseCrashlyticsPlugin.crash$lambda$0`) dan **1 nonfatal** (`AppMonitoring.recordTestNonFatal`) |
| Firebase Analytics | Konsol Analytics (`campus-notify-92e50`) | Google Analytics baru diaktifkan; menunggu pengiriman batch event `beta_feedback_sent` |

### Catatan Kendala & Kompatibilitas

1. **Peluncuran awal di perangkat Realme (`RMX3938`):** Aplikasi sempat tertahan saat dibuka dari layar *installer*/keamanan sistem (`OplusAccessControlManagerService`), namun berjalan normal ketika diluncurkan langsung dari *launcher* maupun `adb shell am start`. Selain itu, tombol aksi uji pemantauan ditambahkan ke `lib/pages/debug_page.dart` agar dapat dipicu langsung dari perangkat.
2. **Kompatibilitas Plugin Firebase:** Gradle menampilkan peringatan bahwa `firebase_analytics`, `firebase_core`, dan `firebase_crashlytics` masih menerapkan Kotlin Gradle Plugin (KGP) secara langsung. Kompilasi tetap berhasil penuh tanpa galat, namun pembaruan versi plugin tersebut perlu dipantau agar mendukung *Built in Kotlin* pada versi Flutter mendatang.

---

## 4. Bukti Tangkapan Layar (`docs/screenshots/`)

| Bukti | Berkas |
| :--- | :--- |
| Ringkasan proyek Firebase (`campus-notify`) | ![Firebase Overview](screenshots/firebase-overview.png) |
| Halaman Events Firebase Analytics (baru diaktifkan) | ![Analytics Event](screenshots/analytics-event.png) |
| Laporan Crashlytics (1 crash dan 1 nonfatal) | ![Crashlytics Report](screenshots/crashlytics-report.png) |
| Halaman `Debug FCM` pada perangkat `RMX3938` | ![Device Debug FCM](screenshots/device-debug-fcm.jpg) |
| *SnackBar* `Event beta_feedback_sent terkirim` di perangkat | ![Device Analytics SnackBar](screenshots/device-analytics-snackbar.jpg) |
| *SnackBar* `Non-fatal error tercatat di Crashlytics` di perangkat | ![Device Crashlytics SnackBar](screenshots/device-crashlytics-snackbar.jpg) |

Tangkapan layar proses tambahan tersimpan pada folder `docs/screenshots/archive/`.
