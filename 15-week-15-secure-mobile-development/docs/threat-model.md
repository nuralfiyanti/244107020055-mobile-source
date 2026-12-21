# Threat Model — `campus_notify` (Minggu 15)

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Aplikasi** | `campus_notify` (`com.example.campus_notify`) |
| **Proyek Firebase** | `campus-notify-92e50` |

---

## 1. Ruang Lingkup & Batas Kepercayaan (*Trust Boundaries*)

- **Perangkat Klien (Android):** Penyimpanan kredensial (`FlutterSecureStorage`), memori aplikasi (*in-memory cache*), log *runtime*, serta antarmuka UI (`LoginPage`, `NotesPage`, `ChatScreen`, `DebugPage`).
- **Jaringan & Backend / API Eksternal:** Komunikasi HTTPS ke endpoint autentikasi kampus, Gemini REST API (`generativelanguage.googleapis.com`), dan layanan Firebase (`FCM`, `Crashlytics`, `Analytics`).
- **Lingkungan Build & Repositori:** Konfigurasi `android/`, `pubspec.yaml`, berkas *signing* (`key.properties`, `*.jks`), serta alur CI/CD.

---

## 2. Tabel Aset & Ancaman (OWASP Mobile Top 10)

| No | Aset | Ancaman (OWASP M1–M10) | Kontrol Saat Ini | Tingkat Risiko Awal |
| :-: | :--- | :--- | :--- | :---: |
| 1 | **Token Auth, Refresh Token, & Gemini API Key** (`TokenStore`, `ai_api_key`) | **M1** (*Improper Credential Usage*), **M9** (*Insecure Data Storage*): Pencurian token atau API key dari perangkat yang di-*root* maupun repositori Git | Disimpan melalui `FlutterSecureStorage`; tidak di-*hardcode* di kode sumber; API key dikirim via header `x-goog-api-key` | **Sedang** |
| 2 | **Konfigurasi Firebase** (`google-services.json`, `firebase_options.dart`) | **M1** (*Improper Credential Usage*), **M8** (*Security Misconfiguration*): Penyalahgunaan API key klien atau akses proyek Firebase tidak sah | Pembatasan proyek `campus-notify-92e50` pada paket `com.example.campus_notify`; aturan akses Firebase belum diaudit menyeluruh | **Sedang** |
| 3 | **Cache Jaringan & Payload Notifikasi** (`_GetResponseCacheInterceptor`, `_searchCache`, FCM payload) | **M5** (*Insecure Communication*), **M6** (*Inadequate Privacy Controls*), **M9**: Kebocoran data sensitif melalui *cache* memori atau *deep link* notifikasi | Cache `Dio` dibatasi 50 entri/TTL 30 detik; rute notifikasi divalidasi awalan `/` pada `_routeFromMessage`; belum ada *certificate pinning* | **Sedang** |
| 4 | **Preferensi & Penyimpanan Lokal** (`FlutterSecureStorage`, status sesi) | **M9** (*Insecure Data Storage*), **M3** (*Insecure Authentication/Authorization*): Ekstraksi data lokal melalui cadangan (*backup*) Android atau *debugging* | `FlutterSecureStorage` untuk kredensial; `allowBackup` pada `AndroidManifest.xml` belum dinonaktifkan secara eksplisit | **Sedang** |
| 5 | **Log Aplikasi, Crashlytics, & Analytics** (`debugPrint`, `PushController.logs`, `AppMonitoring`) | **M6** (*Inadequate Privacy Controls*), **M8** (*Security Misconfiguration*): Kebocoran token, PII, atau *stack trace* internal ke logcat dan konsol pemantauan | Token disamarkan dengan `maskToken()` (12 karakter awal); Crashlytics dinonaktifkan di mode debug (`!kDebugMode`); log debug perlu diaudit | **Tinggi** |
| 6 | **Keystore & Integritas Build Rilis** (`signingConfigs`, `key.properties`, `*.jks`, `app-release.aab`/`apk`) | **M2** (*Inadequate Supply Chain Security*), **M7** (*Insufficient Binary Protections*): *Tampering* APK, penandatanganan memakai *debug key*, atau kebocoran *keystore* | `.gitignore` mengecualikan `key.properties`, `*.jks`, `*.keystore`, dan `local.properties`; `build.gradle.kts` rilis masih memakai `signingConfigs.getByName("debug")` | **Tinggi** |

