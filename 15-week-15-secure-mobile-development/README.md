# Laporan Praktikum 15 — Secure Mobile Development

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Mata Kuliah** | Pemrograman Mobile |
| **Pertemuan** | Minggu 15 |

---

## Tujuan

1. Menyusun *threat model* sederhana untuk mengidentifikasi aset penting, batas kepercayaan, dan ancaman OWASP Mobile Top 10 pada aplikasi `campus_notify`.
2. Melakukan audit keamanan statis dan konfigurasi terhadap kode Flutter, `AndroidManifest.xml`, `build.gradle.kts`, dan aturan `.gitignore`.
3. Menerapkan langkah *security hardening* yang aman tanpa merusak fungsionalitas aplikasi maupun regresi pengujian.
4. Menyusun *security review* dan *risk register* termasuk risiko sisa serta justifikasi penerimaannya.

---

## Persiapan

Proyek `campus_notify` (`com.example.campus_notify` / proyek Firebase `campus-notify-92e50`) disiapkan pada direktori `15-week-15-secure-mobile-development` dari salinan Minggu 14 tanpa menyertakan folder `build`, `.dart_tool`, `.gradle`, maupun berkas rahasia lokal (`local.properties`, `key.properties`, `*.jks`, `*.keystore`).

Dokumen pendukung praktikum:
* [docs/threat-model.md](docs/threat-model.md)
* [docs/security-review.md](docs/security-review.md)
* [docs/risk-register.md](docs/risk-register.md)

---

## Praktikum 1 — Threat Modeling & Identifikasi Aset

Dilakukan pemetaan 6 aset utama beserta ancaman OWASP M1–M10 pada [docs/threat-model.md](docs/threat-model.md):
1. **Token Auth, Refresh Token, & Gemini API Key** (`TokenStore`, `ai_api_key`) — M1, M9.
2. **Konfigurasi Firebase** (`google-services.json`, `firebase_options.dart`) — M1, M8.
3. **Cache Jaringan & Payload Notifikasi** (`_GetResponseCacheInterceptor`, `_searchCache`, FCM payload) — M5, M6, M9.
4. **Preferensi & Penyimpanan Lokal** (`FlutterSecureStorage`, status sesi) — M3, M9.
5. **Log Aplikasi, Crashlytics, & Analytics** (`debugPrint`, `PushController.logs`, `AppMonitoring`) — M6, M8.
6. **Keystore & Integritas Build Rilis** (`signingConfigs`, `key.properties`, `*.jks`, `app-release.aab`/`apk`) — M2, M7.

## Praktikum 2 — Audit Kode & Konfigurasi Awal

Pemeriksaan baseline sebelum perbaikan mencatat:
* `flutter analyze --fatal-infos`: `No issues found!` (`7.0s`).
* `flutter test -r compact`: `55 test lulus` (`All tests passed!`).
* Pemindaian `lib/` menemukan `debugPrint` payload FCM tanpa guard mode debug di `lib/messaging/push_service.dart:79`, `apiKey` klien Firebase di `lib/firebase_options.dart:56`, dan tidak ada API key Gemini atau kata sandi yang di-*hardcode*.
* `AndroidManifest.xml` belum mengatur `android:allowBackup="false"` dan `build.gradle.kts` masih langsung memakai `signingConfigs.getByName("debug")` pada `release`.
* `git check-ignore -v` memastikan `build/`, `.dart_tool/`, `.gradle/`, `local.properties`, `key.properties`, `*.jks`, dan `*.keystore` seluruhnya terabaikan oleh `.gitignore`.

## Praktikum 3 — Hardening `AndroidManifest.xml`

Pada `android/app/src/main/AndroidManifest.xml`, atribut berikut ditambahkan ke elemen `<application>`:
* `android:allowBackup="false"` untuk mencegah ekstraksi data lokal aplikasi melalui cadangan Android.
* `android:usesCleartextTraffic="false"` untuk memastikan komunikasi jaringan tidak memakai HTTP tidak terenkripsi.

## Praktikum 4 — Konfigurasi Release Signing & Kebersihan `.gitignore`

Pada `android/app/build.gradle.kts`, ditambahkan pembacaan `key.properties` untuk `signingConfigs.create("release")` pada `buildTypes.release`, dengan *fallback* aman ke `signingConfigs.getByName("debug")` apabila `key.properties` belum tersedia di lingkungan lokal. Berkas `key.properties`, `*.jks`, dan `*.keystore` tetap terabaikan oleh `.gitignore`.

## Praktikum 5 — Pembatasan Log Sensitif (`kDebugMode`)

Pada `lib/messaging/push_service.dart` dan `lib/main.dart`, pemanggilan `debugPrint` untuk payload FCM (`[FCM] data=...`) dan token (`maskToken(token)`) dibungkus di dalam `if (kDebugMode)` sehingga tidak mencetak informasi ke log pada *build* rilis.

## Praktikum 6 — Hardening Build Rilis (`minify`/`shrink` & Obfuscation)

Untuk persiapan distribusi produksi ke Play Store, dokumentasi di [docs/security-review.md](docs/security-review.md) mencatat langkah pengaktifan `isMinifyEnabled = true` & `isShrinkResources = true` pada `buildTypes.release` serta kompilasi dengan `--obfuscate --split-debug-info=build\symbols`. Pada verifikasi lokal telah dijalankan:
```bash
flutter build apk --release --obfuscate --split-debug-info=build\symbols
```
Perintah tersebut menghasilkan `build\app\outputs\flutter-apk\app-release.apk` (`49.3MB` / `51704737` byte) beserta berkas simbol `app.android-arm.symbols`, `app.android-arm64.symbols`, dan `app.android-x64.symbols` di `build\symbols` (terabaikan oleh `.gitignore`).

## Praktikum 7 — AI Challenge & Verifikasi Regresi

Evaluasi fitur AI (`AiService` & `ChatScreen`) mengidentifikasi potensi *false positive* pada kata kunci `alamat` dan *false negative* pada NIK/nomor telepon berpemisah spasi atau tanda hubung. Kredensial `ai_api_key` tetap aman di `FlutterSecureStorage` dan dikirim melalui header `x-goog-api-key`. Seluruh 55 pengujian regresi dan analisis statis lulus setelah seluruh perbaikan diterapkan.

---

## Hasil Pemeriksaan Akhir

| Pemeriksaan | Perintah / Target | Hasil Nyata |
| :--- | :--- | :--- |
| Analisis statis | `flutter analyze --fatal-infos` | `No issues found!` |
| Pengujian unit & widget | `flutter test -r compact` | `+55: All tests passed!` |
| Status `.gitignore` | `git check-ignore -v` | `build/`, `.dart_tool/`, `.gradle/`, `android/local.properties`, `android/key.properties`, `android/app/upload-keystore.jks`, `android/app/release.keystore` terabaikan |
| Build APK & Obfuscation | `flutter build apk --release --obfuscate --split-debug-info=build\symbols` | `build\app\outputs\flutter-apk\app-release.apk` (`49.3MB`) + `app.android-arm.symbols`, `app.android-arm64.symbols`, `app.android-x64.symbols` |
| Verifikasi Tanda Tangan APK | `java -jar "D:\Android\sdk\build-tools\35.0.0\lib\apksigner.jar" verify --verbose --print-certs build\app\outputs\flutter-apk\app-release.apk` | `Verifies`, v2 = `true`, `Signer #1` = `C=US, O=Android, CN=Android Debug`, SHA-256 = `7a4e8de335c4b2fd359748ce8b1964f140845ca9e85fec05ede35e94017f8948`, SHA-1 = `5fbf13eb47b78d65435806e42e88cb72a1bd0054` |
| Status `SEC-002` (Release Signing) | Evaluasi sertifikat `apksigner` | **Terbuka / Fallback Debug** (memakai `CN=Android Debug` karena `key.properties` produksi belum tersedia di lingkungan lokal) |

### Bukti Tangkapan Layar & Log (`screenshots/`)

| Bukti | Gambar / Log |
| :--- | :--- |
| **Analisis statis (`flutter analyze --fatal-infos`)** | ![Flutter Analyze](screenshots/flutter-analyze.png) |
| **Pengujian (`flutter test -r compact`)** | ![Flutter Test](screenshots/flutter-test.png) |
| **Verifikasi `.gitignore` (`git check-ignore -v`)** | ![Git Check Ignore](screenshots/git-check-ignore.png) |
| **Build rilis `--obfuscate --split-debug-info=build\symbols`** | ![Build Obfuscate & Symbols](screenshots/obfuscate-build-symbols.png) |
| **Verifikasi sertifikat APK (`apksigner`)** | ![APKSigner Verify](screenshots/apksigner-verify.png) |

Log teks lengkap juga tersimpan pada [analyze-test.txt](screenshots/analyze-test.txt), [git-check-ignore.txt](screenshots/git-check-ignore.txt), [symbols-dir.txt](screenshots/symbols-dir.txt), dan [apksigner-debug.txt](screenshots/apksigner-debug.txt).

---

## Dokumentasi Tugas, Ringkasan Temuan, & Risiko

* **Ringkasan Temuan (`SEC-001` s.d. `SEC-009`):** Seluruh status sebelum dan sesudah perbaikan terdokumentasi di [docs/security-review.md](docs/security-review.md).
* **Risiko yang Masih Perlu Ditangani & Risiko Sisa:**
  * `RSK-01` (`SEC-002`): Status **Terbuka / Fallback Debug** — menyiapkan `key.properties` dan *keystore* produksi di lingkungan rilis/CI Secrets sebelum publikasi.
  * `RSK-03` (`SEC-003`): Menerapkan *certificate pinning* pada `Dio` saat domain backend produksi aktif.
  * `RSK-05` (`SEC-006`): Meningkatkan normalisasi regex privasi AI untuk angka berpemisah spasi/tanda hubung.
  * `RSK-06` (`SEC-007`): Membatasi akses `DebugPage` (`/debug`) agar hanya aktif di `kDebugMode` sebelum rilis Play Store.
  * Detail lengkap dan justifikasi penerimaan risiko sisa tersedia di [docs/risk-register.md](docs/risk-register.md).

---

## Refleksi

1. **Aset atau celah keamanan mana yang paling kritis pada `campus_notify` dan mengapa?**
   Kredensial autentikasi (`TokenStore`), `ai_api_key` Gemini, serta *signing key* rilis (`key.properties`/`*.keystore`) adalah aset paling kritis karena kebocoran salah satunya dapat menyebabkan penyalahgunaan akun, pembengkakan kuota API, atau pemalsuan paket APK atas nama aplikasi.
2. **Bagaimana *trade-off* antara keamanan dan kemudahan *debugging*/pengembangan?**
   Membungkus log dengan `kDebugMode`, menonaktifkan `allowBackup`, dan menerapkan *obfuscation* meningkatkan keamanan di produksi, namun membuat penelusuran masalah pada perangkat rilis harus bergantung pada Crashlytics dan berkas simbol (`build/symbols`) serta menyulitkan inspeksi log langsung lewat `logcat`.
3. **Apa batas keamanan validasi sisi klien pada fitur AI (`AiService`) dan bagaimana memitigasi *false positive*/*false negative*?**
   Validasi regex sisi klien dapat menghasilkan *false positive* (misalnya kata `alamat` dalam konteks umum) dan *false negative* (angka sensitif berformat spasi/tanda hubung). Mitigasinya adalah menggabungkan normalisasi input sebelum pencocokan pola, edukasi UI melalui `_SecurityBanner`, dan pembatasan kuota per sesi.
4. **Langkah lanjutan apa yang wajib dilakukan sebelum rilis produksi penuh ke Play Store?**
   Menyiapkan *keystore* produksi + `key.properties` melalui Secrets CI, membatasi akses `/debug` hanya untuk mode nonproduksi, mengaktifkan `isMinifyEnabled`/`isShrinkResources` serta `--obfuscate`, dan memverifikasi hasil build rilis dengan `apksigner` serta pengujian perangkat nyata.

---

## Referensi Pendukung

* [OWASP Mobile Top 10 (2024)](https://owasp.org/www-project-mobile-top-10/)
* [Flutter Security Best Practices](https://docs.flutter.dev/security)
* [Android App Signing Documentation](https://developer.android.com/studio/publish/app-signing)
* [Firebase Security & App Check](https://firebase.google.com/docs/app-check)

