## Jobsheet 9: AI-Assisted Development

**Nama:** Nur Alfiyanti <br>
**NIM:** 244107020055 - 17 <br>
**Kelas:** TI-3E <br>

----

## Struktur Project
- `07-week-7-clean-architecture/campus_notify/` : basis kode aplikasi utama
  - `lib/features/notes/` : modul catatan kuliah hasil kolaborasi AI (Clean Architecture)
    - `domain/` : entity `Note`, interface `NotesRepository`, dan `SearchNotesUseCase` (murni Dart)
    - `data/` : `NotesRepositoryImpl` dengan in-memory/SQLite mock filter
    - `presentation/` : halaman UI `NotesPage` (search bar + empty state) & state provider `NotesNotifier`
  - `test/features/notes/` : kumpulan unit test usecase & widget test UI
- `09-week-9-ai-assisted-development/` : modul laporan portofolio Week 9
  - `docs/ai-log.md` : catatan log Formula 5 Slot, hasil output AI, dan audit verifikasi
  - `screenshots/` : bukti tangkapan layar pengujian mesin & antarmuka

## Cara Menjalankan
```bash
cd 07-week-7-clean-architecture/campus_notify
flutter pub get
flutter run
```

Untuk menjalankan seluruh pengujian unit & widget test fitur notes:
```bash
flutter test test/features/notes/
flutter analyze
```

----

## LAPORAN PRAKTIKUM WEEK 09

<details>
<summary><h3>1. Konsep Workflow AI, Halusinasi, dan Formula 5 Slot</h3></summary>
<br>
<blockquote>

## 1. Siklus Workflow AI-Assisted Development
Dalam pengembangan fitur pencarian catatan ini, diterapkan enam langkah kerja saat memanfaatkan bantuan AI:
1. **Prompt** : Menyusun instruksi dengan konteks dan batasan arsitektur menggunakan Formula 5 Slot (tanpa token atau kredensial sensitif).
2. **Generate** : Menyusun draf kode atau solusi awal dari keluaran AI.
3. **Verify** : Membaca kode baris per baris, memeriksa kemungkinan API fiktif, dan memastikan tidak ada ketergantungan yang tidak diperlukan.
4. **Test** : Memvalidasi perilaku kode dengan `flutter analyze` dan `flutter test`.
5. **Refactor** : Memecah fungsi yang terlalu panjang (< 40 baris) serta menjaga kepatuhan terhadap Clean Architecture.
6. **Explain** : Memastikan alur kerja kode dipahami dan dapat dijelaskan secara mandiri.

---

## 2. Formula 5 Slot Prompting
Instruksi disusun dengan lima bagian utama agar hasilnya lebih terarah:
- **Peran** : Senior Flutter Developer
- **Konteks** : Feature-first Clean Architecture (`presentation -> domain <- data`), Riverpod, dan SQLite mock.
- **Tugas** : Menambahkan fitur pencarian judul catatan (*notes search*) dan tampilan Empty State.
- **Batas** : Maksimal sekitar 80 baris per komponen, tidak meletakkan logika filter di dalam widget UI, dan menjaga layer domain bebas dari import Flutter, Dio, maupun SQLite.
- **Output** : Kode Use Case, Repository, State Notifier, halaman widget, serta unit test dan widget test.

---

## 3. Tiga Pola Halusinasi AI yang Diantisipasi

| Pola Halusinasi | Gejala di Flutter | Cara Membuktikan & Menolak |
|---|---|---|
| **Method Fiktif** | Usulan method helper yang tidak ada di SDK Dart atau Flutter. | Dicek melalui autocomplete editor dan dokumentasi resmi `pub.dev`. |
| **Package / API Kadaluarsa** | Penggunaan API lama atau paket yang tidak ada di `pubspec.yaml` (misalnya `StateProvider` yang sudah tidak dipakai). | Terbukti dari error analisis statis saat menjalankan `flutter analyze`. |
| **Logika Yakin tapi Salah** | Filter pencarian masih *case-sensitive* atau keliru saat menerima spasi berlebih (*whitespace*). | Dibuktikan melalui skenario *edge case* pada unit test. |

</blockquote>
</details>

<br>

<details>
<summary><h3>2. Praktikum 1 & 2: Domain, Data, dan Unit Testing</h3></summary>
<br>
<blockquote>

## 1. Implementasi Domain & Data Layer
- **`Note` (Entity)**: Entitas data catatan (`id`, `title`, `content`, `updatedAt`) tanpa ketergantungan pada framework UI atau database.
- **`NotesRepository` (Contract)**: Interface yang mendefinisikan `searchNotesByTitle(String query)`.
- **`SearchNotesUseCase`**: Melakukan sanitasi query dengan `query.trim()` sebelum meneruskannya ke repository.
- **`NotesRepositoryImpl`**: Menjalankan pencarian *case-insensitive* menggunakan `toLowerCase().contains()`.

---

## 2. Hasil Verifikasi Unit Test
Seluruh skenario pengujian Use Case dan Repository lulus:

```text
00:00 +0: SearchNotesUseCase: Pencarian cocok secara case-insensitive
00:00 +1: SearchNotesUseCase: Pencarian tidak ada mengembalikan list kosong
00:00 +2: SearchNotesUseCase: Query kosong mengembalikan seluruh catatan
00:00 +3: SearchNotesUseCase: Query dengan spasi berlebih ditangani dengan baik (sanitized trim)
00:00 +4: All tests passed!
```

</blockquote>
</details>

<br>

<details>
<summary><h3>3. Praktikum 3: Presentation Layer & Widget Testing</h3></summary>
<br>
<blockquote>

## 1. Arsitektur State & UI
- **`notes_provider.dart`**: Mengelola state asinkron daftar catatan dan mendelegasikan proses pencarian ke `SearchNotesUseCase`.
- **`notes_page.dart`**: Menampilkan search bar, daftar catatan, dan **Empty State** (`Key('notes_empty_state')`) ketika hasil pencarian kosong.
- **Pemisahan Tanggung Jawab**: Logika filter string (`.contains`) dan akses data tidak diletakkan langsung di dalam widget UI.

---

## 2. Hasil Verifikasi Widget Test
Pengujian widget memastikan tampilan daftar dan peralihan ke Empty State berjalan sesuai ekspektasi:

```text
00:00 +4: NotesPage: Menampilkan daftar catatan saat halaman pertama kali dibuka
00:02 +5: NotesPage: Menampilkan pesan kosong (Empty State) saat query tidak cocok
00:03 +6: All tests passed!
```

</blockquote>
</details>

<br>

<details open>
<summary><h3>4. Bab 6 & 7: AI Challenge & Refactoring</h3></summary>
<br>
<blockquote>

## 1. Tabel Verifikasi Saran AI (Terima vs Tolak)

Catatan prompt dan riwayat iterasi tersimpan di [`docs/ai-log.md`](./docs/ai-log.md).

| No | Komponen / Usulan AI | Status Keputusan | Alasan Teknis & Bukti |
|:--:|:---|:---:|:---|
| 1 | Sanitasi input query (`trim()`) dan pencarian *case-insensitive* | **Diterima** | Menghindari hasil kosong akibat spasi tambahan dari keyboard dan terverifikasi lewat unit test. |
| 2 | Pemecahan method `build()` menjadi fungsi helper kecil (< 40 baris) | **Diterima** | Method `build()` yang panjang dipecah menjadi `_buildSearchBar()`, `_buildEmptyState()`, dan `_buildNotesList()` agar lebih mudah dibaca dan diuji. |
| 3 | Mengganti tuple `(List<Note>?, Failure?)` dengan package luar (`fpdart` / `Either`) | **Ditolak** | Menambah dependensi eksternal tanpa kebutuhan mendesak; *Record Tuple* bawaan Dart 3 sudah mencukupi. |
| 4 | Menempatkan file test di dalam folder `lib/` | **Direfactor** | Lokasi file test dipindahkan ke `test/features/notes/` agar struktur kode sumber dan pengujian tetap terpisah. |

---

## 2. Bukti Sterilitas Layer (Audit Grep)
Pengecekan import pada layer domain untuk memastikan tidak ada ketergantungan pada package UI/HTTP/SQLite:

```powershell
Select-String -Path "lib\features\notes\domain\**\*.dart" -Pattern "import 'package:flutter", "import 'package:dio", "import 'package:sqflite"
```
> **Hasil:** Tidak ada kecocokan (*No matches found*) — layer domain tetap murni Dart.

---

## 3. Bukti Mesin Hijau Final
Hasil analisis statis dan pengujian akhir:

```text
Analyzing campus_notify...
No issues found! (ran in 10.5s)
```
```text
00:03 +6: All tests passed!
```

</blockquote>
</details>

<br>

<details>
<summary><h3>5. Bab 8: Refleksi dan Referensi Pendukung</h3></summary>
<br>
<blockquote>

## 1. Refleksi Individu

### a. Satu halusinasi AI apa yang ditemukan dan bagaimana membuktikannya?
- **Temuan:** Keluaran awal sempat menyarankan penggunaan `StateProvider` lama dan menempatkan file test `notes_page_test.dart` di dalam folder `lib/features/notes/`.
- **Pembuktian:** Saat `flutter analyze` dijalankan, muncul error terkait simbol yang tidak dikenali dan import `flutter_test` di luar target pengujian, sehingga saran tersebut tidak dipakai mentah-mentah.

### b. Prompt mana yang paling membantu dan apa yang Anda ubah?
- **Prompt yang Paling Membantu:** Prompt yang menyertakan batasan arsitektur secara jelas, seperti larangan menaruh logika filter di widget UI, kewajiban memanggil Use Case, dan penyediaan Empty State.
- **Perubahan Cara Prompting:** Dari permintaan umum menjadi prompt terstruktur dengan Formula 5 Slot lengkap dengan batas ukuran fungsi dan arah ketergantungan `presentation -> domain <- data`.

### c. Satu refactor apa yang dilakukan pada kode hasil generasi?
- **Refactor:** Memecah method `build()` pada `notes_page.dart` yang semula lebih dari 100 baris menjadi fungsi helper yang lebih ringkas (`_buildSearchBar()`, `_buildEmptyState()`, dan `_buildNotesList()`) masing-masing di bawah 40 baris.

### d. Keputusan terima/tolak mana yang paling sulit?
- **Keputusan:** Menolak usulan penambahan package `fpdart` (`Either<Failure, List<Note>>`).
- **Alasan:** Meskipun tampak rapi secara tipe, menambah library pihak ketiga hanya untuk kebutuhan ini dinilai kurang praktis dibanding memakai *Record Tuple* bawaan Dart 3.

---

## 2. Referensi Pendukung
1. [Flutter Documentation: Static Analysis & Linter Rules](https://docs.flutter.dev/tools/analysis)
2. [Dart Official: Records and Patterns in Dart 3](https://dart.dev/language/records)
3. [Riverpod Official Documentation](https://riverpod.dev/docs/introduction/getting_started)
4. [GitHub Copilot: Best Practices for Prompt Engineering](https://docs.github.com/en/copilot/using-github-copilot/best-practices-for-using-github-copilot)
5. [Learn Dart in Y Minutes](https://learnxinyminutes.com/docs/dart/)

</blockquote>
</details>

## Lampiran Bukti Screenshoot
**Gambar 1: Bukti Test & Analyze Hijau**
*(Terminal menunjukkan `+6: All tests passed!` dan `No issues found!`)*
![Test & Analyze Hijau](<screenshots/Screenshot 2026-11-15 015653.png>)
![](<screenshots/Screenshot 2026-11-15 020212.png>)


**Gambar 2: Bukti Halaman Notes (Daftar Catatan)**
*(UI menampilkan Search Bar dan daftar catatan)*
![](<screenshots/WhatsApp Image 2026-11-15 at 11.02.21 (1).jpeg>)
![UI Notes](<screenshots/WhatsApp Image 2026-11-15 at 11.02.21.jpeg>)

**Gambar 3: Bukti Empty State (Pencarian Kosong)**
*(UI menampilkan pesan kosong saat kata kunci tidak ditemukan)*
![Empty State](<screenshots/WhatsApp Image 2026-12-04 at 01.06.26.jpeg>)

**Gambar 4: Bukti Sterilitas Layer Domain (Grep)**
*(Terminal menunjukkan hasil perintah grep pada layer domain)*
![Grep Steril](<screenshots/Screenshot 2026-12-04 005226.png>)



