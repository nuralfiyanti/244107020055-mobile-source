# Security Review — `campus_notify` (Minggu 15)

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Target Audit** | `campus_notify` (`com.example.campus_notify` / `campus-notify-92e50`) |

---

## 1. Daftar Temuan Keamanan (`SEC-001` s.d. `SEC-009`) — Sebelum vs Sesudah

| ID | OWASP | Lokasi | Ringkasan Temuan | Sebelum | Sesudah & Tindakan |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **SEC-001** | M8/M9 | `AndroidManifest.xml` | `allowBackup` & `usesCleartextTraffic` belum diatur | Terbuka | **Selesai:** Set `allowBackup="false"` dan `usesCleartextTraffic="false"` |
| **SEC-002** | M7/M8 | `app/build.gradle.kts` | `release` memakai `debug` signing | Terbuka | **Terbuka / Fallback Debug:** Dukungan `key.properties` ditambahkan; APK lokal (`49.3MB`) masih memakai `CN=Android Debug` (lihat detail di bawah) |
| **SEC-003** | M5 | `api_client.dart` | `Dio` belum memakai *certificate pinning* | Terbuka | **Terjadwal:** HTTPS wajib aktif; pinning dijadwalkan saat domain produksi siap |
| **SEC-004** | M6/M9 | `push_service.dart`, `main.dart` | `debugPrint` payload/token tanpa guard debug | Terbuka | **Selesai:** Dibungkus `if (kDebugMode)` dengan `maskToken()` |
| **SEC-005** | M3 | `push_service.dart`, `main.dart` | Validasi rute notifikasi hanya cek awalan `/` | Terbuka | **Dimitigasi:** Cek awalan `/` dijaga unit test; *allowlist* di risk register |
| **SEC-006** | M1/M6 | `ai_service.dart`, `chat_screen.dart` | Regex privasi AI rentan *false positive/negative* | Terbuka | **Dievaluasi:** Diuji 12 unit test `AiService` (lihat Bagian 4) |
| **SEC-007** | M8 | `debug_page.dart`, `home_page.dart` | Rute `/debug` & `forceTestCrash` masih tampil | Terbuka | **Diterima (Beta):** Dipertahankan untuk uji beta; batasi `kDebugMode` sebelum rilis Play Store |
| **SEC-008** | M2 | `pubspec.yaml`, `settings.gradle.kts` | Peringatan KGP dari plugin Firebase | Terbuka | **Diterima:** Kompilasi bersih; pantau pembaruan plugin |
| **SEC-009** | M1 | `firebase_options.dart`, `google-services.json` | Konfigurasi klien Firebase ada di proyek | Terbuka | **Diterima:** Sesuai model klien Firebase dengan pembatasan paket `com.example.campus_notify` |

> **Catatan `SEC-002` (`apksigner`):** Verifikasi `app-release.apk` (`49.3MB`) mencatat `Verifies`, v2 = `true`, `Signer #1` = `C=US, O=Android, CN=Android Debug`, SHA-256 = `7a4e8de335c4b2fd359748ce8b1964f140845ca9e85fec05ede35e94017f8948`, SHA-1 = `5fbf13eb47b78d65435806e42e88cb72a1bd0054` ([apksigner-debug.txt](../screenshots/apksigner-debug.txt)). `key.properties` dan `*.jks`/`*.keystore` tetap terabaikan `.gitignore`.

---

## 2. Catatan Hardening Build Rilis (`minify`/`shrink` & Obfuscation)

Untuk distribusi produksi di luar uji beta internal:
- **Code Shrinking & Resource Shrinking:** Pada `android/app/build.gradle.kts` blok `buildTypes.release`, aktifkan `isMinifyEnabled = true` dan `isShrinkResources = true` (disertai aturan *keep* ProGuard untuk refleksi plugin Flutter/Firebase) untuk memperkecil ukuran APK/AAB dan menyulitkan *reverse engineering*.
- **Dart Obfuscation & Split Debug Info:** Jalankan build produksi dengan:
  ```bash
  flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
  ```
  Simpan folder `build/symbols` secara terpisah (tidak di-commit ke Git) untuk keperluan *deobfuscation* *stack trace* di Crashlytics.

---

## 3. Hasil Pemeriksaan Kondisi Awal & Regresi

| Pemeriksaan | Awal (Step 2) | Akhir (Sesudah Perbaikan) |
| :--- | :--- | :--- |
| `flutter analyze --fatal-infos` | `No issues found!` (`7.0s`) | `No issues found!` ([flutter-analyze.png](../screenshots/flutter-analyze.png), [analyze-test.txt](../screenshots/analyze-test.txt)) |
| `flutter test -r compact` | `+55: All tests passed!` | `+55: All tests passed!` ([flutter-test.png](../screenshots/flutter-test.png), [analyze-test.txt](../screenshots/analyze-test.txt)) |
| `AndroidManifest.xml` (`SEC-001`) | Tanpa `allowBackup` / cleartext | `allowBackup="false"`, `usesCleartextTraffic="false"` |
| `build.gradle.kts` (`SEC-002`) | Langsung `debug` signing | **Terbuka / Fallback Debug** ([apksigner-verify.png](../screenshots/apksigner-verify.png), [apksigner-debug.txt](../screenshots/apksigner-debug.txt)) |
| `debugPrint` FCM (`SEC-004`) | Tanpa guard `kDebugMode` | Dibungkus `if (kDebugMode)` |
| Obfuscation & Symbols | Belum diuji | `app-release.apk` (`49.3MB`) + 3 berkas `.symbols` ([obfuscate-build-symbols.png](../screenshots/obfuscate-build-symbols.png), [symbols-dir.txt](../screenshots/symbols-dir.txt)) |
| Status `.gitignore` | Terabaikan | Terverifikasi ([git-check-ignore.png](../screenshots/git-check-ignore.png), [git-check-ignore.txt](../screenshots/git-check-ignore.txt)) |

---

## 4. AI Challenge — Evaluasi Keamanan Fitur AI (`AiService` & `ChatScreen`)

1. **Analisis *False Positive*:**
   - Kata kunci `alamat` pada `_validatePrivacy()` dapat memblokir pertanyaan akademik umum seperti *"Di mana alamat website portal akademik?"* meskipun tidak berisi alamat rumah pribadi.
   - **Keputusan:** Tetap dipertahankan pada fase praktikum demi kehati-hatian privasi (*fail-safe*), dengan pesan pengecualian yang jelas agar pengguna dapat mengubah kalimatnya.
2. **Analisis *False Negative*:**
   - Nomor NIK atau nomor telepon yang dipisahkan spasi/tanda hubung (misalnya `3507-1234-5678-9012` atau `0812-3456-7890`) tidak tertangkap oleh pola `\b\d{16}\b` maupun `(08|\+62)\d{8,12}`.
   - Data sensitif lain seperti PIN atau nomor rekening juga belum masuk daftar kata kunci.
   - **Keputusan:** Dicatat sebagai tindak lanjut peningkatan regex normalisasi angka dan pengingat persisten pada `_SecurityBanner` di `ChatScreen`.
3. **Kredensial, Kuota, & Fallback:**
   - `ai_api_key` disimpan di `FlutterSecureStorage`, dikirim lewat header `x-goog-api-key` (bukan query string URL), respons error (`404`/`500`) tidak di-cache, serta rate limit dibatasi 20 request per sesi.
