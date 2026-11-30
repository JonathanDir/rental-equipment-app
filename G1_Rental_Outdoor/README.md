# Rimba Rental — Gate G1

Aplikasi Flutter untuk melihat dan menyewakan perlengkapan kegiatan outdoor. Halaman katalog menampilkan foto alat, pencarian, kategori, harga per malam, dan status ketersediaan. Pengguna dapat membuka detail, mencatat penyewaan, serta menambahkan alat baru. Data perlengkapan dan status penyewaan disimpan di memori selama aplikasi berjalan.

## Alur utama

1. Pilih alat yang berstatus **Tersedia** dari daftar.
2. Buka detail untuk memeriksa kategori, deskripsi, harga, dan ketersediaan.
3. Pilih **Sewa alat ini**, isi nama penyewa dan lama sewa, lalu konfirmasi.
4. Aplikasi menghitung total, mengubah status alat menjadi **Disewa**, dan memperbarui daftar.

Form tambah alat tetap tersedia dari tombol **+** di daftar. Nama dan harga wajib diisi; harga harus angka positif. Data baru langsung dapat dibuka di detail.

## Tampilan adaptif

- Lebar di bawah 600 dp: katalog satu kolom dan detail dibuka dengan navigasi.
- Lebar 600–1023 dp: katalog berbentuk grid dua kolom.
- Lebar 1024 dp ke atas: katalog berbentuk grid tiga kolom, menjadi empat kolom pada layar sangat lebar.
- Form dan detail dibatasi lebar maksimumnya, dapat digulir, dan menggunakan SafeArea.

Layout dipilih memakai `LayoutBuilder` berdasarkan lebar ruang yang tersedia. `EquipmentRepository` memegang data di luar widget; `EquipmentCard` dipakai ulang untuk semua item katalog. `setState` memperbarui hasil pencarian, filter, dan daftar saat data berubah. Foto produk tersimpan lokal di `assets/images`, sehingga halaman katalog tidak memerlukan koneksi internet.

## Menjalankan

```powershell
flutter pub get
flutter analyze
flutter run -d chrome
```

Untuk emulator Android, jalankan `flutter devices`, lalu gunakan ID perangkat yang ditampilkan, misalnya `flutter run -d emulator-5554`.

Jika build gagal karena ruang di drive C: hampir habis, arahkan file sementara ke drive F: sebelum menjalankan Chrome:

```powershell
$env:TEMP = "F:\SEMESTER 7\PPB\P2_RENTAL_OUTDOOR\G1_Rental_Outdoor\.flutter_temp"
$env:TMP = $env:TEMP
flutter run -d chrome
```

## Catatan verifikasi G1

**Sudah diperiksa:** `flutter analyze` bersih; `flutter run -d chrome` berhasil membuka aplikasi dan tersambung ke debug service. Build Chrome memakai folder sementara di drive F: karena drive C: hampir penuh.

**Perlu diperiksa manual sebelum pengumpulan:** jalankan alur sewa tiga kali, coba masukan kosong dan tidak valid, lalu periksa ponsel potret, ponsel landscape, tablet/jendela lebar, dan skala teks 150%. Saya belum menandai pemeriksaan ukuran layar tersebut sebagai lulus karena perlu dilihat langsung pada emulator atau Chrome responsive mode.

## Bug dan cara menemukannya

Pada versi P03, kartu daftar pernah membaca `available` dan `dailyPrice`, sedangkan model mendefinisikan `isAvailable` dan `dailyRate`. Perbandingan deklarasi model dengan properti yang dipakai kartu menunjukkan ketidakcocokan itu. Nama field disamakan dengan model; formatter harga kemudian disesuaikan untuk menerima `double`.

## Sumber foto contoh

Daftar sumber dan catatan penggunaan foto ada di [`assets/images/SOURCES.md`](assets/images/SOURCES.md). Foto tersebut hanya untuk data contoh tugas; gunakan foto yang Anda miliki atau yang mendapat izin jika aplikasi dipakai secara komersial.
