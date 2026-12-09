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

## Panduan Setup & Menjalankan Aplikasi

### Prasyarat

- **Flutter SDK** dengan Dart SDK yang memenuhi batas versi pada `pubspec.yaml` (`^3.13.7`).
- **Git** untuk mengambil source code.
- Emulator atau perangkat untuk menjalankan aplikasi. Jalankan `flutter doctor` untuk memeriksa kebutuhan platform yang dipilih.

### Instalasi

```bash
git clone https://github.com/PBP-E-Kelompok-04/GassWatt_mobile.git
cd gasswatt_mobile
flutter pub get
```

Jalankan aplikasi dengan:

```bash
flutter run
```

Untuk memilih perangkat, lihat daftar perangkat yang tersedia dengan `flutter devices`, lalu jalankan `flutter run -d <device_id>`.

### Konfigurasi URL Backend

Aplikasi membaca URL server dari `API_BASE_URL` saat build/run. Nilai ini adalah URL dasar server, tanpa slash di akhir dan tanpa suffix `/api/v1`.

Untuk menjalankan aplikasi dengan backend PWS:

```bash
flutter run --dart-define=API_BASE_URL=https://arya-dwipa-gasswatt.pws.cs.ui.ac.id
```

Untuk membuat build web yang menggunakan backend PWS:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://arya-dwipa-gasswatt.pws.cs.ui.ac.id
```

`API_BASE_URL` adalah nilai compile-time Flutter, bukan environment variable yang dibaca aplikasi saat runtime. Karena itu, berikan nilai tersebut setiap kali membuat build; mengubah environment variable di server PWS saja tidak akan mengubah URL backend pada build yang sudah dibuat.

Jika `API_BASE_URL` tidak diberikan, aplikasi menggunakan `http://127.0.0.1:8000` untuk web dan `http://10.0.2.2:8000` untuk target non-web. Alamat `10.0.2.2` ditujukan untuk Android Emulator; sesuaikan URL untuk platform lain. Untuk perangkat fisik, gunakan alamat IP komputer yang menjalankan backend dan pastikan perangkat dapat mengaksesnya. Gunakan HTTPS untuk server yang diakses melalui jaringan publik.

---

## Struktur Kode

- `lib/main.dart`: inisialisasi aplikasi, penyedia state, dan definisi rute.
- `lib/auth/`: halaman login dan registrasi.
- `lib/dashboard/`: dashboard pengguna, survei, profil, cuaca, dan emisi.
- `lib/admin/`: halaman dashboard dan pengelolaan admin.
- `lib/services/`: komunikasi API, autentikasi, serta layanan aplikasi.
- `lib/models/`: model data yang digunakan aplikasi.
- `lib/widgets/`: widget UI yang digunakan kembali.
- `lib/public/`: halaman publik seperti About dan FAQ.

## Cara Menggunakan Fitur

1. Pengunjung dapat membuka halaman Home, About, dan FAQ. Login atau registrasi diperlukan untuk fitur yang membutuhkan akun.
2. Setelah login, pengguna dapat mengisi dan mengelola inventaris listrik, transportasi, dan reusable melalui halaman survei.
3. Dashboard dan halaman emisi menampilkan ringkasan serta riwayat emisi. Pengguna juga dapat melihat rekomendasi dan mengelola lokasi untuk informasi cuaca.
4. Admin dapat membuka portal admin untuk melihat statistik, mengelola pengguna, dan mengelola FAQ.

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
| `/api/v1/admin/dashboard/` | `GET` | Mengambil ringkasan statistik keseluruhan untuk Admin Portal (total pengguna, pengguna aktif, total FAQ aktif, dan total emisi CO₂e). |
| `/api/v1/admin/users/` | `GET` | Mengambil daftar seluruh pengguna terdaftar beserta role dan status aktifnya untuk halaman Kelola Pengguna. |
| `/api/v1/admin/users/<user_id>/` | `DELETE` | Menghapus akun pengguna tertentu berdasarkan ID (dengan validasi agar admin tidak dapat menghapus akunnya sendiri). |
| `/api/v1/admin/faq/` | `GET`, `POST` | `GET` mengambil seluruh daftar FAQ (aktif maupun nonaktif). `POST` menambahkan pertanyaan FAQ baru (`question`, `answer`) oleh admin (`201 Created`). |
| `/api/v1/admin/faq/<faq_id>/` | `GET`, `PUT`, `PATCH`, `DELETE` | Membaca detail, memperbarui penuh (`PUT`), memperbarui sebagian (`PATCH`), atau menghapus (`DELETE`) entri FAQ berdasarkan ID. |  
| `/api/v1/electricity/` | `GET`, `HEAD`, `POST` | Mengambil daftar survei listrik atau menambahkan survei baru. Server menghitung konsumsi listrik dan estimasi emisi CO₂, lalu menyinkronkan log emisi. |  
| `/api/v1/electricity/<survey_id>/` | `GET`, `PUT`, `PATCH`, `DELETE` | Melihat, memperbarui, atau menghapus survei listrik milik pengguna berdasarkan UUID, lalu menyinkronkan log emisi. |  
| `/api/v1/reusable/` | `GET`, `HEAD`, `POST` | Mengambil daftar atau menambahkan survei barang pakai ulang. Server menghitung estimasi emisi CO₂ dan menyinkronkan log emisi. |  
| `/api/v1/reusable/<survey_id>/` | `GET`, `PUT`, `PATCH`, `DELETE` | Melihat, memperbarui, atau menghapus survei reusable milik pengguna berdasarkan UUID, lalu menyinkronkan log emisi. |  
| `/api/v1/faq/` | `GET`, `POST` | Mengambil daftar FAQ aktif atau menambahkan FAQ baru melalui admin. |  
| `/api/v1/faq/<faq_id>/` | `GET`, `PUT`, `PATCH`, `DELETE` | Melihat detail, memperbarui, atau menghapus FAQ berdasarkan ID. Pengelolaan hanya dapat dilakukan oleh admin. |  
| `/api/v1/sessions/` | `POST`, `DELETE` | Membuat sesi baru (login pengguna) atau menghapus sesi aktif (logout). |
| `/api/v1/users/` | `POST` | Mendaftarkan akun pengguna baru (registrasi). |
| `/api/v1/users/me/` | `GET`, `PATCH`, `DELETE` | Melihat, memperbarui sebagian data profil, atau menghapus akun pengguna yang sedang login. |
| `/api/v1/users/me/password/` | `PUT` | Mengubah kata sandi akun pengguna yang sedang login. |
| `/api/v1/validate-field/` | `POST` | Memvalidasi ketersediaan atau format kolom input (seperti username atau email) secara real-time. |
| `/api/v1/electricity/chart/` | `GET` | Mengambil data 7 hari terakhir penggunaan listrik untuk tabel. |


---


---

## Daftar Modul dan Pembagian Kerja per Anggota

| Anggota | NPM | Modul / Fitur yang Diimplementasikan |
| :--- | :---: | :--- |
| **Fernando Hazel** | 2506587195 | **Autentikasi & Profil Pengguna:** Implementasi halaman login, registrasi, logout menggunakan `pbp_django_auth`, serta manajemen dan tampilan profil pengguna. |
| **Sofie Daniella Ang** | 2506619562 | **Portal & Profil Admin:** Implementasi tampilan profil admin, pengelolaan daftar pengguna, manajemen konten FAQ, serta statistik penggunaan aplikasi. |
| **Yohana Louisa Saragih** | 2506584205 | **Halaman Publik & Survei Inventaris:** Implementasi tampilan *Landing/Home*, *About Us*, daftar *FAQ*, serta form dan integrasi API survei inventarisasi barang guna ulang (*reusable items*). |
| **Arya Dwipa Wicaksana** | 2506623111 | **Fitur Cuaca & Rekomendasi:** Integrasi survei inventarisasi listrik, tampilan cuaca *real-time* berdasarkan lokasi pengguna (pencarian lokasi & koordinat GPS dari Open-Meteo API) serta rekomendasi aktivitas berbasis cuaca. |
| **Suruuri Isya Alfaruq** | 2506548080 | **Dashboard Utama, Grafik & Survei Transportasi:** Implementasi ringkasan perhitungan emisi & *eco-score*, rekomendasi berbasis emisi, grafik tren emisi, kartu ringkasan pada Dashboard utama, serta modul survei inventarisasi transportasi. |

---

## Peran (Aktor) Pengguna Aplikasi

1. **Pengunjung Tanpa Login (*Guest*):**
   - Dapat mengakses halaman pembuka aplikasi, informasi umum tentang **GassWatt** (*About Us*), dan daftar pertanyaan umum (*FAQ*), namun diarahkan untuk melakukan login terlebih dahulu sebelum dapat mengakses fitur survei maupun dashboard.
2. **Pengguna Terautentikasi (*User*):**
   - Dapat mengelola profil pribadi, mengisi survei kebiasaan harian (perangkat listrik, transportasi, dan barang guna ulang), menyimpan lokasi cuaca, serta memantau estimasi emisi karbon, grafik tren, riwayat aktivitas, dan rekomendasi personal yang tersinkronisasi dengan akun web PWS.
3. **Admin:**
   - Memiliki hak akses khusus untuk membuka portal admin di dalam aplikasi guna mengelola data pengguna, menambah/memperbarui/menghapus konten *FAQ*, serta memantau statistik keseluruhan penggunaan aplikasi.

## Menjalankan Pengujian

Jalankan seluruh pengujian Flutter dengan:

```bash
flutter test
```

Untuk memeriksa analisis statis kode:

```bash
flutter analyze
```

## AI Disclosure (Template)

Isi tabel berikut sesuai penggunaan AI yang benar-benar dilakukan dalam pengembangan aplikasi mobile. Hapus baris contoh setelah diganti dengan informasi sebenarnya.

| No. | Bagian/Fitur | Alat | Bentuk Penggunaan |
| :---: | :--- | :--- | :--- |
| 1 | foto profil header | Gemini & Github Co-Pilot | cara mengambil gambar profil dari hasil return api_client |
| 2 | Inventarisasi Survey | Gemini & Github Co-Pilot | cara filter widgets-widgets yang sesuai |
| 3 | dashboard, survey transport, emisi | Gemini & Github Co-Pilot | Cara menampilkan widgets spinning dan pesan error lainnya berdasarkan status code |
| 4 | Reusable Survey | Gemini & Chat GPT | Membantu integrasi API dan filter data |
| 5 | FAQ | Gemini & Chat GPT | Membantu implementasi pengelolaan tampilan daftar FAQ |
| 6 | Home & About | Gemini & Chat GPT | Membantu penyusunan layout dan konsistensi design halaman |
| 7 | Login & Registration | Claude | Membantu membangun boilerplate dari contoh tutorial dan tugas serta guards sesuai untuk user login |
| 8 | Weather | Gemini | Membantu dalam implementasi pengambilan lokasi melalui GPS dan menampilkan map berdasarkan lokasi aktif. |
| 9 | Diagram batang listrik | Gemini | Membantu dalam mengimplementasikan widget diagram. |
| 10 | Admin Dashboard, Users, & FAQ| Gemini | Membantu integrasi endpoint API admin dan autentikasi token.|
| 11 | Diagram Donat & Trend (Admin Dashboard) | Gemini | Membantu mengimplementasikan widget custom chart (donat kategori emisi dan grafik tren) | 
| 12 | Tipografi Global (Poppins) | Gemini | Membantu konfigurasi bundling font lokal Poppins di pubspec.yaml dan ThemeData tanpa konflik dependency |
| 13 | assets/images/logo | Gemini & Github Co-pilot | Membantu dalam implementasi penggunaan logo.png pada widgets menggantikan icons.eco_outlined. |

## Referensi

- Desain Figma GassWatt: <https://www.figma.com/design/smLsJmdd3R4Z5DMCoHq1xS/GassWatt?node-id=0-1&t=TZGIqgrjTskNhzp8-1>
- Website GassWatt: <https://arya-dwipa-gasswatt.pws.cs.ui.ac.id/>
- Dokumentasi Open-Meteo: <https://open-meteo.com/en/docs>
- Tautan Release APK Github Actions: <https://github.com/PBP-E-Kelompok-04/GassWatt_mobile/releases/tag/v1.0.0>
