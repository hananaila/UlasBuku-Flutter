# UlasBuku-Flutter

Aplikasi mobile berbasis **Flutter** untuk membaca informasi buku, menulis ulasan, memberikan rating, menyimpan daftar bacaan, serta berinteraksi dengan ulasan pengguna lain.

---

## Fitur Utama

| Fitur | Keterangan |
|-------|------------|
| Autentikasi | Login, registrasi akun baru, dan edit profil pengguna |
| Beranda & Kategori | Daftar buku dengan filter berdasarkan genre/kategori |
| Pencarian | Cari buku berdasarkan judul atau nama penulis |
| Detail Buku & Penulis | Informasi lengkap buku (sinopsis, ISBN, penerbit, tahun) serta daftar buku per penulis |
| Ulasan & Rating | Tulis ulasan, beri rating bintang, dan pilih mode anonim |
| Interaksi Ulasan | Sukai (*agree*) ulasan dan kirim balasan (*reply*) pada ulasan pengguna lain |
| Daftar Simpan | Simpan buku ke daftar bacaan pribadi (*bookmark*) |
| Profil & Riwayat | Lihat profil pengguna dan riwayat ulasan yang pernah dibuat |

---

## Teknologi

- **Bahasa** : Dart (`^3.12.1`)
- **Framework / UI** : Flutter (`3.44.1`, Material 3)
- **Database** : Hive (`hive` & `hive_flutter`) dengan data awal dari `assets/books.json`
- **State Management & Routing** : GetX (`GetMaterialApp`, `GetxController`, `Bindings`, `AppPages`)
- **Tools** : Android Studio / VS Code / Flutter SDK

---

## Tampilan Aplikasi (Screenshots)

### 1. Autentikasi & Beranda
<table align="center">
  <tr>
    <th width="25%" align="center">Splash Screen</th>
    <th width="25%" align="center">Login</th>
    <th width="25%" align="center">Register</th>
    <th width="25%" align="center">Beranda</th>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/01_splash.jpeg" width="180" alt="Splash Screen" /></td>
    <td align="center"><img src="screenshots/02_login.jpeg" width="180" alt="Login" /></td>
    <td align="center"><img src="screenshots/03_register.jpeg" width="180" alt="Register" /></td>
    <td align="center"><img src="screenshots/04_home.jpeg" width="180" alt="Beranda" /></td>
  </tr>
</table>

### 2. Eksplorasi & Detail Buku
<table align="center">
  <tr>
    <th width="25%" align="center">Pencarian</th>
    <th width="25%" align="center">Detail Buku</th>
    <th width="25%" align="center">Tambah Ulasan</th>
    <th width="25%" align="center">Semua Ulasan &amp; Balasan</th>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/05_search.jpeg" width="180" alt="Pencarian" /></td>
    <td align="center"><img src="screenshots/06_book_detail.jpeg" width="180" alt="Detail Buku" /></td>
    <td align="center"><img src="screenshots/07_add_review.jpeg" width="180" alt="Tambah Ulasan" /></td>
    <td align="center"><img src="screenshots/08_all_reviews.jpeg" width="180" alt="Semua Ulasan" /></td>
  </tr>
</table>

### 3. Penulis, Simpanan & Profil
<table align="center">
  <tr>
    <th width="25%" align="center">Buku per Penulis</th>
    <th width="25%" align="center">Daftar Simpan</th>
    <th width="25%" align="center">Profil</th>
    <th width="25%" align="center">Riwayat Ulasan</th>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/09_author_books.jpeg" width="180" alt="Buku per Penulis" /></td>
    <td align="center"><img src="screenshots/10_saved_books.jpeg" width="180" alt="Daftar Simpan" /></td>
    <td align="center"><img src="screenshots/11_profile.jpeg" width="180" alt="Profil" /></td>
    <td align="center"><img src="screenshots/12_review_history.jpeg" width="180" alt="Riwayat Ulasan" /></td>
  </tr>
</table>

---

## Struktur Proyek

```text
lib/
├── main.dart
└── app/
    ├── bindings/      # Dependency injection GetX
    ├── controllers/   # Logika state & aksi pengguna
    ├── models/        # Model Book, Category, Review, Reply, User
    ├── routes/        # Definisi rute & halaman GetX
    ├── services/      # AppDatabaseHelper (Hive) & BookService
    ├── theme/         # Warna & tema aplikasi
    ├── views/         # 13 halaman antarmuka aplikasi
    └── widgets/       # Komponen UI reusable & maskot Buki
```

---

## Cara Menjalankan

1. Clone repository ini:
   ```bash
   git clone https://github.com/hananaila/UlasBuku-Flutter.git
   ```
2. Masuk ke folder project dan unduh dependensi:
   ```bash
   cd UlasBuku-Flutter
   flutter pub get
   ```
3. Hubungkan perangkat Android atau jalankan emulator, lalu jalankan aplikasi:
   ```bash
   flutter run
   ```

### Akun Demo
- **Email:** `feizia@ulasbuku.id`
- **Password:** `password123`

---

## Anggota Kelompok

| Nama | NIM |
|------|-----|
| Salsabila Firzah Amanina | H1D024069 |
| Putri Isnaini Laksita Utami | H1D024078 |
| Hana Naila Rahmadina | H1D024093 |
| Zainab Feizia | H1D024097 |

---

<div align="center">
  <sub>Project ini dibuat untuk keperluan tugas mata kuliah Pemrograman Mobile.</sub>
</div>
