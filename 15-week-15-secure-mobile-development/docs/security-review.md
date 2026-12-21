# Security Review — `campus_notify` (Minggu 15)

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Target Audit** | `campus_notify` (`com.example.campus_notify` / `campus-notify-92e50`) |

---

## 1. Daftar Temuan Keamanan (`SEC-001` s.d. `SEC-009`) — Sebelum vs Sesudah

| ID | Kategori / OWASP | Lokasi | Deskripsi Temuan | Status Sebelum | Status Sesudah & Tindakan |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **SEC-001** | M7 / M8 — Signing Config Rilis | `android/app/build.gradle.kts` | *Build type* `release` langsung memakai `signingConfigs.getByName("debug")`. | Terbuka (Tinggi) | **Dimitigasi sebagian:** Pembacaan `key.properties` ditambahkan (`signingConfigs.create("release")`) dengan *fallback* aman ke `debug` jika `key.properties` belum tersedia; `key.properties` dan `*.jks`/`*.keystore` tetap terabaikan `.gitignore`. |
| **SEC-002** | M8 / M9 — Android Backup & Cleartext | `android/app/src/main/AndroidManifest.xml` | Atribut `android:allowBackup="false"` dan `android:usesCleartextTraffic="false"` belum ditetapkan. | Terbuka (Sedang) | **Selesai:** Menambahkan `android:allowBackup="false"` dan `android:usesCleartextTraffic="false"` pada `<application>`. |
| **SEC-003** | M5 — Keamanan Jaringan | `lib/data/api_client.dart` | Klien HTTP `Dio` belum menerapkan *certificate pinning* untuk endpoint produksi. | Terbuka (Sedang) | **Terjadwal:** HTTPS wajib ditegakkan di manifest; *certificate pinning* dijadwalkan saat domain API produksi aktif. |
| **SEC-004** | M6 / M9 — Logging Token & Payload | `lib/messaging/push_service.dart`, `lib/main.dart` | `debugPrint('[FCM] data=${message.data}')` dan token berpotensi mencetak ke log. | Terbuka (Sedang) | **Selesai:** Membungkus `debugPrint` pada `push_service.dart` dan `main.dart` di dalam `if (kDebugMode)` serta mempertahankan `maskToken()`. |
| **SEC-005** | M3 — Validasi Deep Link & Rute | `lib/messaging/push_service.dart`, `lib/main.dart` | Rute notifikasi hanya memeriksa awalan `/`. | Terbuka (Sedang) | **Dimitigasi:** Validasi dasar awalan `/` tetap aktif dan dijaga oleh unit test `AppRoutes.fromFcmData`; *allowlist* penuh dicatat di risk register. |
| **SEC-006** | M1 / M6 — Privasi Input AI | `lib/ai/ai_service.dart`, `lib/features/chat_screen.dart` | Validasi privasi berbasis regex perlu dievaluasi terhadap *false positive* dan *false negative*. | Terbuka (Sedang) | **Dievaluasi:** Lihat bagian AI Challenge di bawah; diuji oleh 12 unit test `AiService`. |
| **SEC-007** | M8 — Halaman Debug di Build Rilis | `lib/pages/debug_page.dart`, `lib/features/auth/presentation/pages/home_page.dart` | Akses `/debug` dan `forceTestCrash` masih tampil di antarmuka. | Terbuka (Sedang) | **Diterima sementara (Beta):** Dipertahankan selama fase uji beta internal Minggu 14–15 agar verifikasi Crashlytics/Analytics dapat diuji; dijadwalkan pembatasan `kDebugMode` sebelum rilis Play Store. |
| **SEC-008** | M2 — Supply Chain & Peringatan KGP | `pubspec.yaml`, `android/settings.gradle.kts` | Plugin Firebase memicu peringatan KGP saat kompilasi Android. | Terbuka (Rendah) | **Diterima sementara:** Kompilasi tetap bersih tanpa galat; dipantau untuk pembaruan plugin *Built in Kotlin*. |
| **SEC-009** | M1 — Konfigurasi Klien Firebase | `lib/firebase_options.dart`, `android/app/google-services.json` | Berkas konfigurasi klien Firebase berada di proyek. | Terbuka (Rendah) | **Diterima:** Sesuai model keamanan Firebase klien dengan pembatasan paket `com.example.campus_notify` di konsol. |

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

| Pemeriksaan | Kondisi Awal (Step 2) | Sesudah Perbaikan (Step 3) |
| :--- | :--- | :--- |
| `flutter analyze --fatal-infos` | `No issues found!` (`7.0s`) | `No issues found!` (`4.9s`) |
| `flutter test -r compact` | `55 test lulus` (`All tests passed!`) | `55 test lulus` (`All tests passed!`) |
| `AndroidManifest.xml` | Tanpa `allowBackup` / `usesCleartextTraffic` | `android:allowBackup="false"`, `android:usesCleartextTraffic="false"` |
| `build.gradle.kts` | Langsung `signingConfigs.getByName("debug")` | Membaca `key.properties` jika ada, fallback aman ke `debug` |
| `debugPrint` FCM | Tanpa guard `kDebugMode` | Dibungkus `if (kDebugMode)` pada `push_service.dart` & `main.dart` |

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
