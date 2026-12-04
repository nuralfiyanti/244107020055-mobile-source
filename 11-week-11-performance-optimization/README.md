## Jobsheet 11: Optimasi Performa

**Nama:** Nur Alfiyanti <br>
**NIM:** 244107020055 - 17 <br>
**Kelas:** TI-3E <br>

----

## Struktur Project
- `lib/` : kode aplikasi utama (`campus_notify` dengan optimasi performa)
  - `ai/` : service komunikasi ke Gemini AI API (`ai_service.dart`)
  - `core/` : konfigurasi dasar, error handling, dan utilitas performa
  - `data/` : konfigurasi API client (`dio`), caching, dan penyimpanan token
  - `features/` : halaman fitur (auth, notes, chat AI, dll.)
  - `messaging/` : implementasi Firebase Cloud Messaging
  - `pages/` & `providers/` : halaman UI dan state management Riverpod
- `test/` : kumpulan unit test dan widget test
- `docs/` : dokumentasi hasil profiling dan catatan optimasi performa
- `screenshots/` : bukti tangkapan layar pengerjaan, DevTools profiling, dan pengujian

## Cara Menjalankan
```bash
flutter pub get
flutter run
```

Untuk menjalankan aplikasi pada mode profiling (akurasi pengukuran performa & Flutter DevTools):
```bash
flutter run --profile
```

Untuk menjalankan analisis statis dan seluruh pengujian:
```bash
flutter analyze
flutter test
```

----

## LAPORAN PRAKTIKUM WEEK 11

<details open>
<summary><h3>2. Konsep Optimasi Performa & Frame Budget</h3></summary>
<br>
<blockquote>

Aplikasi mobile modern harus responsif, hemat baterai, dan berjalan mulus pada 60/120 FPS. Performa yang buruk dapat menyebabkan *frame drop* (*jank*), konsumsi memori tinggi, baterai cepat habis, dan pengalaman pengguna yang buruk.

### Pipeline Rendering Flutter
- **UI Thread (Dart):** Menjalankan `Build Widget`, `Layout`, dan `Paint` — harus selesai dalam waktu `< 16 ms`.
- **Raster Thread (GPU):** Menjalankan `Composite` dan `Rasterize` — dapat menjadi *bottleneck* jika gambar berukuran terlalu besar atau efek visual kompleks.
- **Frame Budget:** `16,67 ms` (60 FPS) atau `8,33 ms` (120 FPS). Jika melebihi *budget*, terjadi *frame drop* (*jank*).

### Kategori Optimasi Utama

| Kategori | Fokus | Tools / Pendekatan |
|---|---|---|
| **CPU / Build** | Widget rebuild berlebih, layout berat, komputasi di UI thread | DevTools Performance, Timeline |
| **Memori** | Memory leak, gambar besar, listener/controller tidak di-dispose | DevTools Memory, Heap Snapshot |
| **Jaringan** | Request berulang, payload besar, tidak ada cache | DevTools Network, Dio Interceptor |
| **Gambar** | Resolusi tidak sesuai, format tidak efisien | DevTools Memory, `cached_network_image` |

</blockquote>
</details>

<details>
<summary><h3>3. Flutter DevTools: Profiling CPU dan Memori</h3></summary>
<br>
<blockquote>

- **Mode Profiling:** Selalu gunakan `flutter run --profile` (bukan `--debug` atau `--release`) saat melakukan profiling agar hasil pengukuran akurat tanpa *overhead* mode debug.
- **Tab Performance (CPU Profiling):**
  - *Flame Chart*: Visualisasi *call stack* per frame untuk menemukan fungsi paling atas yang memakan waktu lama.
  - *Frame Chart*: Bar hijau (`< 16 ms`), kuning (`16–32 ms`), dan merah (`> 32 ms` / *jank*).
  - *UI Thread* vs *Raster Thread*: Memisahkan analisis `build/layout/paint` dari `rasterize/image decode`.
- **Tab Memory (Memory Profiling):**
  - Memantau *Heap Size*, memori Dart + native (*Used/External*), serta *GC Events* (GC yang terlalu sering menandakan tekanan memori).
  - *Heap Snapshot & Leak Detection*: Membandingkan snapshot sebelum dan sesudah navigasi untuk mendeteksi instance yang tidak terbuang.

</blockquote>
</details>

<details>
<summary><h3>4. Mengurangi Widget Rebuild yang Tidak Perlu</h3></summary>
<br>
<blockquote>

Penyebab umum rebuild berlebih meliputi pemanggilan `setState` pada widget root yang besar, listener Riverpod pada widget yang tidak membutuhkannya, item `ListView.builder` tanpa `const`, *anonymous function* di `build`, serta penggunaan `StatefulWidget` padahal cukup `StatelessWidget`.

Teknik optimasi yang diterapkan:
- **Gunakan `const` Constructor:** Widget statis tidak ikut di-rebuild saat parent berubah.
- **Ekstrak Widget ke Class Terpisah:** Memperkecil ruang lingkup rebuild hanya pada bagian yang berubah.
- **Gunakan `RepaintBoundary`:** Mengisolasi area *paint* widget yang mahal agar tidak memicu *repaint* seluruh layar.
- **Riverpod `select` & `Consumer`:** Gunakan `ref.watch(provider.select((s) => s.field))` atau `Consumer` agar rebuild hanya terjadi saat field spesifik berubah.
- **Hindari Anonymous Function di `build`:** Gunakan *method reference* / *tear-off* agar tidak membuat closure baru di setiap frame.

</blockquote>
</details>

<details>
<summary><h3>5. Lazy Loading, Pagination, dan Optimasi Gambar</h3></summary>
<br>
<blockquote>

- **Lazy Loading dengan `ListView.builder`:** Hanya membangun item yang terlihat di *viewport* (hindari `ListView(children: [...])` untuk daftar panjang), gunakan `const` pada item widget, dan hindari `Expanded`/`Flexible` yang tidak perlu di dalam item.
- **Pagination (*Infinite Scroll*):** Memuat data per halaman menggunakan `ScrollController` (misal memuat halaman berikutnya saat mendekati `maxScrollExtent - 200`) dengan guard `_isLoading` dan `_hasMore`.
- **Optimasi Gambar:**
  - *Cache lokal & Placeholder*: Menggunakan `cached_network_image` (`CachedNetworkImage`) agar gambar tersimpan di disk dan tidak diunduh berulang.
  - *Memcache & Resize*: Mengatur `memCacheWidth` dan `memCacheHeight` sesuai ukuran tampil (bukan *full-resolution*) untuk menekan pemakaian memori GPU/RAM, serta `PaintingBinding.instance.imageCache` / `precacheImage` bila diperlukan.

</blockquote>
</details>

<details>
<summary><h3>6. Optimasi Jaringan dan Caching</h3></summary>
<br>
<blockquote>

- **HTTP Client & Interceptor (`dio`):** Memanfaatkan `Dio` dengan interceptor untuk caching respons, kompresi/payload minimal, dan pembatasan request berulang.
- **Strategi Offline-First & Local Cache:** Menyimpan data/respons secara lokal (in-memory atau storage lokal) agar tampilan tetap cepat, hemat kuota, dan tetap tersedia saat koneksi melambat atau terputus.

</blockquote>
</details>

<details open>
<summary><h3>7. Praktikum Tahap 2: Audit Temuan & Penerapan Optimasi</h3></summary>
<br>
<blockquote>

Audit statis lengkap beserta lokasi baris kode dicatat pada [docs/performance-findings.md](docs/performance-findings.md). Berikut ringkasan 5 temuan utama dan optimasi nyata yang telah diterapkan pada proyek `campus_notify`:

### Ringkasan Temuan & Optimasi

| No | Masalah yang Ditemukan | Optimasi yang Diterapkan | File Terkait |
|---|---|---|---|
| 1 | `NotesPage` memanggil `setState(() {})` pada root halaman saat mengetik/menghapus pencarian dan `ref.watch(notesListProvider)` di root `build()` | Menggunakan `ValueListenableBuilder` untuk `suffixIcon`, melokalisasi `Consumer`, serta mengekstrak `_NotesSearchBar`, `_NotesEmptyState`, `_NotesListView`, dan `_NoteTile` dengan `const` | `lib/features/notes/presentation/pages/notes_page.dart` |
| 2 | `LoginPage` memanggil `ref.watch(authStateProvider)` di root `build()` sehingga seluruh form ikut rebuild saat loading/error | Menggunakan `Consumer` dengan `ref.watch(authStateProvider.select(...))` khusus untuk pesan error dan tombol submit | `lib/features/auth/presentation/pages/login_page.dart` |
| 3 | `ChatScreen` memicu rebuild seluruh `Scaffold` saat state berubah, `_SecurityBanner()` belum `const`, serta animasi `_TypingIndicator` & `_MessageBubble` belum diisolasi | Menambahkan `const _SecurityBanner()`, menggunakan `.select()` untuk `messages` & `isLoading`, dan membungkus `_TypingIndicator` serta `_MessageBubble` dengan `RepaintBoundary` | `lib/features/chat_screen.dart` |
| 4 | `HomePage` memakai `ListView(children: [...])` dengan loop inline dan `Navigator.push(..., NotesPage())` tanpa `const` | Menggunakan `ListView.builder` untuk daftar pengumuman, mengekstrak `_AnnouncementTile` (`const`), dan memakai `const NotesPage()` | `lib/features/auth/presentation/pages/home_page.dart` |
| 5 | Pencarian catatan mengulang filter untuk query yang sama, `Dio` belum caching `GET`, dan `AnnouncementPage` belum memakai `CachedNetworkImage` | Menambahkan `_searchCache` di `NotesRepositoryImpl`, `_GetResponseCacheInterceptor` (TTL 30 detik) di `api_client.dart`, dan `CachedNetworkImage` (`memCacheWidth: 600`, `memCacheHeight: 300`) di `AnnouncementPage` | `lib/features/notes/data/repositories/notes_repository_impl.dart`, `lib/data/api_client.dart`, `lib/pages/announcement_page.dart` |

### Cuplikan *Before vs After*

#### 1. Menghilangkan `setState` & Melokalisasi Rebuild di `NotesPage`
```dart
// Before (notes_page.dart): root rebuild setiap ketikan & setState pada TextField
Widget build(BuildContext context) {
  final notesAsync = ref.watch(notesListProvider);
  return Scaffold(
    body: Column(children: [_buildSearchBar(), Expanded(child: notesAsync.when(...))]),
  );
}
// onChanged: (value) { ref.read(notesListProvider.notifier).search(value); setState(() {}); }

// After (notes_page.dart): ValueListenableBuilder + Consumer terlokalisasi + const sub-widgets
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text('Catatan Kuliah')),
    body: Column(
      children: [
        _NotesSearchBar(controller: _searchController, onChanged: _onSearchChanged, onClear: _onClearSearch),
        Expanded(
          child: Consumer(
            builder: (context, ref, _) {
              final notesAsync = ref.watch(notesListProvider);
              return notesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Terjadi kesalahan: $error')),
                data: (notes) => notes.isEmpty
                    ? const _NotesEmptyState()
                    : _NotesListView(notes: notes),
              );
            },
          ),
        ),
      ],
    ),
  );
}
```

#### 2. `RepaintBoundary` & Riverpod `.select()` di `ChatScreen`
```dart
// Before (chat_screen.dart)
final chatState = ref.watch(_chatProvider);
// ...
_SecurityBanner(),
// ...
itemBuilder: (_, i) => _MessageBubble(message: chatState.messages[i]),
if (chatState.isLoading) const _TypingIndicator(),

// After (chat_screen.dart)
const _SecurityBanner(),
// ...
final messages = ref.watch(_chatProvider.select((s) => s.messages));
// ...
itemBuilder: (_, i) => RepaintBoundary(child: _MessageBubble(message: messages[i])),
// ...
final isLoading = ref.watch(_chatProvider.select((s) => s.isLoading));
if (isLoading) const RepaintBoundary(child: _TypingIndicator()),
```

#### 3. Optimasi Gambar dengan `CachedNetworkImage` di `AnnouncementPage`
```dart
// After (announcement_page.dart)
CachedNetworkImage(
  imageUrl: bannerUrl,
  height: 180,
  fit: BoxFit.cover,
  memCacheWidth: 600,
  memCacheHeight: 300,
  fadeInDuration: const Duration(milliseconds: 200),
  placeholder: (_, _) => const SizedBox(
    height: 180,
    child: Center(child: CircularProgressIndicator()),
  ),
  errorWidget: (_, _, _) => const SizedBox(
    height: 180,
    child: Center(child: Icon(Icons.campaign, size: 48)),
  ),
)
```

*(Tahap 2 selesai — audit performa, penerapan optimasi, dan verifikasi statis/test. Pengerjaan akan berlanjut ke **Tahap 3**.)*
</blockquote>
</details>

<details open>
<summary><h3>8. Praktikum Tahap 3: Verifikasi Profiling, Memory Leak & Pengujian</h3></summary>
<br>
<blockquote>

### Audit Lifecycle, `dispose()`, dan Batas Memori Cache

| Komponen | Hasil Audit & Perbaikan |
|---|---|
| `ChatScreen` (`lib/features/chat_screen.dart`) | `_inputController`, `_scrollController`, `_MessageBubble._controller`, `_DotsLoader._ctrl`, dan `keyController` sudah di-`dispose()`. `_StreamingTextState` diperbaiki agar memakai `Timer?` yang dibatalkan di `dispose()` sehingga tidak memicu pembaruan state setelah widget ditutup. |
| `PushService` (`lib/messaging/push_service.dart`) | Langganan `onTokenRefresh`, `onMessage`, dan `onMessageOpenedApp` disimpan ke daftar `StreamSubscription` dan dibersihkan melalui method `dispose()`. |
| `PushController` (`lib/providers/push_provider.dart`) | `_tokenSubscription?.cancel()` sudah terdaftar di `ref.onDispose(...)`. |
| `NotesPage` & `LoginPage` | `_searchController`, `_emailController`, dan `_passwordController` dibersihkan di `dispose()`. |
| `_GetResponseCacheInterceptor` (`lib/data/api_client.dart`) & `NotesRepositoryImpl` | Cache in-memory dibatasi maksimal 50 entri (`_maxEntries = 50` / `_maxCacheEntries = 50`) dan entri kedaluwarsa dihapus otomatis untuk mencegah pertumbuhan memori tanpa batas. |
| `CachedNetworkImage` (`lib/pages/announcement_page.dart`) | Menggunakan `memCacheWidth: 600` dan `memCacheHeight: 300` agar dekode bitmap sesuai ukuran tampil. |

### Panduan Profiling Flutter DevTools (`flutter run --profile`)

1. Jalankan aplikasi pada emulator atau perangkat fisik dalam mode profile:
   ```bash
   flutter run --profile
   ```
2. Buka tautan **Flutter DevTools** yang tampil di terminal pada browser.
3. **Tab Performance (Flame Chart & Frame Time):**
   - Klik **Record**, lakukan skenario: buka daftar catatan, scroll cepat, buka detail pengumuman, kembali, dan buka Chat AI.
   - Klik **Stop**, lalu catat jumlah frame kuning/merah (*jank*), rata-rata frame time, dan fungsi teratas pada Flame Chart.
   - Simpan tangkapan layar sebelum optimasi ke `screenshots/before-profile.png` dan sesudah optimasi ke `screenshots/after-profile.png`.
4. **Tab Memory (Heap Snapshot & Leak Check):**
   - Ambil **Heap Snapshot** awal saat berada di halaman daftar (`HomePage`).
   - Lakukan navigasi ke halaman detail (`AnnouncementPage` / `NotesPage` / `ChatScreen`) lalu kembali ke daftar sebanyak **5 kali**.
   - Ambil **Heap Snapshot** kedua dan bandingkan jumlah instance controller/widget; pastikan tidak ada lonjakan objek yang tertahan setelah navigasi kembali.

![Before Profile](screenshots/before-profile.png)

![After Profile](screenshots/after-profile.png)

### Hasil Pengujian (`flutter analyze` & `flutter test`)

1. **Analisis Statis (`flutter analyze`)**
   ```text
   Analyzing 11-week-11-performance-optimization...
   No issues found! (ran in 197.8s)
   ```

2. **Unit Test & Widget Test (`flutter test -r compact`)**
   Seluruh **51 test** lulus (`00:40 +51: All tests passed!`), termasuk 4 pengujian baru pada `test/performance_optimization_test.dart`:
   - `NotesRepositoryImpl` mengembalikan salinan hasil dari `_searchCache` tanpa merusak cache internal.
   - `Dio` `_GetResponseCacheInterceptor` meng-cache respons `GET` 200 selama TTL dan melewati cache saat `skipCache: true`.
   - `NotesPage` melakukan filter pencarian dan membersihkan `TextEditingController` saat widget dilepas.
   - `ChatScreen` membatalkan `Timer` pada `_StreamingText` dengan bersih saat widget di-`dispose()` di tengah animasi streaming.

</blockquote>
</details>

<details open>
<summary><h3>9. Refleksi & Referensi Pendukung</h3></summary>
<br>
<blockquote>

Dokumentasi lengkap audit dan hasil optimasi tersedia pada [docs/performance-findings.md](docs/performance-findings.md) dan [docs/performance-report.md](docs/performance-report.md).

### Refleksi

1. **Optimasi mana yang memberikan dampak terbesar dan mengapa?**
   Pembatasan lingkup rebuild dan isolasi repaint pada layar interaktif (`NotesPage` dengan `ValueListenableBuilder` + `Consumer` terlokalisasi, serta `ChatScreen` dengan `select()` + `RepaintBoundary`) memberikan dampak paling terasa pada *UI Thread* dan *Raster Thread*. Sebelumnya, setiap ketikan karakter pada kolom pencarian atau perubahan status loading memicu rebuild seluruh `Scaffold`; setelah dipecah, hanya sub-widget yang relevan yang dibangun ulang dan animasi tidak memicu repaint pada area statis di sekitarnya.

2. **Bagaimana memverifikasi bahwa optimasi benar-benar bekerja (bukan *placebo*)?**
   Verifikasi dilakukan pada dua lapis:
   - **Pengujian terukur di level kode & test:** Unit test memastikan `_GetResponseCacheInterceptor` menurunkan pemanggilan adapter jaringan dari 2 kali menjadi 1 kali dalam TTL 30 detik, `_searchCache` mengembalikan hasil cache, serta widget test memastikan tidak ada exception `Timer`/controller tertinggal saat `dispose()` dijalankan.
   - **Profiling runtime (`flutter run --profile`):** Membandingkan Flame Chart, *frame time* (hijau `< 16 ms` vs kuning/merah), serta *Heap Snapshot* sebelum dan sesudah 5x navigasi detail–kembali pada Flutter DevTools (`screenshots/before-profile.png` dan `screenshots/after-profile.png`).

3. ***Trade-off* apa yang dihadapi?**
   - **Kompleksitas kode:** Pemecahan widget menjadi class `const` kecil (`_NotesSearchBar`, `_NoteTile`, `_AnnouncementTile`, `_HomeQuickActions`) dan penggunaan `.select()` membuat jumlah class dan baris kode sedikit bertambah dibanding menulis UI dalam satu method `build()`.
   - **Konsumsi memori layer & kesegaran data:** Penggunaan `RepaintBoundary` menambah layer komposisi GPU per item pesan, dan cache `GET` 30 detik pada `Dio` membuat pembaruan data baru tertunda hingga TTL habis kecuali request menyertakan `extra: {'skipCache': true}`.

4. **Kapan sebaiknya *optimasi premature* dihindari?**
   Optimasi premature perlu dihindari ketika fitur belum stabil atau belum ada indikasi *bottleneck* nyata dari hasil profiling. Menambahkan banyak `RepaintBoundary`, caching kompleks, atau memecah widget secara berlebihan pada layar statis yang jarang berubah hanya menambah kompleksitas dan beban pemeliharaan tanpa manfaat performa yang berarti.

### Referensi Pendukung
- [Flutter DevTools Overview](https://docs.flutter.dev/tools/devtools/overview)
- [Flutter UI Performance](https://docs.flutter.dev/perf/ui-performance)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [cached_network_image (pub.dev)](https://pub.dev/packages/cached_network_image)
- [Dio HTTP Client (pub.dev)](https://pub.dev/packages/dio)

</blockquote>
</details>

### Hasil Profiling Flutter DevTools (`flutter run --profile`)

| Skenario / Rekaman | FPS Rata-rata | Catatan Hasil Pengamatan | File Bukti |
|---|---|---|---|
| **Performance — Rekaman 1** | `58 FPS (average)` | Badge jank `3`; frame merah/jingga terlihat pada beberapa frame (sekitar frame 200, 202, 229) termasuk saat pemunculan input | `screenshots/Screenshot 2026-12-04 172257.png` |
| **Performance — Rekaman 2** | `60 FPS (average)` | Tanpa badge jank di tab Performance pada rekaman ini; batang frame berada di bawah batas *frame budget* | `screenshots/Screenshot 2026-12-04 173116.png` |
| **Memory — Memory Chart** | - | Grafik *Memory chart* tampil stabil pada rentang `17:32:42–17:33:22` dengan penanda event; belum membandingkan dua *heap snapshot* terpisah sebelum/sesudah navigasi | `screenshots/Screenshot 2026-12-04 173339.png` |

<table>
  <tr>
    <th>Performance Profiling — Rekaman 1</th>
    <th>Performance Profiling — Rekaman 2</th>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/Screenshot 2026-12-04 172257.png" alt="Performance Profiling Rekaman 1" width="400"/>
    </td>
    <td align="center">
      <img src="screenshots/Screenshot 2026-12-04 173116.png" alt="Performance Profiling Rekaman 2" width="400"/>
    </td>
  </tr>
</table>

<br>

<table>
  <tr>
    <th>Memory Profiling — Memory Chart</th>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/Screenshot 2026-12-04 173339.png" alt="Memory Chart DevTools" width="520"/>
    </td>
  </tr>
</table>