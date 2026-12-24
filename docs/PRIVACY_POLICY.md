# Kebijakan Privasi — KUMENDAKI

**Terakhir diperbarui:** 24 Desember 2026  
**Pengembang:** Raflyanno Kautsar Wibowo (`id.kumendaki.app`)

## 1. Data yang Dikumpulkan
1. **Lokasi GPS Presisi (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`):**
   - Digunakan untuk pelacakan jejak pendakian secara *offline*, verifikasi *geofence* pos pendakian (radius 50 m), tampilan koordinat darurat di `EmergencyP3kScreen`, dan deteksi *Mock Location* / *Fake GPS* (`isMocked`).
   - Titik GPS disimpan terlebih dahulu di SQLite lokal perangkat dan hanya disinkronkan ke server Supabase (`gps_points`) saat pengguna menyelesaikan pendakian atau menekan sinkronisasi dengan sesi akun aktif.
2. **Data Akun & Profil (Opsional / Mode Terautentikasi):**
   - Email, nama tampilan, dan peran (`pendaki` / `admin`) melalui Supabase Auth (JWT) untuk sinkronisasi aktivitas, stiker paspor digital, dan audit keselamatan.
3. **Permintaan Data Cuaca Publik (BMKG Open Data):**
   - Aplikasi mengambil prakiraan cuaca tingkat kecamatan/desa basecamp gunung (`api.bmkg.go.id`) tanpa mengirimkan data pribadi atau koordinat GPS pengguna ke BMKG.

## 2. Penyimpanan & Keamanan
- Penyimpanan lokal menggunakan database SQLite terisolasi di sandbox aplikasi.
- Komunikasi jaringan menggunakan HTTPS/TLS. Akses tabel server dilindungi *Row Level Security* (RLS) berbasis JWT sehingga pengguna hanya dapat mengakses data miliknya sendiri.

## 3. Hak Pengguna & Penghapusan Data
Pengguna dapat menghapus data lokal dengan menghapus data/aplikasi di perangkat, atau mengajukan penghapusan akun & data server melalui kontak pengembang resmi.

## 4. Kontak Pengembang
Untuk pertanyaan privasi atau permintaan penghapusan data, hubungi pengembang melalui repositori resmi KUMENDAKI atau email dukungan yang tercantum di halaman toko aplikasi.
