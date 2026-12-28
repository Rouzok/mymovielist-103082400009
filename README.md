# MyMovieList

MyMovieList adalah aplikasi Android untuk mencatat film yang sudah ditonton
atau ingin ditonton. Versi UAS melanjutkan aplikasi UTS Pemrograman Mobile
dengan SQLite, rekomendasi MockAPI, review publik Firestore, dan lokasi menonton.

## Identitas

| Nama Lengkap      | NIM          | Kelas    |
| ----------------- | ------------ | -------- |
| Akhmad Alvan Hani | 103082400009 | SE 07-02 |

## Tangkapan Layar

### Profil dan kamera poster

| Form Profil | Pratinjau kamera |
| --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| <img src="docs/screenshots/profil(empty).jpeg" alt="Form Profil dengan kolom biodata kosong" width="200"> | <img src="docs/screenshots/kamera-belakang.jpeg" alt="Pratinjau kamera belakang" width="200"> |
| **Hasil foto**                                                                                | **Detail dengan poster**                                                                               |
| <img src="docs/screenshots/kamera-photo.jpeg" alt="Hasil foto untuk poster film" width="200"> | <img src="docs/screenshots/detail-film.jpeg" alt="Detail Film dengan poster hasil kamera" width="200"> |

## Fitur Utama

| No  | Fitur                     | Deskripsi/Penjelasan                                                                                                                              |
| --- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Beranda                   | Menampilkan jumlah film, rata-rata rating, genre terbanyak, dan hingga tiga film terbaru berdasarkan tanggal tonton.                              |
| 2   | Review Film               | Lihat review pribadi dan publik, cari judul atau pengulas, dan filter genre. Menu kartu menampilkan aksi yang tersedia untuk pemiliknya. |
| 3   | Form Tambah dan Edit Review | Isi judul, genre, rating, tanggal tonton, catatan, dan tempat menonton. |
| 4   | Kamera Poster             | Gunakan kamera depan atau belakang untuk mengambil foto, melihat pratinjau, dan memasang foto sebagai poster film.                                |
| 5   | Profil                    | Isi form biodata dan nama tampilan publik. Profil tersimpan di SQLite. |

## Soal 1 — SQLite

| Tambah review | Edit review yang sudah terisi |
| --- | --- |
| <img src="docs/screenshots/tambah-review.png" alt="Form Tambah Review dengan pilihan genre, rating, tanggal, dan tempat menonton" width="240"> | <img src="docs/screenshots/edit-review.png" alt="Form Edit Review dengan data Senja di Pelabuhan yang sudah terisi" width="240"> |
| **Konfirmasi hapus** | |
| <img src="docs/screenshots/hapus-review.png" alt="Konfirmasi bahwa menghapus review juga menarik salinan publik yang tertaut" width="240"> | |

`FilmHelper` menyimpan catatan tontonan pribadi di SQLite agar dapat dibuka
tanpa internet. `FilmController` membaca ulang tabel saat aplikasi dibuka
dan memperbarui daftar setelah setiap perubahan. Menu **Kelola review**
menyediakan **Edit**, yang membuka formulir terisi di bagian bawah layar,
serta **Hapus**, yang meminta konfirmasi. Kedua operasi
menggunakan ID film sehingga judul yang sama tetap bisa dibedakan.
Untuk poster, SQLite menyimpan lokasi berkas foto.

## Soal 2 — HTTP

Buka **Beranda → Rekomendasi Film** untuk melihat daftar rekomendasi bersama.
MockAPI menyimpan rekomendasi agar perubahan dapat dibaca dari perangkat lain.
Daftar ini terpisah dari riwayat tontonan pribadi di SQLite. Gunakan data fiktif.

`HttpController` menggunakan paket `http` untuk membaca dan menambah rekomendasi
serta mengubah dan menghapusnya berdasarkan ID. Halaman memuat ulang daftar
setelah perubahan berhasil. Respons di luar 2xx dianggap gagal. Jika permintaan
gagal saat menyimpan, isian tetap tersedia untuk dicoba lagi.

## Soal 3 — Cloud Firestore

| Review Film | Pratinjau publik |
| --- | --- |
| <img src="docs/screenshots/review-film.png" alt="Tab Semua dengan kartu Pribadi dan Publik serta tombol cari dan filter" width="240"> | <img src="docs/screenshots/pratinjau-publik.png" alt="Pratinjau yang menampilkan nama publik, teks review dan label Di Rumah sebelum konfirmasi" width="240"> |
| **Publikasi gagal** | **Review publik milik akun aktif** |
| <img src="docs/screenshots/gagal-publikasi.png" alt="Pratinjau menunjukkan review tersimpan di perangkat dan menyediakan tombol Coba Lagi" width="240"> | <img src="docs/screenshots/ulasan-publik-pemilik.png" alt="Kartu publik bertanda Ulasan Anda dengan menu kelola review" width="240"> |

Buka **Review Film** dari tab navigasi atau pintasan Beranda. **Semua**
menampilkan review pribadi dan feed publik. **Milik Saya** menampilkan
review di perangkat dan ulasan publik yang dimiliki UID aktif. ID tautan
menggabungkan dua salinan menjadi satu kartu di setiap tab. **Semua**
menampilkan teks yang telah dipublikasikan. **Milik Saya** menampilkan
catatan lokal terbaru beserta status salinan publiknya. Pencarian mencocokkan
judul dan nama pengulas. Ulasan lama tanpa genre muncul saat genre **Semua**.

Ketuk **+**, isi form, lalu pilih **Lanjut**. **Simpan Pribadi** hanya
menyimpan ke SQLite. **Bagikan ke Publik** membuka pratinjau dan meminta
konfirmasi sebelum menyimpan ke SQLite lalu Firestore. **Kembali**
mempertahankan draf. Pratinjau memakai **Nama Tampilan Publik** dari profil
atau nama samaran sekali pakai. Gunakan data fiktif.

Jika publikasi gagal, review tetap tersimpan di perangkat. **Coba Lagi**
menggunakan ID dokumen yang sama. Setelah aplikasi ditutup, buka
**Tinjau Publikasi** dari menu kartu dan konfirmasi kembali. Feed yang
belum terverifikasi tetap mengizinkan akses ke review lokal.
**Perbarui Ulasan Publik** menerbitkan perubahan lokal setelah dikonfirmasi.
**Tarik dari Publik** menghapus salinan publik dan menyimpan review lokal.
**Hapus** menghapus review lokal serta menarik salinan publik yang tertaut.

Firestore menyimpan salinan yang sengaja dibagikan agar perangkat lain
melihat perubahan secara langsung. Salinan memuat teks publik, rating,
genre opsional, nama tampilan, UID pemilik, dan metadata tempat yang aman
dibagikan. SQLite menyimpan catatan pribadi, detail tontonan, poster, serta
profil dan lokasi pribadi. `UlasanController` mengalirkan koleksi `ulasan`
ke `StreamBuilder`. Ulasan publik lama yang berdiri sendiri tetap dapat
diedit atau dihapus oleh pemiliknya. Firestore memeriksa UID untuk perubahan
dan penghapusan.

Aktifkan **Authentication → Sign-in method → Anonymous** di Firebase Console.
Publikasikan aturan koleksi dari [firestore.rules](firestore.rules) di
Firestore Database → Rules sebelum merilis klien yang mengirim genre.
Pertahankan aturan untuk koleksi lain dan pastikan tidak
ada aturan umum yang memberikan akses tulis ke koleksi `ulasan`.
Hak edit mengikuti UID anonim, sehingga menghapus data aplikasi dapat
menghilangkan akses edit ke ulasan lama. Untuk uji dua pengguna, jalankan
instalasi terpisah tanpa menyalin data akun dari perangkat pertama.

Untuk menguji secara lokal di emulator Android, jalankan
`firebase emulators:start --only "auth,firestore" --project <ID_PROYEK>`
dengan ID proyek dari konfigurasi Android. Dari terminal kedua jalankan
`flutter run --dart-define=FIRESTORE_EMULATOR=true` dalam mode debug.

## Soal 4 — Lokasi Menonton

| Daftar lokasi pada versi awal | Marker lokasi tersimpan |
| --- | --- |
| <img src="docs/screenshots/lokasi-menonton.png" width="240" alt="Dua lokasi untuk BulanBaru"> | <img src="docs/screenshots/peta-menonton.png" width="240" alt="Dua marker di Bandung"> |

Di **Beranda → Lokasi Menonton**, tambah, lihat, edit, atau hapus tempat
tersimpan. Pada form review, pilih **Tanpa Lokasi**, **Di Rumah**, **Bioskop**,
atau **Tempat Lain**. Pilihan selain **Tanpa Lokasi** dapat memakai lokasi
lama dari film, tempat tersimpan, atau titik baru dari **Pilih lokasi menonton**.
Setelah memilih titik, formulir muncul kembali dengan draf dan pilihan tempat.
Ketuk peta, cari nama tempat dengan tombol pencarian pada papan ketik, atau
gunakan **Bioskop Terdekat** untuk radius 5 km.
GPS hanya diminta untuk pencarian terdekat. Jika izin ditolak, gunakan peta
atau pencarian. Saat pencarian alamat gagal, isi alamat secara manual.

Peta menampilkan marker tersimpan. SQLite versi 3 menyalin lokasi film lama
ke daftar tempat yang dapat dipakai kembali. Film menyimpan salinan lokasi
yang dipilih, sehingga perubahan daftar tempat tidak mengubah lokasi pada
film yang sudah disimpan. SQLite versi 5 menambahkan satu pilihan tempat
per review. Detail film tetap menampilkan seluruh lokasi yang pernah ditautkan.

**Privasi.** Pada ulasan publik, **Di Rumah** dan **Tempat Lain** hanya
menampilkan label. **Tanpa Lokasi** menyembunyikan keterangan tempat.
**Bioskop** dapat membagikan referensi bioskop yang dikenali OpenStreetMap.
Koordinat dan alamat yang dimasukkan pengguna disimpan di perangkat.
Saat memakai peta, layanan eksternal menerima permintaan ubin, pencarian
atau koordinat untuk mencari alamat dan bioskop. Gunakan data fiktif dan
hindari memasukkan alamat pribadi. Firestore hanya menyimpan referensi OSM
untuk bioskop publik. Nama dan alamat publik bioskop ditampilkan melalui peta.
Data peta © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
Pencarian alamat memakai Nominatim dan data bioskop memakai Overpass.

## Teknologi

| Teknologi                         | Penggunaan                                   |
| --------------------------------- | -------------------------------------------- |
| Flutter 3.47.4 dan Dart 3.13.3    | Antarmuka dan logika aplikasi                |
| GetX (`get`)                      | State reaktif, navigasi, dan notifikasi      |
| `camera`                          | Pratinjau kamera dan pengambilan foto poster |
| `flutter_test` dan GitHub Actions | Pengujian dan analisis kode                  |

## Cara Menjalankan

1. Siapkan Flutter 3.47.4 dan Android SDK. Jalankan emulator atau hubungkan ponsel Android dengan USB debugging aktif. Aplikasi memerlukan Android API 24 atau lebih baru.
2. Letakkan `google-services.json` dari aplikasi Android Firebase dengan ID
   `com.example.my_movie_list` di `android/app/`. Berkas ini diabaikan Git.
3. Dari folder utama proyek, jalankan:

   ```sh
   flutter pub get
   flutter devices
   flutter run
   ```

4. Izinkan akses kamera saat pertama kali membuka fitur foto poster.

Untuk memeriksa kode dan menjalankan pengujian:

```sh
flutter analyze
flutter test
```

## Kredit Tutorial
