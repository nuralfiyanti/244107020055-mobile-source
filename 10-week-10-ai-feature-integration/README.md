## Jobsheet 10: Integrasi Fitur AI

**Nama:** Nur Alfiyanti <br>
**NIM:** 244107020055 - 17 <br>
**Kelas:** TI-3E <br>

----

## Struktur Project
- `lib/` : kode aplikasi utama (`campus_notify` dengan integrasi fitur AI)
  - `ai/` : service komunikasi ke Gemini AI API (`ai_service.dart`)
  - `core/` : konfigurasi dasar & error handling
  - `data/` : konfigurasi API client & penyimpanan token
  - `features/` : halaman fitur (termasuk `chat_screen.dart`)
  - `messaging/` : implementasi Firebase Cloud Messaging
  - `pages/` & `providers/` : halaman UI dan state management Riverpod
- `test/` : kumpulan unit test dan widget test
- `docs/` : dokumentasi log prompt & output AI (`ai-log.md`)
- `screenshots/` : bukti tangkapan layar pengerjaan & pengujian

## Cara Menjalankan
```bash
flutter pub get
flutter run
```

Untuk menjalankan analisis statis dan seluruh pengujian:
```bash
flutter analyze
flutter test
```

----

## LAPORAN PRAKTIKUM WEEK 10

<details>
<summary><h3>2. Konsep Integrasi Fitur AI</h3></summary>
<br>
<blockquote>

## 1. Apa itu Integrasi Fitur AI?

Integrasi fitur AI memungkinkan aplikasi mobile berkomunikasi dengan model AI di cloud untuk menyediakan layanan cerdas kepada pengguna:

- **Chat asisten** — tanya jawab interaktif dengan LLM API
- **OCR** — ekstraksi teks dari gambar atau dokumen
- **Speech-to-Text** — mengonversi input suara menjadi teks
- **Image Understanding** — analisis dan deskripsi isi gambar melalui AI
- **Recommendation** — saran atau ringkasan berbasis konteks pengguna

## 2. Arsitektur Integrasi AI

```text
+----------------+   HTTPS/wss   +----------------+
|  Flutter UI    | <-----------> |  AI API Layer  |
| (Chat, OCR,    |  (Dio/http)   | (LLM, OCR,     |
|  STT, Image)   |               |  STT, Vision)  |
+----------------+               +----------------+
        |   API Key (secure storage)       |
        v                                  v Response
+----------------+   Optional    +----------------+
|  Local Cache   | <-----------> |    Backend     |
| (Hive/SQLite)  |  (batching)   | (auth, log)    |
+----------------+               +----------------+
```

- API key tidak disimpan langsung di kode sumber
- Penyimpanan token/kunci menggunakan `flutter_secure_storage`
- Biaya per request serta rate limit dipertimbangkan sejak awal
- Cache lokal dimanfaatkan untuk mengurangi pemanggilan API berulang

## 3. Prompt Design untuk Mobile

| Komponen | Contoh | Tujuan |
|---|---|---|
| System prompt | "Kamu asisten kampus ramah, jawab dalam Bahasa Indonesia, maksimal 2 kalimat" | Menetapkan peran dan batas keluaran |
| User prompt | "Jadwal kampus hari Senin?" | Pertanyaan atau instruksi pengguna |
| Konteks | Data jadwal, profil user, atau informasi akademik | Menjaga relevansi jawaban |
| Batas | Jangan mengirimkan atau menampilkan data pribadi sensitif | Menjaga privasi dan keamanan |

> Prompt dijaga agar ringkas dan spesifik, serta respons divalidasi sebelum ditampilkan ke layar.

</blockquote>
</details>

<details open>
<summary><h3>3. Praktikum: Chat Interface dengan AI</h3></summary>
<br>
<blockquote>

## Langkah 1: Tambahkan Dependensi & Setup Base Project

Proyek `campus_notify` disalin ke direktori `10-week-10-ai-feature-integration/`, lalu ditambahkan dependensi `http` pada `pubspec.yaml` untuk komunikasi REST API bersama `flutter_riverpod` dan `flutter_secure_storage`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^3.4.3
  flutter_secure_storage: ^11.2.0
  http: ^1.2.0
```

Hasil verifikasi instalasi dependensi (`flutter pub get`), analisis statis (`flutter analyze`), dan struktur folder awal:

![Setup Dependencies Week 10](screenshots/01-setup-dependencies.png)

## Langkah 2: Buat AI Service

Dibuat `lib/ai/ai_service.dart` untuk komunikasi ke Gemini API serta `lib/providers/ai_provider.dart` sebagai provider Riverpod.

### Spesifikasi `AiService`

| Fitur | Implementasi |
|---|---|
| **Secure Storage** | API key disimpan dan dibaca melalui `FlutterSecureStorage` (key: `ai_api_key`), tanpa hardcode |
| **System Prompt** | `"Kamu asisten kampus ramah, jawab dalam Bahasa Indonesia, maksimal 2 kalimat."` |
| **Validasi Privasi** | Menolak input yang mengandung NIK 16 digit, nomor telepon `08.../+62...`, email, atau kata kunci `password`/`alamat` |
| **Local Cache** | `Map<String, String>` — pertanyaan yang sama mengambil jawaban dari cache |
| **Rate Limiter** | Dibatasi maksimal 20 request per sesi dengan pesan informatif saat tercapai |
| **Fallback Lokal** | Mengembalikan respons lokal informatif jika API key belum diatur atau request gagal |

### Alur `ask()`

```text
ask(question)
  ├─ _validatePrivacy()     → Exception jika mengandung data sensitif
  ├─ _cache lookup          → kembalikan cache jika tersedia
  ├─ rate limit check       → kembalikan pesan batas jika >= 20
  ├─ getApiKey()            → kembalikan pesan setup jika kosong
  └─ _callGeminiApi()
       ├─ _buildRequestBody()   → system_instruction + contents
       ├─ http.post(Gemini)
       └─ _parseResponse()      → simpan ke cache & kembalikan jawaban
```

```dart
final service = AiService();
await service.saveApiKey('YOUR_GEMINI_API_KEY');
final answer = await service.ask('Jadwal kuliah hari ini?');
```

### Riverpod Provider (`lib/providers/ai_provider.dart`)

```dart
final aiServiceProvider = Provider<AiService>((ref) => AiService());

final aiResponseProvider =
    FutureProvider.family<String, String>((ref, question) async {
  final service = ref.read(aiServiceProvider);
  return service.ask(question);
});
```

Hasil `flutter analyze` setelah implementasi `AiService` dan provider:

```text
Analyzing 10-week-10-ai-feature-integration...
No issues found! (ran in 12.0s)
```

![AI Service Code](screenshots/02-ai-service-code.png)

## Langkah 3: Buat Chat Screen (`lib/features/chat_screen.dart`)

Halaman chat diimplementasikan pada `lib/features/chat_screen.dart` dengan tampilan respons bertahap, indikator loading, serta integrasi rute (`routes.dart`, `main.dart`, dan `home_page.dart`).

### Fitur yang Diimplementasikan
- **State Management:** Menggunakan `Notifier<_ChatState>` dan `NotifierProvider.autoDispose` untuk mengelola riwayat pesan, status loading, dan pesan error.
- **Tampilan Respons & Loading:** `_StreamingText` menampilkan teks jawaban secara bertahap disertai `_TypingIndicator` (`_DotsLoader`) saat menunggu respons.
- **Banner Privasi (`_SecurityBanner`):** Menampilkan pengingat di bagian atas layar agar pengguna tidak memasukkan data pribadi.
- **Pengaturan API Key (`_showApiKeyDialog`):** Dialog input API key yang disimpan melalui `FlutterSecureStorage`.
- **Penanganan Error & Fallback (`_showErrorDialog`):** Menangani kegagalan request dan menyediakan tombol **Gunakan Jawaban Offline** (`addFallback()`).

Hasil `flutter analyze` setelah implementasi `chat_screen.dart`:

```text
Analyzing 10-week-10-ai-feature-integration...
No issues found! (ran in 7.6s)
```

![Chat Screen Code](screenshots/03-chat-screen-code.png)

</blockquote>
</details>

<details open>
<summary><h3>4. OCR, Speech-to-Text, dan Image Understanding</h3></summary>
<br>
<blockquote>

Selain chat berbasis teks, integrasi AI pada aplikasi mobile juga mencakup pemrosesan input multimodal:

### 1. OCR (*Optical Character Recognition*)
- Pengambilan gambar dari kamera atau galeri menggunakan `image_picker`.
- Ekstraksi teks dari gambar seperti dokumen akademik, papan pengumuman, atau kartu identitas kampus.

### 2. *Speech-to-Text*
- Perekaman audio menggunakan paket audio seperti `record` atau `just_audio`.
- Konversi suara menjadi teks untuk input pertanyaan cepat.

### 3. *Image Understanding*
- Analisis atau deskripsi isi gambar untuk membantu pemahaman visual maupun aksesibilitas.

### Contoh Pemanggilan API pada Flutter

```dart
final result = await aiService.recognizeText(imageFile);
final text = await aiService.speechToText(audioFile);
```

</blockquote>
</details>

<details open>
<summary><h3>5. Privasi, Biaya, Error Handling, dan Fallback</h3></summary>
<br>
<blockquote>

### Tabel Risiko dan Mitigasi

| Aspek | Risiko | Mitigasi yang Diterapkan |
|---|---|---|
| **Privasi Data** | Pengguna mengirim NIK, nomor telepon, email, atau kata kunci sensitif ke layanan eksternal | Validasi `_validatePrivacy()` di `AiService` sebelum request dikirim serta `_SecurityBanner` pada `ChatScreen` |
| **Keamanan API Key** | API key terekspos di source code atau riwayat Git | API key tidak di-hardcode dan disimpan terenkripsi via `FlutterSecureStorage` (`ai_api_key`) |
| **Biaya & Kuota Token** | Request berulang untuk pertanyaan yang sama atau frekuensi request berlebihan | Local cache (`Map<String, String>`) dan pembatasan maksimal 20 request per sesi |
| **Kegagalan Jaringan / API** | Koneksi terputus, timeout, atau respons error dari server | Blok `try/catch` pada `_ChatNotifier.sendMessage()` dengan `AlertDialog` dan opsi fallback offline |
| **Ketersediaan Layanan** | API key belum diisi atau layanan tidak merespons | Fallback lokal (`addFallback()`) yang memberikan jawaban panduan standar |

### Implementasi `try/catch` dan `AlertDialog` Fallback

```dart
Future<void> sendMessage(String question) async {
  if (question.trim().isEmpty) return;

  state = state.copyWith(
    messages: [
      ...state.messages,
      _ChatMessage(sender: _Sender.user, text: question.trim()),
    ],
    isLoading: true,
    clearError: true,
  );

  try {
    final answer = await _service.ask(question.trim());
    state = state.copyWith(
      messages: [
        ...state.messages,
        _ChatMessage(sender: _Sender.assistant, text: answer),
      ],
      isLoading: false,
    );
  } on Exception catch (e) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: e.toString().replaceFirst('Exception: ', ''),
    );
  } catch (_) {
    state = state.copyWith(
      isLoading: false,
      errorMessage:
          'Layanan AI sedang sibuk. Coba lagi nanti atau gunakan mode offline.',
    );
  }
}
```

```dart
void _showErrorDialog(String message) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      title: const Text('Layanan AI Sibuk'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
            ref.read(_chatProvider.notifier).clearError();
          },
          child: const Text('Tutup'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(ctx);
            ref.read(_chatProvider.notifier).addFallback();
          },
          child: const Text('Gunakan Jawaban Offline'),
        ),
      ],
    ),
  );
}
```

### Bukti Tampilan Aplikasi (Mobile)

Akses fitur chat tersedia dari halaman utama aplikasi dan mengarah ke layar percakapan dengan banner privasi, pengaturan API key, serta kolom input pesan:

![Akses Asisten Kampus AI di Halaman Utama](screenshots/03-home-ai-button.jpeg)

![Tampilan Halaman Asisten Kampus AI](screenshots/03-chat-screen-ui.jpeg)

</blockquote>
</details>

<details open>
<summary><h3>6. Hasil Pengujian (`flutter analyze` & `flutter test`)</h3></summary>
<br>
<blockquote>

Pengujian dijalankan pada direktori `10-week-10-ai-feature-integration/` setelah seluruh fitur dan pengujian disusun:

1. **Analisis Statis (`flutter analyze`)**
   ```text
   Analyzing 10-week-10-ai-feature-integration...
   No issues found! (ran in 13.1s)
   ```

2. **Unit Test & Widget Test (`flutter test`)**
   Seluruh **47 test** lulus (`00:22 +47: All tests passed!`), meliputi:
   - `test/ai_service_test.dart` (10 test): validasi input sensitif (NIK 16 digit, nomor telepon `08...`/`+62...`, email, kata kunci `password`/`alamat`), penyimpanan/pembacaan API key via `FlutterSecureStorage`, pesan saat API key kosong, pemanfaatan cache lokal, batas 20 request per sesi, serta penanganan error HTTP 500 dan exception jaringan.
   - `test/chat_screen_test.dart` (3 test): render `ChatScreen` & `_SecurityBanner`, pengiriman pesan beserta indikator loading dan animasi teks, serta `AlertDialog` error dengan tombol fallback offline.
   - Pengujian fitur sebelumnya (`auth_test.dart`, `auth_push_test.dart`, `push_service_test.dart`, serta `test/features/auth/...` dan `test/features/notes/...`).

3. **Log Prompt & Evaluasi**
   Catatan prompt dan hasil verifikasi tersimpan pada [docs/ai-log.md](docs/ai-log.md).

![Flutter Analyze](<screenshots/Screenshot 2026-11-27 154833.png>) <br>
![Flutter Test](<screenshots/Screenshot 2026-11-27 154912.png>) <br>

</blockquote>
</details>

<details open>
<summary><h3>7. Refleksi</h3></summary>
<br>
<blockquote>

1. **Fitur AI mana yang diintegrasikan dan mengapa?**
   Fitur yang diintegrasikan adalah antarmuka chat asisten kampus (`AiService` + `ChatScreen`) menggunakan Riverpod. Fitur ini dipilih karena membantu mahasiswa mencari informasi akademik, jadwal kuliah, atau pengumuman kampus dalam satu tampilan percakapan.

2. **Bagaimana melindungi privasi pengguna saat menggunakan AI API?**
   - **Validasi input lokal (`_validatePrivacy()`):** Memblokir input yang memuat pola NIK 16 digit, nomor telepon (`08...` / `+62...`), email, atau kata kunci sensitif (`password`, `alamat`) sebelum dikirim.
   - **Penyimpanan API key terenkripsi:** API key tidak di-hardcode di kode maupun dokumentasi log, melainkan disimpan menggunakan `FlutterSecureStorage`.
   - **Pengingat di antarmuka:** `_SecurityBanner` ditampilkan pada bagian atas `ChatScreen` sebagai pengingat agar pengguna tidak memasukkan data sensitif.

3. **Fallback apa yang disediakan jika layanan AI error?**
   - Pada `AiService.ask()`, jika API key belum tersedia, terjadi error HTTP, atau kegagalan koneksi, dikembalikan pesan fallback lokal yang informatif.
   - Pada `ChatScreen`, exception yang tertangkap di `try/catch` memunculkan `AlertDialog` dengan tombol **Gunakan Jawaban Offline** (`addFallback()`) agar alur penggunaan tetap berjalan tanpa crash.

4. **Satu hal yang dipelajari tentang UX fitur AI di mobile?**
   Status proses perlu terlihat jelas karena waktu tunggu respons jaringan bervariasi. Indikator loading (`_TypingIndicator`), tampilan teks bertahap (`_StreamingText`), serta opsi fallback offline membantu menjaga pengalaman pengguna tetap lancar saat terjadi kendala jaringan.

</blockquote>
</details>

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

### Bukti Tampilan Aplikasi (Mobile)

Akses fitur **Asisten Kampus AI** tersedia dari halaman utama aplikasi dan mengarah ke layar percakapan dengan banner privasi, pengaturan API key, serta kolom input pesan:

<table>
  <tr>
    <th>Kondisi Tanpa API Key / Guard</th>
    <th>Dialog Pengaturan API Key</th>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/WhatsApp Image 2026-12-04 at 13.12.20 (1).jpeg" alt="Kondisi Tanpa API Key" width="260"/>
    </td>
    <td align="center">
      <img src="screenshots/WhatsApp Image 2026-12-04 at 13.12.20.jpeg" alt="Dialog Atur API Key Gemini" width="260"/>
    </td>
  </tr>
</table>

<br>

<table>
  <tr>
    <th>Tampilan Awal Asisten Kampus AI</th>
    <th>Respons / Fallback di Room Chat</th>
  </tr>
  <tr>
    <td align="center">
      <img src="10-week-10-ai-feature-integration/screenshots/WhatsApp Image 2026-12-04 at 15.57.57.jpeg" alt="Tampilan Awal Asisten Kampus AI" width="260"/>
    </td>
    <td align="center">
      <img src="10-week-10-ai-feature-integration/screenshots/WhatsApp Image 2026-12-04 at 15.51.13.jpeg alt="Respons atau Fallback Asisten Kampus AI" width="260"/>
    </td>
  </tr>
</table>
