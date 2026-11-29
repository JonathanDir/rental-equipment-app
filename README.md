# Study Tracker — P06

Study Tracker membantu mencatat tugas belajar. Layar utama menampilkan daftar tugas, kategori, prioritas, status selesai, dan progres. Tombol **Tambah tugas** membuka form berisi judul, catatan, kategori, pilihan prioritas, dan pemilihan tenggat. Judul wajib diisi dan minimal tiga karakter. Setelah disimpan, tugas baru kembali ke layar utama. Data contoh dan tugas baru hanya disimpan selama aplikasi berjalan.

Form memakai `Form`, validator, `TextEditingController`, dan `FocusNode`. Widget `RichText` digunakan pada judul form untuk menampilkan dua gaya teks. Catatan tugas sendiri disimpan sebagai teks biasa, sesuai model starter dan materi tutorial. Kartu tugas adalah custom widget reusable; aksi perubahan dan penghapusan dikelola oleh layar utama. Progress bar dan judul tugas memakai animasi Flutter, dan kartu dapat dihapus lewat tombol atau swipe dengan konfirmasi.

## Menjalankan di VS Code

1. Ekstrak ZIP starter, lalu buka folder `p06-custom-widgets` di VS Code (**File → Open Folder**).
2. Buka terminal VS Code (**Terminal → New Terminal**). Pastikan terminal berada di folder yang berisi `pubspec.yaml`.
3. Jika folder `android` belum ada, jalankan sekali:

   ```powershell
   flutter create --platforms=android,web .
   ```

4. Unduh kebutuhan project:

   ```powershell
   flutter pub get
   ```

5. Periksa kode:

   ```powershell
   flutter analyze
   ```

6. Jalankan pada perangkat/emulator Android yang terdeteksi:

   ```powershell
   flutter devices
   flutter run -d emulator-5554
   ```

   Ganti `emulator-5554` dengan ID Android yang tampil dari `flutter devices`. Jika memakai Chrome, jalankan `flutter run -d chrome`.

## Pemeriksaan fitur

- Tekan **Tambah tugas**, coba simpan judul kosong, lalu isi judul yang valid.
- Isi catatan/kategori, pilih prioritas dan (opsional) tanggal, lalu simpan.
- Pastikan tugas baru muncul di daftar dan tombol kembali bekerja.
- Tandai tugas selesai untuk melihat animasi dan perubahan progres.
- Gunakan ikon hapus atau geser kartu ke kiri; batalkan atau konfirmasi dialog.

## Pengumpulan

Ambil screenshot aplikasi di emulator/ponsel, khususnya layar **Tambah Tugas**. Jalankan `flutter clean`, lalu ZIP folder `p06-custom-widgets` tanpa folder `build` dan `.dart_tool`. Jika ZIP lebih dari 5 MB, unggah repository Git dan kumpulkan URL-nya.
