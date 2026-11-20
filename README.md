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

**GassWatt Mobile** adalah aplikasi *cross-platform* berbasis **Flutter** yang terintegrasi langsung dengan layanan web **GassWatt** (Proyek Tengah Semester) yang di-*deploy* pada **Pacil Web Service (PWS)**. Aplikasi ini membantu pengguna memahami, mencatat, dan mengevaluasi jejak karbon dari aktivitas sehari-hari—khususnya konsumsi energi listrik, transportasi, dan penggunaan barang guna ulang (*reusable items*) di lingkungan rumah tangga maupun anak kos.

Melalui antarmuka mobile yang responsif, pengguna dapat:
- Mengisi survei inventarisasi perangkat listrik, moda transportasi, dan barang guna ulang untuk menghitung estimasi emisi karbon harian serta *eco-score*.
- Memantau riwayat emisi dan visualisasi grafik tren emisi mingguan pada dashboard.
- Mendapatkan rekomendasi pengurangan emisi yang dipersonalisasi berdasarkan profil emisi dan kondisi cuaca *real-time* di lokasi pengguna (terintegrasi dengan Open-Meteo API).

---

## Alur Pengintegrasian Data (Flutter ↔ Django PWS)

Aplikasi mobile **GassWatt** berkomunikasi dengan server aplikasi web Django yang di-*deploy* di PWS (`https://arya-dwipa-gasswatt.pws.cs.ui.ac.id/`) menggunakan arsitektur **RESTful API** berbasis **Django REST Framework (DRF)** dengan pertukaran data berformat **JSON**.

### Daftar Endpoint API Utama

| Path | Metode | Alur Data |
| :--- | :--- | :--- |
| `/api/v1/emissions/chart/` | `GET` | Mengambil data emisi 7 hari terakhir (`labels` & `datasets`) untuk dirender menjadi grafik di mobile. |
| `/api/v1/emissions/dashboard/` | `GET` | Mengambil ringkasan metrik dashboard (emisi hari ini, total 7 hari, emisi per kategori, skor eco, dan jarak yang dihindari). |
| `/api/v1/recommendations/` | `GET` | Mengambil daftar teks rekomendasi yang disesuaikan dari target mingguan dan data survei pengguna. |
| `/api/v1/targets/weekly/` | `GET` | Mengambil progres pengurangan emisi minggu ini dibanding minggu lalu (`co2_reduced_kg`, persentase target/aktual, dan status tercapai). |
| `/api/v1/transportations/` | `GET`, `HEAD`, `POST` | `GET` mengambil daftar survei transportasi. `POST` menambah survei baru (`transport_mode`, `daily_distance_km`, `notes`), lalu server menghitung emisi dan menyinkronkan log (`201 Created`). |
| `/api/v1/transportations/<survey_id>/` | `GET`, `PUT`, `PATCH`, `DELETE` | Membaca, mengubah penuh (`PUT`), mengubah sebagian (`PATCH`), atau menghapus (`DELETE`) satu survei milik pengguna berdasarkan UUID, lalu menyinkronkan ulang log emisi. |
| `/api/v1/weather/search/` | `GET` | Mencari lokasi melalui Open-Meteo Geocoding API, lalu mengembalikan daftar lokasinya. |
| `/api/v1/weather/current/` | `GET` | Mengambil data cuaca berdasarkan lokasi dan memberikan rekomendasi berdasarkan kondisi cuaca. |
| `/api/v1/weather/locations/` | `GET`, `HEAD`, `POST` | `GET` untuk mengambil daftar lokasi yang sudah tersimpan dan `POST` untuk mengupdate nama lokasi jika koordinatnya sama, lalu menjadikannya lokasi yang aktif. |
| `/api/v1/weather/locations/<location_id>/` | `GET`, `HEAD`, `PUT`, `PATCH`, `DELETE` | `GET` untuk mengambil detai lokasi, `PUT` atau `PATCH` untuk mengubah nama lokasi, dan `DELETE` untuk menghapus lokasi berdasarkan ID. |
| `/api/v1/weather/locations/<location_id>/activate/` | `GET`, `POST` | `GET` untuk mengambil detail lokasi dan `POST` untuk mengaktifkan atau menonaktifkan lokasi berdasarkan ID. |

---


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

