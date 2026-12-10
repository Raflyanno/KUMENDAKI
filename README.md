# KUMENDAKI — Platform Pendakian Gunung Offline-First

![Flutter](https://img.shields.io/badge/Flutter-3.19%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.2%2B-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/Database-SQLite%20(sqflite)-003B57?logo=sqlite&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-Offline--First-2E7D32)
![Status](https://img.shields.io/badge/Stage-Prototype-orange)

**KUMENDAKI** adalah prototype aplikasi bergerak *offline-first* untuk ekosistem pendakian gunung pada klaster enam gunung di Jawa Tengah dan DIY (**Prau, Sindoro, Sumbing, Merbabu, Slamet**, serta **Merapi** sebagai studi kasus *blacklist* status vulkanik). Proyek ini dikembangkan oleh **Kelompok 12 Kelas A Informatika FT UNSOED** sebagai solusi terpadu untuk keselamatan pendaki, navigasi luring di area tanpa sinyal (*blank spot*), hingga gamifikasi paspor pendakian digital.

---

## Daftar Isi

- [Fitur Utama](#fitur-utama)
- [Kebutuhan Nonfungsional](#kebutuhan-nonfungsional)
- [Teknologi yang Digunakan](#teknologi-yang-digunakan)
- [Struktur Proyek](#struktur-proyek)
- [Cara Menjalankan Proyek](#cara-menjalankan-proyek)
- [Pengujian](#pengujian)
- [Aset Desain & Dokumentasi](#aset-desain--dokumentasi)
- [Batasan Prototype](#batasan-prototype)

---

## Fitur Utama

| ID | Fitur | Deskripsi & Implementasi Prototype |
|---|---|---|
| **F1** | **Volcanic & Weather Safety Gate, Rute Transit, & Smart Checklist** | Verifikasi kelayakan pendakian berdasarkan status aktivitas vulkanik & cuaca sebelum keberangkatan, panduan rute transit multimoda menuju *basecamp*, serta daftar perlengkapan cerdas (`HomeScreen`, `MountainDetailScreen`, `PlannerScreen`, `SafetyGateService`). |
| **F2** | **Pelacakan GPS Offline, Geofence Pos, & Panduan P3K Luring** | Pelacakan jejak pendakian secara *offline* dengan tema gelap hemat daya, *check-in* otomatis/manual di setiap pos (radius *geofence* 50 m), sinkronisasi data luring, serta modul darurat P3K & SAR (`TrackingScreen`, `EmergencyP3kScreen`, `OfflineSyncScreen`, `DatabaseHelper`). |
| **F3** | **Validasi Puncak Antikecurangan & Paspor Stiker Digital** | Deteksi anomali/indikasi *Fake GPS* saat validasi puncak serta kanvas interaktif paspor digital tempat pendaki dapat menata, menggeser (*drag*), dan memutar (*rotate*) stiker pencapaian serta membagikan kartu pencapaian (`SummitVerificationScreen`, `PassportScreen`, `ShareCardScreen`, `AntiCheatValidator`). |
| **F4** | **Manajemen Status Gunung, Checkpoint, & Jejak Audit (Admin)** | Panel admin untuk memperbarui status gunung, mengelola *checkpoint*, serta memantau riwayat perubahan melalui tabel `safety_audit_logs` dengan kontrol akses berbasis peran (`AdminScreen`, `RbacService`). |

---

## Kebutuhan Nonfungsional

- **N1 — RBAC & Keamanan Akses:** `RbacService` membatasi akses perubahan status gunung hanya untuk peran berwenang dan menolak permintaan dari peran `Pendaki` atau `Tamu` (simulasi `HTTP 403 Forbidden`).
- **N2 — Usability & Alur Terstruktur:** Alur pengguna dirancang linier dari eksplorasi & gerbang keselamatan hingga pelacakan dan paspor digital dengan validasi input yang spesifik.
- **N3 — Offline-First & Idempotent Sync:** Penyimpanan titik GPS (`gps_points`) dilakukan secara transaksional menggunakan SQLite lokal dan dilengkapi mekanisme *idempotency key* pada `SyncService` untuk mencegah duplikasi data saat sinkronisasi ulang.

---

## Teknologi yang Digunakan

- **Framework & Bahasa:** Flutter (Dart SDK `>=3.2.0 <4.0.0`)
- **Penyimpanan Lokal:** `sqflite` (`^2.3.3+1`) & `path` (`^1.9.0`)
- **Layanan Lokasi:** `geolocator` (`^12.0.0`)
- **Utilitas:** `intl` (`^0.19.0`), `uuid` (`^4.4.0`)
- **Linting & Testing:** `flutter_lints` (`^4.0.0`), `flutter_test`

---

## Struktur Proyek

```text
kumendaki_project/
├── lib/
│   ├── main.dart                  # Entry point aplikasi & inisialisasi KumendakiState
│   ├── data/                      # Data awal / seed gunung, pos, dan skenario simulasi
│   ├── models/                    # Entitas domain & enum (status vulkanik, peran, dll.)
│   ├── screens/                   # Layar UI (Home, Planner, Tracking, P3K, Passport, Admin, dll.)
│   ├── services/                  # DatabaseHelper, SafetyGate, AntiCheatValidator, RBAC, Sync, GeoUtils
│   ├── state/                     # Manajemen state aplikasi (KumendakiState)
│   ├── theme/                     # Tema gelap & token desain KUMENDAKI
│   └── widgets/                   # Komponen UI reusable
├── test/                          # Pengujian unit & widget (kumendaki_test.dart, widget_test.dart)
├── aset/                          # Referensi visual sistem desain & wireframe layar (00–04)
├── android/ ios/ web/ windows/    # Konfigurasi platform Flutter
├── code.js & manifest.json        # Plugin Figma generator untuk aset UI KUMENDAKI
├── ProposalPlatform_A_K12_KUMENDAKI.pdf  # Dokumen proposal resmi proyek
├── pubspec.yaml                   # Konfigurasi dependensi Flutter
└── README.md
```

---

## Cara Menjalankan Proyek

### Prasyarat
- **Flutter SDK** `>= 3.19` (Dart `>= 3.2`)
- Android Studio / VS Code dengan emulator Android atau perangkat fisik

### Langkah Instalasi & Menjalankan

```bash
# 1. Clone repository ini
git clone https://github.com/Raflyanno/KUMENDAKI.git
cd KUMENDAKI

# 2. Pasang seluruh dependensi
flutter pub get

# 3. Jalankan aplikasi di emulator atau perangkat yang terhubung
flutter run
```

---

## Pengujian

Untuk menjalankan pengujian unit dan widget yang tersedia:

```bash
flutter test
```

---

## Aset Desain & Dokumentasi

- **Proposal Proyek:** [ProposalPlatform_A_K12_KUMENDAKI.pdf](./ProposalPlatform_A_K12_KUMENDAKI.pdf)
- **Pratinjau Sistem Desain & Layar:** Tersedia di folder [`aset/`](./aset/) (`00` hingga `04` dan `design.html`).
- **Figma Plugin Generator:** `code.js` dan `manifest.json` untuk membantu generasi komponen desain di Figma.

---

## Batasan Prototype

- Data status vulkanik (rujukan MAGMA Indonesia), prakiraan cuaca (rujukan BMKG), rute transit multimoda, serta lintasan GPS (GPX normal & simulasi *Fake GPS*) pada tahap prototype ini menggunakan **data simulasi lokal**.
- Layanan backend (PostgreSQL + PostGIS) dan autentikasi JWT disimulasikan pada *service layer* lokal agar seluruh alur pengujian (U1–U6) dapat dijalankan secara mandiri tanpa ketergantungan server eksternal.
