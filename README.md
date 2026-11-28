# NusaInfo — Flutter HTTP & REST API

Aplikasi **NusaInfo** berbasis Flutter Material 3 untuk menampilkan dan mengelola pengumuman kampus dari REST API (`https://jsonplaceholder.typicode.com`) menggunakan package `http`.

## Identitas Mahasiswa
- **Nama:** Ratu Fawwaz
- **NIM:** 20240040288
- **Program Studi / Kelas:** S1 Teknik Informatika — TI24
- **Universitas:** Universitas Nusa Putra

## Fitur Utama
1. **Home Screen (`lib/screens/home_screen.dart`)**
   - Mengambil daftar pengumuman dari `GET /posts` menggunakan `FutureBuilder` dan `ListView.builder`.
   - Pemanggilan `Future` dilakukan di `initState()` (bukan di dalam `build()`).
   - Dilengkapi **skeleton loading**, `RefreshIndicator` (pull-to-refresh), pesan error saat internet mati beserta tombol **"Coba Lagi"**, serta `SnackBar` konfirmasi setelah pengumuman baru berhasil dibuat via `await Navigator.push()`.
2. **Detail Screen (`lib/screens/detail_screen.dart`)**
   - Menampilkan isi pengumuman yang dipilih beserta daftar komentar dari `GET /posts/{id}/comments`.
3. **Add Post Screen (`lib/screens/add_post_screen.dart`)**
   - Form Judul dan Isi dengan validasi `GlobalKey<FormState>`.
   - Mengirim data ke `POST /posts` menggunakan `jsonEncode()` melalui `PostService`.
4. **Arsitektur `PostService` (`lib/services/post_service.dart`)**
   - Seluruh request HTTP terpusat mengikuti urutan: buat alamat (`Uri.parse`), kirim request, cek status code, dan ubah JSON menjadi objek (`Post.fromJson` / `PostComment.fromJson`).

## Struktur Folder
```text
lib/
├── models/
│   └── post.dart
├── services/
│   └── post_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── detail_screen.dart
│   └── add_post_screen.dart
└── main.dart
```

## Cara Menjalankan
```bash
flutter pub get
flutter run
```
Untuk menjalankan di browser:
```bash
flutter run -d chrome
```

## Screenshot Hasil Aplikasi

| Home Screen (Daftar Pengumuman) | Detail Screen (Pengumuman & Komentar) |
| :---: | :---: |
| ![Home Screen](screenshots/01_home_screen.png) | ![Detail Screen](screenshots/02_detail_screen.png) |

| Add Post Screen (Form Pengumuman) | SnackBar Pengumuman Berhasil Dibuat |
| :---: | :---: |
| ![Add Post Screen](screenshots/03_add_post_screen.png) | ![SnackBar Berhasil](screenshots/04_snackbar_berhasil.png) |

| Pesan Error Saat Internet Mati ("Coba Lagi") |
| :---: |
| ![Error Offline](screenshots/05_error_offline.png) |
