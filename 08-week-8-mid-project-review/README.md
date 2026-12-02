# Jobsheet 8 Mid Project Review & Code Review

**Nama:** Nur Alfiyanti <br>
**NIM:** 244107020055 - 17 <br>
**Kelas:** TI-3E <br>

----

## LAPORAN PRAKTIKUM MINGGU 8

<details open>
<summary><h3>1. Praktikum 1: Hygiene Branch dan Commit</h3></summary>
<br>
<blockquote>

- **Audit & Branching:** Melakukan audit riwayat Git pada proyek `07-week-7-clean-architecture`, lalu membuat branch `feat/notes-validation` dari `develop`.
- **Simulasi Amend:** Membuat file dummy `campus_notify/lib/features/notes/validation_dummy.dart`, melakukan simulasi commit awal (`fix bug`), lalu memperbaikinya dengan `git commit --amend -m "fix(notes): cegah simpan judul kosong + test"`.
- **Dokumentasi:** Menambahkan `docs/review-checklist.md` yang memuat perbandingan commit sebelum dan sesudah perbaikan.

**Bukti (Screenshot):**
![Bukti Praktikum 1 - 1](screenshoot/Screenshot 2026-11-08 033145.png) <br>
![Bukti Praktikum 1 - 2](screenshoot/Screenshot 2026-11-09 125103.png) <br>

</blockquote>
</details>

<details open>
<summary><h3>2. Praktikum 2: PR dan Peer Review</h3></summary>
<br>
<blockquote>

- **Pull Request:** Membuka PR dari `feat/notes-validation` ke `develop` dengan mengisi bagian Masalah, Solusi, Cara Uji, serta referensi issue.
- **Peer Review:** Melakukan review PR menggunakan alur **Observasi → Dampak → Usulan**, memberi catatan *Request changes* untuk perbaikan kecil, lalu melakukan *merge* setelah perubahan sesuai.

**Bukti (Screenshot):**
![Bukti Praktikum 2](screenshoot/Screenshot 2026-11-09 125547.png)

</blockquote>
</details>

<details open>
<summary><h3>3. Praktikum 3: Static Analysis dan Mid Review</h3></summary>
<br>
<blockquote>

- **Pengecekan Lokal:** Menjalankan `flutter analyze`, `dart format . --set-exit-if-changed .`, dan `flutter test` di folder `campus_notify` sampai seluruhnya lolos.
- **CI/CD Pipeline:** Menyusun `.github/workflows/ci.yml` untuk menjalankan pengecekan otomatis di GitHub Actions.
- **Perbaikan Error:** Memindahkan konfigurasi CI ke dalam direktori `07-week-7-clean-architecture` agar *working directory* sesuai dan `pubspec.yaml` terbaca oleh runner.
- **Update Checklist:** Memperbarui `review-checklist.md` dengan catatan hasil Mid Review, struktur *feature-first*, status test, dan hasil CI.

**Bukti (Screenshot):**
![Bukti Praktikum 3 - 1](screenshoot/Screenshot 2026-11-09 170453.png)
![Bukti Praktikum 3 - 2](screenshoot/Screenshot 2026-11-09 131646.png)

</blockquote>
</details>

<details open>
<summary><h3>4. AI Challenge</h3></summary>
<br>
<blockquote>

- **Review Kode:** Melakukan pengecekan pada `login.dart` dan `auth_repository_impl.dart` dengan bantuan tools review untuk mencari 5 poin temuan/saran.
- **Verifikasi & Keputusan:** Mencatat hasil evaluasi pada `docs/ai-review-vs-keputusan.md`. Dari 5 saran yang muncul, 4 saran diterapkan dan 1 saran (mengganti *Record Tuple* menjadi *sealed class*) ditolak karena dinilai menambah kompleksitas tanpa kebutuhan mendesak.
- **Refactoring:** Menerapkan perubahan yang dipilih pada `LoginUseCase` dan `AuthRepositoryImpl`, kemudian memastikan `flutter test` tetap lulus.

**Dokumentasi Lengkap:** [ai-review-vs-keputusan.md](docs/ai-review-vs-keputusan.md)

</blockquote>
</details>

<details open>
<summary><h3>5. Refleksi Individu (Bab 8)</h3></summary>
<br>
<blockquote>

- **LGTM Buta vs Approve Bertanggung Jawab:** *Approve* tanpa membaca detail perubahan berisiko meloloskan bug atau pelanggaran aturan ke `develop`. *Approve* yang bertanggung jawab mencakup pemeriksaan alur kode, *edge case*, dan hasil pengujian sebelum di-*merge*.
- **Kapan Request Changes?** *Request changes* diperlukan saat ada pelanggaran batas layer arsitektur, bug logika, atau kegagalan test. Untuk hal kecil seperti penamaan atau perapihan minor, cukup diberikan sebagai catatan saran.
- **Review yang Ditolak:** Usulan mengganti *Record Tuple* `(User?, Failure?)` menjadi `Result<S, E>` tidak diambil karena tuple bawaan Dart 3 sudah mencukupi kebutuhan saat ini tanpa menambah dependensi atau struktur berlebih.
- **Perbaikan Konkret:** Validasi input *email* dan *password* dipindahkan dari *Data Layer* ke *Domain Use Case* agar aturan bisnis lebih terpisah dan mudah diuji.

</blockquote>
</details>

<details open>
<summary><h3>6. Referensi Pendukung</h3></summary>
<br>
<blockquote>

- [Atlassian: GitFlow Workflow](https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow)
- [GitHub Docs: About Pull Request Reviews](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/reviewing-changes-in-pull-requests/about-pull-request-reviews)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Flutter Static Analysis](https://docs.flutter.dev/testing/static-analysis)
- [Dart Linter Rules](https://dart.dev/tools/linter-rules)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)

</blockquote>
</details>