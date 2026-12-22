# Dokumentasi Praktikum Pemrograman Mobile (Flutter)

Repositori ini menghimpun arsip praktikum, automasi CI/CD, audit keamanan, dan indeks evaluasi akhir mata kuliah Pemrograman Mobile selama satu semester (16 minggu)[cite: 16, 17, 26, 27]. Praktikum mandiri berfokus hingga **Minggu 15** (`campus_notify` & CI/CD), sedangkan **Minggu 16** mengarah ke *Final Project Expo* berbasis tim (PBL **GAYAKU**)[cite: 16, 17, 26, 27].

## Profil Mahasiswa & Repositori
- **Mahasiswa:** Nur Alfiyanti (`244107020055` — Kelas TI-3E, D-4 Teknik Informatika, Politeknik Negeri Malang)[cite: 17]
- **Repositori:** [nuralfiyanti/244107020055-mobile-source](https://github.com/nuralfiyanti/244107020055-mobile-source)[cite: 19]
- **Branch Rujukan:** `develop` (terintegrasi ke `main` melalui PR #40, commit W15 `5cc96bf` & CI W13 `5fc59a1`)[cite: 16, 19]

## Lingkungan & Stack Utama
- **Framework & Bahasa:** Flutter & Dart SDK
- **Target & Perangkat Uji:** Android SDK (`apksigner`, *split debug symbols*, obfuscation)[cite: 12, 13, 16]
- **Kontrol Versi & CI/CD:** Git, GitHub, dan GitHub Actions (`.github/workflows/flutter-ci.yml` dengan *cache* Gradle & Pub)[cite: 19]
- **Editor & Alat Bantu:** Visual Studio Code, Antigravity IDE, Android Studio

## Rekap 16 Minggu Perkuliahan

| Pekan | Fokus Materi | Direktori / Rujukan | Status |
| :---: | :--- | :--- | :---: |
| 01 | Mobile Development Ecosystem & Flutter Refresh | Sesuaikan dengan folder asli di repo | ✅ |
| 02 | Declarative UI & Responsive Design | Sesuaikan dengan folder asli di repo | ✅ |
| 03 | Navigation & State Management | Sesuaikan dengan folder asli di repo | ✅ |
| 04 | Networking & REST API Integration | Sesuaikan dengan folder asli di repo | ✅ |
| 05 | Local Storage & Offline-First Architecture | Sesuaikan dengan folder asli di repo | ✅ |
| 06 | Authentication, Security & Push Notifications | [06-week-6-authentication-security-fcm](06-week-6-authentication-security-fcm/) | ✅ |
| 07 | Clean Architecture in Flutter | Sesuaikan dengan folder asli di repo | ✅ |
| 08 | Mid-Project Review & Architecture Assessment | Sesuaikan dengan folder asli di repo | ✅ |
| 09 | AI-Assisted Mobile Development | Sesuaikan dengan folder asli di repo | ✅ |
| 10 | AI Feature Integration | Sesuaikan dengan folder asli di repo | ✅ |
| 11 | Performance Optimization & Profiling | Sesuaikan dengan folder asli di repo | ✅ |
| 12 | Testing & Quality Assurance | Sesuaikan dengan folder asli di repo | ✅ |
| 13 | CI/CD Automation with GitHub Actions | [13-week-13-cicd-automation](13-week-13-cicd-automation/) | ✅ |
| 14 | Deployment & Production Monitoring | [14-week-14-deployment-monitoring](14-week-14-deployment-monitoring/) | ✅ |
| 15 | Secure Mobile Development | [15-week-15-secure-mobile-development](15-week-15-secure-mobile-development/) | ✅ |
| 16 | Final Project Expo & Showcase | PBL | — |

## Batas Cakupan & Kebijakan Repo
- **Jobsheet mandiri:** tuntas sampai **Minggu 15** (bukti tangkapan layar & log tersimpan di `15-week-15-secure-mobile-development/screenshots/`)[cite: 16, 17].
- **Expo akhir:** evaluasi kolektif mengikuti rubrik Pekan #16 dan diarahkan ke proyek PBL **GAYAKU**, bukan disatukan ke folder praktikum mandiri[cite: 16, 17, 26, 27].
- **Kebersihan berkas:** artefak *build*, kredensial lokal, dan *shortcut* di luar cakupan tidak di-commit ke riwayat utama[cite: 12, 16].
