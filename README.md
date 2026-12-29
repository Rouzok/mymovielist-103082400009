# MyMovieList

MyMovieList adalah aplikasi Android untuk mencatat film yang sudah ditonton
atau ingin ditonton. Pada versi UTS, Beranda menampilkan statistik dan film
terbaru. Pengguna dapat menambah, mencari, memfilter, membuka, mengubah, dan
menghapus catatan film, mengisi profil, serta mengambil foto dengan kamera
depan atau belakang untuk poster. Versi UAS menambahkan penyimpanan SQLite,
rekomendasi bersama melalui MockAPI, review publik melalui Firestore, dan
pemilihan lokasi menonton melalui OpenStreetMap.

## Identitas

| Nama Lengkap      | NIM          | Kelas    |
| ----------------- | ------------ | -------- |
| Akhmad Alvan Hani | 103082400009 | SE 07-02 |

## Soal 1 — SQLite

| Tambah review | Edit review | Konfirmasi hapus |
| --- | --- | --- |
| <img src="docs/screenshots/tambah-review.png" alt="Form Tambah Review" width="210"> | <img src="docs/screenshots/edit-review.png" alt="Form Edit Review yang terisi" width="210"> | <img src="docs/screenshots/hapus-review.png" alt="Dialog konfirmasi penghapusan review" width="210"> |

[FilmHelper](lib/utils/film_helper.dart) membuka `film.db` dengan `sqflite`
dan membuat tabel `film`. `simpanFilm` menambah atau mengubah review beserta
lokasinya dalam transaksi, `readItem` membaca daftar, dan `deleteItem`
menghapus berdasarkan ID. [FilmController](lib/controllers/film_controller.dart)
memuat catatan dari database saat aplikasi dibuka dan memperbarui daftar
reaktif setelah perubahan. Form tambah dan edit memakai lembar bawah yang sama.
Saat mengedit, isian diambil dari review terpilih. Penghapusan meminta
konfirmasi terlebih dahulu.

## Soal 2 — HTTP dan MockAPI

| Daftar rekomendasi | Form tambah rekomendasi |
| --- | --- |
| <img src="docs/screenshots/rekomendasi-film.png" alt="Daftar rekomendasi yang dimuat dari MockAPI" width="240"> | <img src="docs/screenshots/tambah-rekomendasi.png" alt="Form Tambah Rekomendasi" width="240"> |

Buka **Beranda → Rekomendasi Film → Lihat Semua**.
[HttpController](lib/controllers/http_controller.dart) menggunakan `GET`,
`POST`, `PUT`, dan `DELETE`. Perubahan dan penghapusan memakai ID rekomendasi.
[RekomendasiPage](lib/pages/rekomendasi_page.dart) menampilkan kondisi memuat,
kosong, dan gagal melalui `FutureBuilder`, lalu memuat ulang daftar setelah
perubahan berhasil. Respons di luar 2xx memicu pesan galat dan isian yang gagal
disimpan tetap tersedia.

## Soal 3 — Cloud Firestore

| Feed Semua | Pratinjau publikasi | Detail review pengguna lain |
| --- | --- | --- |
| <img src="docs/screenshots/review-film.png" alt="Feed Review Film pada tab Semua" width="210"> | <img src="docs/screenshots/pratinjau-publik.png" alt="Pratinjau sebelum konfirmasi publikasi" width="210"> | <img src="docs/screenshots/detail-ulasan-publik.png" alt="Detail review pengguna lain dengan poster kosong" width="210"> |

Pilih **Review Film → Tambah Review → Lanjut → Bagikan ke Publik** untuk
membuka pratinjau. [UlasanController](lib/controllers/ulasan_controller.dart)
menerbitkan, memperbarui, dan menarik dokumen koleksi `ulasan` berdasarkan ID.
[FilmListPage](lib/pages/film_list_page.dart) menerima perubahan koleksi secara
langsung melalui `StreamBuilder`. Filter **Semua** menampilkan review publik
dan catatan pribadi, sedangkan **Milik Saya** menampilkan review yang dimiliki
pengguna. Kartu dan detail menyediakan aksi sesuai kepemilikan. Detail review
pengguna lain hanya dapat dibaca dan memakai poster kosong. Pemilik dapat
meninjau perubahan sebelum menerbitkan ulang dan mengonfirmasi sebelum menarik
review dari publik. [Aturan Firestore](firestore.rules) memeriksa UID pemilik
untuk perubahan dan penghapusan.

## Soal 4 — OpenStreetMap

| Memilih titik di peta | Lokasi kembali ke form review |
| --- | --- |
| <img src="docs/screenshots/peta-menonton.png" alt="Titik pilihan dengan alamat dan koordinat di peta" width="240"> | <img src="docs/screenshots/lokasi-pada-review.png" alt="Lokasi terpilih pada form Tambah Review" width="240"> |

1. Buka **Review Film → Tambah Review**, pilih jenis tempat, lalu ketuk
   **Pilih lokasi menonton** untuk membuka daftar **Pilih Lokasi Tersimpan**.
2. Pilih lokasi yang sudah ada atau tekan **Tambah lokasi** untuk membuka
   [peta OpenStreetMap](lib/pages/peta_page.dart). Peta menampilkan marker
   untuk titik yang sudah tersimpan. **Simpan Lokasi** mengembalikan nama,
   alamat, lintang, dan bujur melalui `Navigator.pop`. Titik baru langsung
   tersimpan di SQLite dan tampil sebagai pilihan saat form review terbuka kembali.
3. Simpan review untuk menautkan lokasi tersebut. Satu review memuat paling
   banyak satu lokasi. Jika lokasi diganti melalui **Edit Film**, penyimpanan
   menggantikan tautan lama. Lokasi sebelumnya tetap dapat dipilih dari daftar
   lokasi tersimpan.

Pada **Pratinjau Publik**, aktifkan **Bagikan alamat dan titik peta** untuk
menyimpan lokasi lengkap pada dokumen Firestore. Pembaca review dapat melihat
alamat dan membuka titik yang dibagikan pada peta. Pemilik dapat mematikan
pilihan ini melalui **Perbarui Ulasan Publik**. Pembaruan menghapus lokasi
lengkap dari dokumen publik dan lokasi pribadi tetap tersimpan di SQLite.
Jenis tempat dan referensi OSM bioskop yang tersedia dapat tetap tampil.
Peta menggunakan data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

## Pembagian Penyimpanan

| Penyimpanan | Data dan alasan |
| --- | --- |
| SQLite | Review pribadi, profil, alamat dan koordinat lengkap, serta path foto poster. Data lokal dapat dibaca tanpa internet. Foto berada di berkas cache aplikasi Android. |
| MockAPI | Rekomendasi film bersama yang dapat diakses dari perangkat lain melalui REST API. |
| Cloud Firestore | Salinan review publik, nama tampilan, UID pemilik, dan metadata tempat. Alamat dan koordinat lengkap disimpan jika pemilik memilih untuk membagikannya. Feed diperbarui langsung saat dokumen berubah. |

## Kendala dan Solusi

| Kendala | Solusi |
| --- | --- |
| Publikasi gagal setelah review tersimpan | Catatan di SQLite tetap tersedia. Aplikasi membedakan penolakan oleh Firestore dari gangguan koneksi. **Coba Lagi** memakai ID dokumen yang sama, dan pilihan berbagi tetap tersedia pada pratinjau. |
| Review publik perlu dilindungi dari perubahan pengguna lain | Firebase Authentication menyediakan UID anonim. Aksi pengelolaan dibatasi oleh kepemilikan dan aturan Firestore memeriksa UID saat menulis. |
| Pencarian alamat gagal atau izin GPS ditolak | Pilih titik langsung di peta dan isi alamat secara manual bila pencarian gagal. GPS hanya diperlukan untuk fitur pencarian bioskop terdekat. |

## Cara Menjalankan

1. Siapkan Flutter, Android SDK, dan emulator atau ponsel Android dengan API 24 atau lebih baru.
2. Letakkan `google-services.json` untuk `com.example.my_movie_list` di
   `android/app/`. Aktifkan **Anonymous** pada Firebase Authentication dan
   terapkan [aturan Firestore](firestore.rules) pada proyek Firebase. Gunakan
   versi aturan yang menerima field `lokasiPublik` agar publikasi dengan alamat
   dan koordinat dapat disimpan.
3. Dari folder proyek, jalankan `flutter pub get`, `flutter devices`, lalu
   `flutter run`. Izinkan kamera saat memakai fitur poster.

Jalankan `flutter analyze` dan `flutter test` untuk memeriksa kode.
