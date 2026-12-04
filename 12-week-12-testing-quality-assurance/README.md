## Jobsheet 12: Pengujian dan Jaminan Kualitas

**Nama:** Nur Alfiyanti <br>
**NIM:** 244107020055 - 17 <br>
**Kelas:** TI-3E <br>

----

## Tujuan Praktikum
1. Memahami piramida pengujian pada Flutter yang meliputi pengujian unit, pengujian widget, serta pengujian integrasi.
2. Menyusun skenario pengujian berdasarkan perilaku dengan pola Arrange, Act, Assert untuk kasus normal, kasus tepi, dan kasus gagal.
3. Menerapkan repository palsu (`FakeNotesRepository`) serta `ProviderScope` override agar pengujian berjalan cepat, terisolasi, dan deterministik.
4. Menjalankan pengujian integrasi pada perangkat fisik (`RMX3938` ID `0O65115G28104B77`) dan mengukur cakupan kode (*code coverage*).

## Struktur Proyek
* `lib/` : kode utama aplikasi `campus_notify`
  * `ai/` : layanan komunikasi Gemini AI (`ai_service.dart`)
  * `core/` : kelas kegagalan (*failures*) dan konfigurasi dasar
  * `data/` : klien HTTP Dio, penyimpanan token, dan repositori perangkat
  * `features/` : modul fitur autentikasi, catatan (`notes`), dan layar chat AI
  * `messaging/` : layanan notifikasi dorong Firebase Cloud Messaging
  * `pages/` & `providers/` : halaman antarmuka serta penyedia state Riverpod
* `test/` : kumpulan pengujian unit dan pengujian widget
  * `fakes/` : implementasi palsu khusus pengujian (`fake_notes_repository.dart`)
  * `features/notes/` : pengujian use case pencarian (`search_notes_test.dart`) dan halaman catatan (`notes_page_test.dart`)
* `integration_test/` : pengujian alur utama aplikasi secara menyeluruh (`app_test.dart`)
* `screenshots/` : direktori penyimpanan bukti tangkapan layar

## Cara Menjalankan
```bash
flutter pub get
flutter analyze
flutter test
flutter test --coverage
flutter test integration_test/app_test.dart -d 0O65115G28104B77
```

----

## LAPORAN PRAKTIKUM WEEK 12

<details open>
<summary><h3>1. Persiapan & Kondisi Baseline Awal</h3></summary>
<br>
<blockquote>

1. Proyek `campus_notify` disalin dari direktori `11-week-11-performance-optimization` ke `12-week-12-testing-quality-assurance` tanpa mengubah berkas pada minggu sebelumnya.
2. Dependensi `integration_test` (`sdk: flutter`) ditambahkan ke bagian `dev_dependencies` pada `pubspec.yaml`, kemudian diunduh melalui `flutter pub get`.
3. Kondisi baseline awal sebelum penambahan skenario pengujian baru mencatat:
   * `flutter analyze`: `No issues found!`
   * `flutter test`: **51 pengujian lulus** (`All tests passed!`)

</blockquote>
</details>

<details open>
<summary><h3>2. Rincian Pengujian Fitur Catatan (`notes`)</h3></summary>
<br>
<blockquote>

### A. Repository Palsu Terkendali (`test/fakes/fake_notes_repository.dart`)
`FakeNotesRepository` mengimplementasikan kontrak `NotesRepository` secara terukur tanpa ketergantungan jaringan maupun basis data eksternal. Kelas ini menyediakan data contoh deterministik, mencatat setiap query yang masuk (`recordedQueries`), serta menyediakan properti `failureToReturn` agar skenario gagal dapat diuji secara eksplisit tanpa mengubah error secara diam diam menjadi daftar kosong.

### B. Pengujian Unit & Kasus Tepi (`test/features/notes/search_notes_test.dart`)
Seluruh 6 skenario disusun dengan pola Arrange, Act, Assert:
1. **Kasus Normal:** pencarian kata kunci `'tugas'` cocok tanpa memperhatikan huruf besar maupun kecil.
2. **Kasus Kosong:** kata kunci yang tidak cocok mengembalikan daftar kosong tanpa error.
3. **Kasus Tepi (Teks Kosong):** query `''` mengembalikan seluruh 3 catatan yang tersedia.
4. **Kasus Tepi (Spasi Berlebih):** query `'   riverpod   '` dibersihkan menjadi `'riverpod'` sebelum dikirim ke repository.
5. **Kasus Tepi (Hanya Spasi):** query `'     '` dibersihkan menjadi `''` dan mengembalikan seluruh catatan.
6. **Kasus Gagal:** saat `failureToReturn` diisi `CacheFailure`, use case mengembalikan `(null, CacheFailure)` dan bukan daftar kosong.

### C. Pengujian Widget dengan `ProviderScope` Override (`test/features/notes/notes_page_test.dart`)
Menggunakan `ProviderScope(overrides: [notesRepositoryProvider.overrideWithValue(fakeRepository)])` tanpa jeda tetap yang tidak perlu:
1. **Tampilan Awal:** daftar catatan tampil lengkap tanpa tombol hapus (`Icons.clear`) dan tanpa status kosong.
2. **Input Pencarian & Tombol Hapus:** mengetik kata kunci menyaring daftar serta memunculkan `Icons.clear`; menekan tombol tersebut mengosongkan input dan memulihkan seluruh catatan.
3. **Status Kosong:** kata kunci yang tidak cocok menampilkan `Key('notes_empty_state')` beserta teks `Catatan tidak ditemukan`.
4. **Status Error:** kegagalan repository menampilkan pesan `Terjadi kesalahan:` pada layar, bukan status kosong.

### D. Pengujian Integrasi (`integration_test/app_test.dart`)
Menggunakan `IntegrationTestWidgetsFlutterBinding.ensureInitialized()` untuk menguji alur utama fitur catatan (tampilan awal daftar catatan, pencarian `'Riverpod'`, pemulihan daftar lewat tombol hapus, hingga status kosong) pada perangkat fisik **RMX3938** (ID `0O65115G28104B77`).

</blockquote>
</details>

<details open>
<summary><h3>3. Ringkasan Hasil Pemeriksaan Akhir & Cakupan Kode</h3></summary>
<br>
<blockquote>

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis Statis | `flutter analyze` | `No issues found!` |
| Pengujian Unit & Widget | `flutter test -r compact` | **55 test lulus** (`All tests passed!`) |
| Pengujian Integrasi Perangkat | `flutter test integration_test/app_test.dart -d 0O65115G28104B77` | Lulus pada perangkat RMX3938 |
| Cakupan Kode | `flutter test --coverage` | **479 / 620 baris (77.3%)** |

### Bukti Tangkapan Layar (`screenshots/`)

| Nama Berkas di `screenshots/` | Keterangan |
|---|---|
| `screenshots/Screenshot 2026-12-04 183113.png` | Hasil pemeriksaan analisis statis `flutter analyze` (`No issues found!`) |
| `screenshots/Screenshot 2026-12-04 183050.png` | Hasil eksekusi `flutter test -r compact` di terminal |
| `screenshots/Screenshot 2026-12-05 025642.png` | Hasil `flutter test --coverage` serta rekap cakupan `479/620 baris = 77.3%` |

![Hasil Analisis Statis](<screenshots/Screenshot 2026-12-04 183113.png>)
![Hasil Pengujian Unit dan Widget](<screenshots/Screenshot 2026-12-04 183050.png>)
![Hasil Cakupan Kode](<screenshots/Screenshot 2026-12-05 025642.png>)

</blockquote>
</details>

<details open>
<summary><h3>4. Refleksi</h3></summary>
<br>
<blockquote>

1. **Bug yang paling mungkin terlewat tanpa pengujian:**
  - Kesalahan penanganan error yang berubah secara diam diam menjadi daftar kosong ketika repository mengembalikan `Failure`, sehingga pengguna mengira data memang kosong padahal terjadi kegagalan sistem.
  - Kasus tepi pada input pencarian berupa spasi berlebih atau input hanya berisi spasi yang berpotensi gagal mencocokkan judul catatan bila pembersihan string tidak diuji.
  - Penumpukan state atau status tombol hapus (`Icons.clear`) yang tidak sinkron setelah kolom pencarian dibersihkan.

2. **Keseimbangan jumlah pengujian dan kecepatan eksekusi:**
  - Sebagian besar skenario ditempatkan pada pengujian unit dan widget memakai `FakeNotesRepository` serta `ProviderScope` override sehingga seluruh 55 pengujian selesai dijalankan dalam hitungan puluhan detik tanpa ketergantungan jaringan.
  - Pengujian integrasi pada perangkat fisik (`RMX3938`) difokuskan pada satu alur utama yang mewakili perjalanan pengguna dari awal hingga akhir agar waktu eksekusi tetap efisien.

3. **Evaluasi cakupan kode dan tindak lanjut pengujian:**
  - Cakupan kode mencapai **479 dari 620 baris (77.3%)**, yang menunjukkan cakupan pengujian pada keseluruhan suite proyek sudah berada pada tingkat yang cukup baik untuk mendeteksi regresi perilaku utama.
  - Sisa baris yang belum tercakup terutama berasal dari inisialisasi platform pada `main.dart`, konfigurasi rute penuh, serta cabang interaksi UI tertentu. Tindak lanjut berikutnya adalah menambah skenario pengujian widget untuk halaman lain dan jalur navigasi aplikasi.

</blockquote>
</details>