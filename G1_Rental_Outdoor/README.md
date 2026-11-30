# SABANA OUTDOOR GROUP — Rental Outdoor

Aplikasi Flutter untuk menjelajahi katalog perlengkapan outdoor dan mencatat satu alur penyewaan. Katalog memiliki 36 contoh produk dari enam kategori (masing-masing enam item), pencarian, filter kategori, detail alat, dan harga sewa per malam. Foto katalog contoh memakai gambar representatif per kategori; nama merek/model dan harga adalah data demo, bukan bukti stok resmi.

## Alur penggunaan

1. Cari atau filter alat, lalu buka detail perlengkapan.
2. Pilih tanggal pinjam dan kembali. Lama sewa serta perkiraan biaya dihitung otomatis.
3. Isi nama, nomor WhatsApp, dan alamat; konfirmasi untuk melihat ringkasan data booking.
4. Dari katalog, gunakan **Tambah alat** untuk mengisi nama, kategori, harga, deskripsi, dan memilih foto dari perangkat.

Data penyewaan dan katalog yang ditambahkan hanya hidup di memori. Foto yang dipilih juga hanya dipakai selama sesi aplikasi. Aplikasi ini belum menyimpan data setelah ditutup, memproses pembayaran, mengunggah foto ke server, atau mengunci stok secara permanen.

## Desain dan struktur

Tema menggunakan aksen jingga dari identitas SABANA. Logo PNG dengan latar transparan ada di `assets/images/sabana-logo.png`. Layout katalog berubah menjadi satu, dua, tiga, atau empat kolom mengikuti lebar ruang. `EquipmentRepository` menyimpan data terpisah dari tampilan; kartu produk dan widget foto digunakan ulang untuk setiap item. Form memakai validasi nama, nomor WhatsApp, alamat, harga, dan tanggal.

## Menjalankan

```powershell
flutter pub get
flutter analyze
flutter run -d chrome
```

Pada emulator Android, jalankan `flutter devices` dan gunakan ID yang tampil pada `flutter run -d <id-perangkat>`.

## Pemeriksaan G1

**Sudah diperiksa:** `flutter analyze` bersih dan `flutter run -d chrome` berhasil membuka versi terbaru.

**Coba langsung sebelum rekaman:** lakukan alur sewa tiga kali, coba masukan kosong/tidak valid, lalu lihat tampilan potret, landscape, tablet/jendela lebar, dan skala teks 150%. Pemeriksaan ukuran layar dan penggunaan interaktif itu belum saya tandai lulus; tunjukkan hasil yang benar-benar Anda lihat saat membuat video.

## Catatan bug

> Pada versi awal, kartu katalog membaca properti `available` dan `dailyPrice`, sementara model menggunakan `isAvailable` dan `dailyRate`. Saya menemukan sumber masalah dengan membandingkan field model dengan field yang dibaca kartu, lalu menyamakan nama propertinya. Saya juga menyesuaikan formatter agar menerima harga bertipe `double`.

## Sumber gambar

Daftar sumber foto demo dan catatan penggunaannya ada di [`assets/images/SOURCES.md`](assets/images/SOURCES.md). Foto produk bersifat representatif per kategori, bukan foto terverifikasi dari setiap merek/model contoh.
