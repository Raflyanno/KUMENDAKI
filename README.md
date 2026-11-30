# KUMENDAKI — Prototype Flutter (Offline-First)

Prototype aplikasi bergerak **KUMENDAKI** untuk klaster enam gunung di Jawa Tengah dan DIY (Prau, Sindoro, Sumbing, Merbabu, Slamet, dan Merapi sebagai studi kasus *blacklist*), disusun berdasarkan proposal proyek Kelompok 12 Kelas A Informatika FT UNSOED.

## Fitur yang Diimplementasikan (Versi Prototype / Simulasi)

| ID | Fitur | Implementasi pada Prototype |
|---|---|---|
| **F1** | Volcanic & Weather Safety Gate, Rute Transit, Smart Checklist | `HomeScreen` (Layar 1), `PlannerScreen` (Layar 2), `SafetyGateService` |
| **F2** | Pelacakan GPS Offline & Check-in Pos (Geofence 50 m) + P3K Luring | `TrackingScreen` (Layar 3, tema gelap hemat daya), `DatabaseHelper` (SQLite) |
| **F3** | Validasi Puncak Antikecurangan & Kanvas Paspor Stiker Digital | `AntiCheatValidator`, `PassportScreen` (Layar 4, drag & rotate stiker) |
| **F4** | Pengelolaan Status Gunung, Checkpoint, & Jejak Audit | `AdminScreen`, `RbacService`, tabel `safety_audit_logs` |

## Cakupan Kebutuhan Nonfungsional
- **N1 (RBAC & Keamanan):** `RbacService` menolak panggilan pengubahan status dari peran `Pendaki` atau `Tamu` dengan simulasi `HTTP 403 Forbidden`.
- **N2 (Usability):** Alur linier Layar 1 -> Layar 2 -> Layar 3 -> Layar 4 dengan validasi input yang spesifik.
- **N3 (Offline-First & Sinkronisasi):** Penulisan transaksional SQLite per titik GPS (`gps_points`) beserta mekanisme *idempotency key* pada `SyncService` untuk mencegah duplikasi saat sinkronisasi.

## Cara Menjalankan Proyek

Pastikan Flutter SDK (>= 3.19 / Dart >= 3.2) sudah terpasang di perangkat Anda.

```bash
# 1. Ekstrak arsip lalu masuk ke folder proyek
cd kumendaki_flutter_prototype

# 2. Generate file konfigurasi platform Android/iOS bawaan Flutter
flutter create .

# 3. Pasang seluruh dependensi
flutter pub get

# 4. Jalankan pengujian unit otomatis (skenario U1, U2, U3a, U3b, U4, U6)
flutter test

# 5. Jalankan aplikasi di emulator atau ponsel Android
flutter run
```

## Batas Prototype (Penting)
- Data status vulkanik (MAGMA Indonesia), prakiraan cuaca (BMKG), rute transit multimoda, serta lintasan GPS (GPX normal & Fake GPS) pada versi ini masih berupa **data simulasi lokal**.
- Layanan backend PostgreSQL + PostGIS dan autentikasi JWT disimulasikan melalui *service layer* lokal agar seluruh alur U1–U6 dapat diperagakan secara mandiri pada tahap prototype.
