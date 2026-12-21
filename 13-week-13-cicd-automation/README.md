# Laporan Praktikum 13 — CI/CD dan Otomatisasi

| Keterangan | Data |
| :--- | :--- |
| **Nama** | Nur Alfiyanti |
| **NIM** | 244107020055 |
| **Kelas** | TI-3E |
| **Mata Kuliah** | Pemrograman Mobile |
| **Pertemuan** | Minggu 13 |

---

## Tujuan

Setelah menyelesaikan codelab ini, mahasiswa mampu:

1. Menjelaskan alur CI/CD dari *commit* hingga artefak aplikasi;
2. Membuat *workflow* untuk format, analisis, *test*, dan *build* Android;
3. Menyimpan APK/AAB sebagai artefak yang dapat ditinjau;
4. Menggunakan *versioning* dan memahami batasan penyimpanan *secret*.

Proyek yang diperiksa berada pada folder `13-week-13-cicd-automation` di dalam repositori `244107020055-mobile-source`, dengan *pipeline* otomatis menggunakan **GitHub Actions** melalui *Pull Request* #33 (`develop` ke `main`).

---

## Persiapan dan Baseline

Repositori `244107020055-mobile-source` memuat proyek per minggu, sehingga berkas *workflow* diletakkan di *root* repositori (`.github/workflows/flutter-ci.yml`) dan seluruh perintah Flutter diarahkan ke folder proyek menggunakan `working-directory`.

Proyek Minggu 13 disalin dari folder Minggu 12 (`12-week-12-testing-quality-assurance`) dengan mengecualikan folder hasil kompilasi (`.dart_tool`, `build`, `.idea`, `coverage`) serta berkas sensitif lokal (`local.properties`, `key.properties`, `*.jks`, `*.keystore`).

Pemeriksaan lokal pada folder proyek sebelum *pipeline* tuntas:

| Pemeriksaan | Perintah | Hasil |
| :--- | :--- | :--- |
| **Format** | `dart format --output=none --set-exit-if-changed .` | `Formatted 44 files (0 changed)` |
| **Analisis** | `flutter analyze --fatal-infos` | `No issues found!` |
| **Test** | `flutter test -r compact` | `55 test lulus` (`All tests passed!`) |
| **Build Lokal** | `flutter build apk --release` | Berhasil menghasilkan `app-release.apk` (`51.8MB`) |

---

## Rancangan Pipeline

| No | Tahap | Perintah / Aksi | Tujuan |
| :---: | :--- | :--- | :--- |
| 1 | Checkout | `actions/checkout@v4` | Mengambil *source code* ke *runner* |
| 2 | Siapkan Java | `actions/setup-java@v4` (`temurin` 17) | Menyediakan JDK 17 yang kompatibel dengan Gradle |
| 3 | Siapkan Flutter | `subosito/flutter-action@v2` (`channel: stable`) | Menyiapkan Flutter SDK pada *runner* |
| 4 | Dependensi | `flutter pub get` | Mengunduh paket dependensi proyek |
| 5 | Format | `dart format --output=none --set-exit-if-changed .` | Memastikan konsistensi gaya penulisan kode Dart |
| 6 | Analisis statis | `flutter analyze --fatal-infos` | Menangkap *warning* dan *info* sebelum *merge* |
| 7 | Test | `flutter test --coverage` | Memastikan seluruh pengujian unit dan widget lulus |
| 8 | Build APK | `flutter build apk --release` | Menghasilkan berkas instalasi dan uji internal |
| 9 | Build AAB | `flutter build appbundle --release` | Menghasilkan format distribusi Android |
| 10 | Artefak | `actions/upload-artifact@v4` (`android-builds`) | Menyimpan `app-release.apk` dan `app-release.aab` selama 7 hari |

Jika salah satu tahap gagal, *job* berhenti dan tahap berikutnya tidak dijalankan.

---

## Praktikum 1 — Workflow CI

Berkas `.github/workflows/flutter-ci.yml`:

```yaml
name: Flutter CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  test-and-build:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: 13-week-13-cicd-automation
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - uses: subosito/flutter-action@v2
        with:
          channel: stable

      - run: flutter pub get
      - run: dart format --output=none --set-exit-if-changed .
      - run: flutter analyze --fatal-infos
      - run: flutter test --coverage
      - run: flutter build apk --release
      - run: flutter build appbundle --release

      - uses: actions/upload-artifact@v4
        with:
          name: android-builds
          path: |
            13-week-13-cicd-automation/build/app/outputs/flutter-apk/app-release.apk
            13-week-13-cicd-automation/build/app/outputs/bundle/release/app-release.aab
          if-no-files-found: error
          retention-days: 7
```

---

## Praktikum 2 — Pemeriksaan Lokal

Sebelum mengandalkan *runner* jarak jauh, pemeriksaan lokal dijalankan langsung di `D:\244107020055-mobile-source\13-week-13-cicd-automation`:

1. `dart format --output=none --set-exit-if-changed .` pada awalnya melaporkan 17 dari 44 berkas perlu dirapikan. Seluruh berkas dirapikan menggunakan `dart format .` sehingga pemeriksaan ulang mencatat `44 files (0 changed)`.
2. `flutter analyze --fatal-infos` mencatat `No issues found!`.
3. `flutter test -r compact` mencatat seluruh 55 pengujian lulus tanpa perubahan perilaku.
4. `flutter build apk --release` berhasil membangun `build\app\outputs\flutter-apk\app-release.apk` (`51.8MB`).

---

## Praktikum 3 — Build APK/AAB dan Artefak

Langkah `flutter build apk --release` dan `flutter build appbundle --release` dijalankan pada *job* `test-and-build` setelah pengujian lulus, lalu hasilnya dikumpulkan ke artefak `android-builds` (`app-release.apk` dan `app-release.aab`) menggunakan `actions/upload-artifact@v4` dengan `if-no-files-found: error` dan `retention-days: 7`.

*Build* yang sukses di CI menunjukkan berkas rilis berhasil dikompilasi, namun tetap perlu ditinjau secara manual sebelum rilis produksi.

---

## Praktikum 4 — Versioning dan Rahasia

Versi aplikasi diatur pada `pubspec.yaml` dengan format `versi+build` (misalnya `1.0.0+1`) dan mengikuti kaidah *semantic versioning* (`major.minor.patch+build`).

| Hal | Perlakuan |
| :--- | :--- |
| **Material *signing* produksi** | Disimpan di GitHub Actions Secrets; hanya dipakai pada *workflow* rilis yang dibatasi |
| **Nilai `--dart-define`** | Bukan rahasia karena dapat diekstrak dari berkas aplikasi |
| ***Pull request* dari *fork*** | Tidak mendapat akses ke Secrets |
| **Berkas sensitif lokal** | `key.properties`, `*.jks`, `*.keystore`, dan `local.properties` tidak dikirim ke repositori |

---

## Praktikum 5 — Menjalankan Workflow dan Kendala

*Workflow* dijalankan melalui *Pull Request* #33 (`develop` ke `main`, lalu digabungkan pada *commit* `e653a6a`). Riwayat *commit* pada *pull request* tersebut mencakup:

| Commit | Ringkasan Perubahan | Hasil |
| :--- | :--- | :--- |
| `d70f4e9` | Menambahkan *workflow* GitHub Actions dan proyek minggu 13 | Gagal pada tahap awal CI |
| `64f6f8d` | Merapikan indentasi *workflow* `flutter-ci.yml` | Gagal pada tahap awal CI |
| `0744f50` | Menyertakan `pubspec.yaml` dan memperbaiki indentasi *workflow* | Gagal pada analisis info lint |
| `4b811b1` | Mengabaikan info lint `deprecated_member_use` untuk kompatibilitas CI | Gagal karena `analysis_options.yaml` terabaikan `.gitignore` |
| `d9ebf90` | Melacak `analysis_options.yaml` dengan konfigurasi `deprecated_member_use` | Gagal karena folder `android/` terabaikan `.gitignore` |
| `33eb2f1` | Menyertakan berkas proyek Android untuk *build* rilis | Gagal pada ketidakcocokan Java/Gradle |
| `af0f3c7` | Menyiapkan Java 17 Temurin untuk kompatibilitas Gradle | Gagal karena versi Gradle di bawah minimum |
| `73e8756` | Menaikkan Gradle *wrapper* ke `9.3.1` | Gagal karena AGP masih versi `8.11.1` |
| `79af35c` | Menaikkan AGP ke `9.1.1`, Kotlin ke `2.3.20`, dan Gradle ke `9.5.0` | **Lulus (`All checks have passed`)** |

### Kendala yang Ditemui dan Perbaikannya

| Gejala | Penyebab | Perbaikan |
| :--- | :--- | :--- |
| 11 pesan info `deprecated_member_use` pada `package:flutter/material.dart` menggagalkan `flutter analyze --fatal-infos` | Flutter SDK pada *runner* menandai impor tersebut sebagai info dan `analysis_options.yaml` belum terlacak | Menambahkan `deprecated_member_use: ignore` di `analysis_options.yaml` lalu melacaknya ke Git (`d9ebf90`) |
| `PathNotFoundException` pada `android/app/build.gradle` di *runner* | Folder `android/` terabaikan oleh `.gitignore` sehingga tidak ikut dikirim | Memasukkan berkas proyek Android yang diperlukan ke Git tanpa folder hasil kompilasi maupun *cache* (`33eb2f1`) |
| Ketidakcocokan Java `25.0.5` dengan Gradle `8.14.3` | *Runner* memakai Java `25.0.5` secara bawaan | Menambahkan `actions/setup-java@v4` dengan distribusi `temurin` versi `17` (`af0f3c7`) |
| Versi Gradle di bawah batas minimum plugin Flutter (`9.3.1`) | `gradle-wrapper.properties` masih menggunakan versi `8.14.3` | Memperbarui Gradle *wrapper* ke `9.3.1` (`73e8756`) lalu menyelaraskannya ke `9.5.0` |
| Versi Android Gradle Plugin (`8.11.1`) di bawah minimum Flutter (`9.1.1`) | Konfigurasi `settings.gradle.kts` dan Kotlin masih versi lama | Menaikkan AGP ke `9.1.1`, Kotlin ke `2.3.20`, dan Gradle *wrapper* ke `9.5.0` (`79af35c`) |
| HTTP `429 Too Many Requests` dari `repo.maven.apache.org` saat `flutter build apk --release` (`settings.gradle.kts:20`) | *Runner* GitHub Actions selalu mengunduh ulang dependensi Kotlin/Gradle dari Maven Central tanpa *cache* | Menambahkan `cache: true` pada `subosito/flutter-action@v2` serta `actions/cache@v4` untuk `~/.gradle/caches`, `~/.gradle/wrapper`, dan `~/.pub-cache` di `.github/workflows/flutter-ci.yml` |

Setelah *commit* `79af35c` masuk, `Flutter CI / test-and-build (pull_request)` dan `Flutter CI / test-and-build (push)` lulus seluruhnya, dan *Pull Request* #33 berhasil digabungkan ke *branch* `main`.

---

## Dokumentasi Tugas

### Pemeriksaan yang Dijalankan

* *Workflow* menjalankan langkah *checkout*, *setup* Java 17 Temurin, *setup* Flutter, `flutter pub get`, pemeriksaan format (`dart format --output=none --set-exit-if-changed .`), `flutter analyze --fatal-infos`, `flutter test --coverage`, `flutter build apk --release`, `flutter build appbundle --release`, dan unggah artefak `android-builds`.
* Pengujian integrasi (`integration_test`) pada perangkat fisik maupun emulator tetap dijalankan secara terpisah di luar *pipeline* dasar.

### Risiko Keamanan yang Masih Perlu Ditangani

| Risiko | Penanganan yang Direncanakan |
| :--- | :--- |
| *Build* rilis belum ditandatangani dengan *keystore* produksi | Simpan *keystore* dan kredensial di GitHub Actions Secrets; gunakan hanya pada *workflow* rilis terkontrol |
| Nilai `--dart-define` dapat diekstrak dari aplikasi | Jangan menyimpan *secret* sensitif di `--dart-define`; pindahkan rahasia ke sisi *server* |
| *Pull request* dari *fork* tidak mendapat Secrets | Hindari ketergantungan *job* PR publik/*fork* pada Secrets |
| Versi *action* (`checkout@v4`, `setup-java@v4`, `flutter-action@v2`, `upload-artifact@v4`) dapat berubah | Pantau pembaruan versi *action* dan pertahankan konfigurasi yang stabil |
| *Pipeline* belum mengunggah ke Google Play dan belum menguji perangkat | Lakukan uji manual di perangkat, tinjau izin aplikasi, dan lakukan persetujuan sebelum rilis |
| Konfigurasi `.gitignore` yang kurang tepat dapat melewatkan berkas penting atau meloloskan rahasia | Periksa `git status` dan `git ls-files` sebelum *commit*; pastikan berkas *keystore* dan `local.properties` tetap terabaikan |

---

## Hasil Pemeriksaan Akhir

Berikut bukti tangkapan layar yang tersimpan pada folder `screenshots/`:

| Bukti | Berkas |
| :--- | :--- |
| **Pull request #33 dan status checks** | ![Pull request #33 dan status checks]![alt text](<screenshoot/Screenshot 2026-12-15 235024.png>)
|
| **Pull request #33 merged ke main** | ![Pull request #33 merged ke main]![alt text](<screenshoot/Screenshot 2026-12-16 004347.png>)|

---

## Refleksi

### 1. Masalah apa yang ditemukan otomatis sebelum perubahan digabungkan?

Kegagalan *build* pada lingkungan *runner* yang bersih serta ketidaksesuaian versi *toolchain* (Java, Gradle, dan Android Gradle Plugin) yang tidak langsung terlihat saat *build* lokal sudah berjalan. Selain itu, berkas proyek Android serta `analysis_options.yaml` yang sebelumnya terabaikan oleh `.gitignore` dan pesan info analisis statis dapat terdeteksi lebih awal pada *pull request* sebelum perubahan digabungkan ke *branch* tujuan.

### 2. Informasi apa yang dibutuhkan untuk menyelidiki build yang gagal?

Nama *step* yang gagal beserta pesan galat lengkap pada log *step* tersebut (misalnya berkas yang tidak ditemukan atau versi AGP/Gradle yang tidak memenuhi syarat). Informasi pendukung yang diperlukan meliputi *branch* sumber dan tujuan *pull request*, `working-directory`, versi Java/Gradle/AGP/Flutter yang aktif, hasil `git status` atau `git ls-files` untuk memastikan berkas benar ada di repositori, serta riwayat *commit* untuk melihat perubahan mana yang memicu atau memperbaiki kegagalan.

### 3. Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?

Penandatanganan rilis dengan *keystore* produksi dan pengelolaan GitHub Actions Secrets, pengujian APK/AAB di perangkat nyata maupun emulator, peninjauan izin aplikasi serta konfigurasi rilis (`applicationId`, versi, dan *manifest*), serta persetujuan akhir sebelum publikasi. *Check* CI yang hijau menandakan *pipeline* otomatis berhasil dilalui, namun belum menggantikan pemeriksaan manual sebelum rilis.

