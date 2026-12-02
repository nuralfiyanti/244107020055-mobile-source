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