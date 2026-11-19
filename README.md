# GassWatt Mobile

Proyek Akhir Semester Kelompok 4 — Pemrograman Berbasis Platform

## Anggota Kelompok

| No | Nama Lengkap | NPM |
| :---: | :--- | :---: |
| 1 | Fernando Hazel | 2506587195 |
| 2 | Sofie Daniella Ang | 2506619562 |
| 3 | Yohana Louisa Saragih | 2506584205 |
| 4 | Arya Dwipa Wicaksana | 2506623111 |
| 5 | Suruuri Isya Alfaruq | 2506548080 |

---

## Deskripsi Aplikasi

**GassWatt Mobile** adalah aplikasi *cross-platform* berbasis **Flutter** yang terintegrasi langsung dengan layanan web **GassWatt** (Proyek Tengah Semester) yang di-*deploy* pada **Pacil Web Service (PWS)**. Aplikasi ini membantu pengguna memahami, mencatat, dan mengevaluasi jejak karbon dari aktivitas sehari-hari—khususnya konsumsi energi listrik, transportasi, dan penggunaan barang guna ulang (*reusable items*)—di lingkungan rumah tangga maupun anak kos.

Melalui antarmuka mobile yang responsif, pengguna dapat:
- Mengisi survei inventarisasi perangkat listrik, moda transportasi, dan barang guna ulang untuk menghitung estimasi emisi karbon harian serta *eco-score*.
- Memantau riwayat emisi dan visualisasi grafik tren emisi mingguan pada dashboard.
- Mendapatkan rekomendasi pengurangan emisi yang dipersonalisasi berdasarkan profil emisi dan kondisi cuaca *real-time* di lokasi pengguna (terintegrasi dengan Open-Meteo API).

---

## Alur Pengintegrasian Data (Flutter ↔ Django PWS)

Aplikasi mobile **GassWatt** berkomunikasi dengan server aplikasi web Django yang di-*deploy* di PWS (`https://arya-dwipa-gasswatt.pws.cs.ui.ac.id/`) menggunakan arsitektur **RESTful API** berbasis **Django REST Framework (DRF)** dengan pertukaran data berformat **JSON**.



---

## Daftar Modul dan Pembagian Kerja per Anggota

| Anggota | NPM | Modul / Fitur yang Diimplementasikan |
| :--- | :---: | :--- |
| **Fernando Hazel** | 2506587195 | **Autentikasi & Profil Pengguna:** Implementasi halaman login, registrasi, logout menggunakan `pbp_django_auth`, serta manajemen dan tampilan profil pengguna. |
| **Sofie Daniella Ang** | 2506619562 | **Portal & Profil Admin:** Implementasi tampilan profil admin, pengelolaan daftar pengguna, manajemen konten FAQ, serta statistik penggunaan aplikasi. |
| **Yohana Louisa Saragih** | 2506584205 | **Halaman Publik & Survei Inventaris:** Implementasi tampilan *Landing/Home*, *About Us*, daftar *FAQ*, serta form dan integrasi API survei inventarisasi listrik dan barang guna ulang (*reusable items*). |
| **Arya Dwipa Wicaksana** | 2506623111 | **Fitur Cuaca & Rekomendasi:** Integrasi tampilan cuaca *real-time* berdasarkan lokasi pengguna (pencarian lokasi & koordinat GPS dari Open-Meteo API) serta rekomendasi aktivitas berbasis cuaca. |
| **Suruuri Isya Alfaruq** | 2506548080 | **Dashboard Utama, Grafik & Survei Transportasi:** Implementasi ringkasan perhitungan emisi & *eco-score*, rekomendasi berbasis emisi, grafik tren emisi, kartu ringkasan pada Dashboard utama, serta modul survei inventarisasi transportasi. |

---

## Peran (Aktor) Pengguna Aplikasi

1. **Pengunjung Tanpa Login (*Guest*):**
   - Dapat mengakses halaman pembuka aplikasi, informasi umum tentang **GassWatt** (*About Us*), dan daftar pertanyaan umum (*FAQ*), namun diarahkan untuk melakukan login terlebih dahulu sebelum dapat mengakses fitur survei maupun dashboard.
2. **Pengguna Terautentikasi (*User*):**
   - Dapat mengelola profil pribadi, mengisi survei kebiasaan harian (perangkat listrik, transportasi, dan barang guna ulang), menyimpan lokasi cuaca, serta memantau estimasi emisi karbon, grafik tren, riwayat aktivitas, dan rekomendasi personal yang tersinkronisasi dengan akun web PWS.
3. **Admin:**
   - Memiliki hak akses khusus untuk membuka portal admin di dalam aplikasi guna mengelola data pengguna, menambah/memperbarui/menghapus konten *FAQ*, serta memantau statistik keseluruhan penggunaan aplikasi.

---

## Panduan Setup & Instalasi Lokal (Flutter)

### Prasyarat Sistem
- **Flutter SDK** (versi stabil terbaru, minimal 3.x)
- **Dart SDK**
- **Android Studio / VS Code** dengan ekstensi Flutter & Dart
- Emulator Android / iOS Simulator / Perangkat fisik (*USB Debugging* aktif)

### Langkah Instalasi

1. Klon repositori dan masuk ke direktori proyek:
   ```bash
   git clone [https://github.com/PBP-E-Kelompok-04/GassWatt-Mobile.git](https://github.com/PBP-E-Kelompok-04/GassWatt-Mobile.git)
   cd GassWatt-Mobile