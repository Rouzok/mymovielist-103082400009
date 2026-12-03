# MyMovieList

MyMovieList adalah aplikasi Android untuk mencatat film yang sudah ditonton
atau ingin ditonton. Proyek ini dibuat untuk UTS Pemrograman Mobile.

## Identitas

| Nama Lengkap      | NIM          | Kelas    |
| ----------------- | ------------ | -------- |
| Akhmad Alvan Hani | 103082400009 | SE 07-02 |

## Tangkapan Layar

### Beranda, Daftar Film, dan Profil

| Beranda kosong                                                                                         | Beranda dengan film                                                                                       |
| ------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------- |
| <img src="docs/screenshots/beranda(empty).jpeg" alt="Beranda saat daftar film kosong" width="200">     | <img src="docs/screenshots/beranda.jpeg" alt="Beranda dengan statistik dan film terbaru" width="200">     |
| **Daftar Film kosong**                                                                                 | **Form Profil**                                                                                           |
| <img src="docs/screenshots/daftar-film(empty).jpeg" alt="Daftar Film saat belum ada film" width="200"> | <img src="docs/screenshots/profil(empty).jpeg" alt="Form Profil dengan kolom biodata kosong" width="200"> |

### Tambah Film dan Filter Genre

| Ajakan tambah film                                                                                                  | Form tambah film                                                                                                      |
| ------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| <img src="docs/screenshots/tambah-film(alert-triggered).jpeg" alt="Snackbar dengan aksi Tambah" width="200">        | <img src="docs/screenshots/tambah-film.jpeg" alt="Dialog form tambah film" width="200">                               |
| **Notifikasi tambah berhasil**                                                                                      | **Filter genre**                                                                                                      |
| <img src="docs/screenshots/notif-tambah-film(success).jpeg" alt="Notifikasi film berhasil ditambahkan" width="200"> | <img src="docs/screenshots/filter-daftar-film.jpeg" alt="Daftar Film setelah difilter berdasarkan genre" width="200"> |

### Detail, Edit, dan Hapus Film

| Detail tanpa poster                                                                                             | Form edit film                                                                                                 |
| --------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| <img src="docs/screenshots/detail-film(no-image).jpeg" alt="Detail Film dengan placeholder poster" width="200"> | <img src="docs/screenshots/edit-film.jpeg" alt="Form edit yang sudah terisi dengan data film" width="200">     |
| **Konfirmasi hapus**                                                                                            | **Notifikasi hapus berhasil**                                                                                  |
| <img src="docs/screenshots/alert-hapus-film.jpeg" alt="Dialog konfirmasi hapus film" width="200">               | <img src="docs/screenshots/notif-hapus-film(success).jpeg" alt="Notifikasi film berhasil dihapus" width="200"> |

### Kamera Poster

| Kamera belakang                                                                               | Kamera depan                                                                                           |
| --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| <img src="docs/screenshots/kamera-belakang.jpeg" alt="Pratinjau kamera belakang" width="200"> | <img src="docs/screenshots/kamera-depan.jpeg" alt="Pratinjau kamera depan" width="200">                |
| **Hasil foto**                                                                                | **Detail dengan poster**                                                                               |
| <img src="docs/screenshots/kamera-photo.jpeg" alt="Hasil foto untuk poster film" width="200"> | <img src="docs/screenshots/detail-film.jpeg" alt="Detail Film dengan poster hasil kamera" width="200"> |

## Fitur Utama

| No  | Fitur                     | Deskripsi/Penjelasan                                                                                                                              |
| --- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Beranda                   | Menampilkan jumlah film, rata-rata rating, genre terbanyak, dan hingga tiga film terbaru berdasarkan tanggal tonton.                              |
| 2   | Daftar Film               | Filter film berdasarkan genre. Ketuk film untuk membuka detail, tekan lama untuk mengedit, dan ketuk dua kali untuk menghapus setelah konfirmasi. |
| 3   | Form Tambah dan Edit Film | Isi judul, genre, rating, tanggal tonton, dan catatan.                                                                                            |
| 4   | Kamera Poster             | Gunakan kamera depan atau belakang untuk mengambil foto, melihat pratinjau, dan memasang foto sebagai poster film.                                |
| 5   | Profil                    | Isi form biodata. Data film dan biodata disimpan selama sesi aplikasi berjalan.                                                                   |

## Teknologi

| Teknologi                         | Penggunaan                                   |
| --------------------------------- | -------------------------------------------- |
| Flutter 3.47.4 dan Dart 3.13.3    | Antarmuka dan logika aplikasi                |
| GetX (`get`)                      | State reaktif, navigasi, dan notifikasi      |
| `camera`                          | Pratinjau kamera dan pengambilan foto poster |
| `flutter_test` dan GitHub Actions | Pengujian dan analisis kode                  |

## Cara Menjalankan

1. Siapkan Flutter 3.47.4 dan Android SDK. Jalankan emulator atau hubungkan ponsel Android dengan USB debugging aktif. Aplikasi memerlukan Android API 24 atau lebih baru.
2. Dari folder utama proyek, jalankan:

   ```sh
   flutter pub get
   flutter devices
   flutter run
   ```

3. Izinkan akses kamera saat pertama kali membuka fitur foto poster.

Untuk memeriksa kode dan menjalankan pengujian:

```sh
flutter analyze
flutter test
```

## Kredit Tutorial
