# Risk Register — `campus_notify` (Minggu 15)

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Proyek** | `campus_notify` (`15-week-15-secure-mobile-development`) |

---

## 1. Register Risiko

| ID Risiko | Terkait Temuan | Deskripsi Risiko | Dampak | Kemungkinan | Tingkat Risiko | Rencana Mitigasi & Pembaruan Step 3 | Pemilik | Status |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- | :--- |
| **RSK-01** | `SEC-002` | Artefak rilis ditandatangani dengan *debug key* jika dikirim ke jalur produksi | Tinggi | Sedang | **Tinggi** | `build.gradle.kts` sudah mendukung pembacaan `key.properties` dengan fallback aman ke `debug`; verifikasi `apksigner` pada `app-release.apk` masih memakai `CN=Android Debug` (v2 = `true`) | Nur Alfiyanti | **Terbuka / Fallback Debug** |
| **RSK-02** | `SEC-001` | Data aplikasi berpotensi tersalin melalui Android *backup* atau lalu lintas cleartext | Sedang | Rendah | **Rendah** | `android:allowBackup="false"` dan `android:usesCleartextTraffic="false"` sudah diterapkan di `AndroidManifest.xml` | Nur Alfiyanti | **Selesai** |
| **RSK-03** | `SEC-003` | Serangan *Man-in-the-Middle* jika endpoint produksi tidak divalidasi ketat | Tinggi | Rendah | **Sedang** | HTTPS ditegakkan di manifest; *certificate pinning* dijadwalkan saat backend produksi aktif | Nur Alfiyanti | Terbuka |
| **RSK-04** | `SEC-004`, `SEC-005` | Log payload FCM atau *deep link* tak tervalidasi membocorkan info internal | Sedang | Rendah | **Rendah** | `debugPrint` pada `push_service.dart` & `main.dart` sudah diguard `kDebugMode`; validasi rute `/` aktif dan diuji | Nur Alfiyanti | **Dimitigasi** |
| **RSK-05** | `SEC-006` | Pengguna tetap mengirim PII dengan format terpisah spasi/tanda hubung (*false negative*) | Sedang | Sedang | **Sedang** | `_SecurityBanner` aktif di UI; peningkatan normalisasi regex dijadwalkan sebelum rilis produksi | Nur Alfiyanti | Terbuka |
| **RSK-06** | `SEC-007` | Pengguna akhir mengakses `DebugPage` dan memicu `forceTestCrash` | Sedang | Rendah | **Rendah** | Dipertahankan selama uji beta internal; sembunyikan di luar `kDebugMode` sebelum rilis Play Store | Nur Alfiyanti | Terbuka |

---

## 2. Risiko Sisa (*Residual Risk*) & Justifikasi Penerimaan

| ID Risiko | Risiko Sisa | Justifikasi Penerimaan |
| :--- | :--- | :--- |
| **RSK-07** (`SEC-008`) | Peringatan KGP dari plugin Firebase pada build Gradle | Kompilasi rilis (`AAB`/`APK`) tetap berjalan normal tanpa error; diterima sementara sambil menunggu pembaruan resmi paket `firebase_*` yang mendukung *Built in Kotlin*. |
| **RSK-08** (`SEC-009`) | Konfigurasi klien Firebase (`google-services.json`, `firebase_options.dart`) bersifat publik di klien | Sesuai arsitektur Firebase, pengidentifikasi proyek klien memang disertakan pada aplikasi dan keamanannya ditangani melalui pembatasan *package name* + SHA-1 serta aturan sisi server. |
| **RSK-09** (`SEC-002`) | Pemakaian *debug signing* fallback saat `key.properties` belum dibuat di mesin pengembang (`CN=Android Debug`, SHA-1 `5fbf13eb47b78d65435806e42e88cb72a1bd0054`) | Diterima khusus untuk lingkungan praktikum lokal agar tidak menyimpan *keystore* produksi di repositori publik; wajib menyediakan `key.properties` sebelum rilis Play Store. |
