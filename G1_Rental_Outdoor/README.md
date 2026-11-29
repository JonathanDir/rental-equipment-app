# Rimba Rental — Gate G1

Aplikasi Flutter untuk melihat dan menyewakan perlengkapan kegiatan outdoor. Pengguna dapat melihat daftar alat, membuka detail, mencatat penyewaan, serta menambahkan alat baru. Data perlengkapan dan status penyewaan disimpan di memori selama aplikasi berjalan.

## Alur utama

1. Pilih alat yang berstatus **Tersedia** dari daftar.
2. Buka detail untuk memeriksa kategori, deskripsi, harga, dan ketersediaan.
3. Pilih **Sewa perlengkapan ini**, isi nama penyewa dan lama sewa, lalu konfirmasi.
4. Aplikasi menghitung total, mengubah status alat menjadi **Disewa**, dan memperbarui daftar.

Form tambah alat tetap tersedia dari tombol **+** di daftar. Nama dan harga wajib diisi; harga harus angka positif. Data baru langsung dapat dibuka di detail.

## Tampilan adaptif

- Lebar di bawah 600 dp: daftar satu kolom dan detail dibuka dengan navigasi.
- Lebar 600–1023 dp: daftar berbentuk grid dua kolom.
- Lebar 1024 dp ke atas: daftar dan detail tampil berdampingan.
- Form dan detail dibatasi lebar maksimumnya, dapat digulir, dan menggunakan SafeArea.

Layout dipilih memakai `LayoutBuilder` berdasarkan lebar ruang yang tersedia. `EquipmentRepository` memegang data di luar widget; `EquipmentCard` dipakai ulang pada daftar, grid, dan panel layar lebar. `setState` hanya memperbarui layar daftar ketika data berubah.

## Menjalankan

```powershell
flutter pub get
flutter analyze
flutter run -d chrome
```

Untuk emulator Android, jalankan `flutter devices`, lalu gunakan ID perangkat yang ditampilkan, misalnya `flutter run -d emulator-5554`.

## Catatan verifikasi G1

`flutter analyze` dan uji buka aplikasi perlu dicatat setelah dijalankan. Sebelum pengumpulan, uji alur sewa tiga kali, masukan kosong dan tidak valid, ponsel potret, ponsel landscape, jendela lebar/tablet, serta skala teks 150%. Jangan menandai pemeriksaan perangkat sebagai lulus sebelum benar-benar dicoba.

## Bug dan cara menemukannya

Pada versi P03, kartu daftar pernah membaca `available` dan `dailyPrice`, sedangkan model mendefinisikan `isAvailable` dan `dailyRate`. Perbandingan deklarasi model dengan properti yang dipakai kartu menunjukkan ketidakcocokan itu. Nama field disamakan dengan model; formatter harga kemudian disesuaikan untuk menerima `double`.
