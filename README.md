# 🧢 Aplikasi UMKM Blangkis (Blangkis App)

**Blangkis App** adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu UMKM memasarkan produk Blangkon. Aplikasi ini memiliki fitur katalog produk, manajemen penjualan sederhana, serta layanan pelanggan yang terintegrasi.

## 📱 Fitur Utama

Aplikasi ini memiliki beberapa fitur unggulan untuk memudahkan pengguna dan penjual:

* **Katalog Produk**: Menampilkan daftar produk (Blangkon Jawa, Jogja, Solo) dalam tampilan Grid yang rapi.
* **Detail Produk**: Informasi lengkap mengenai produk yang dipilih.
* **Simulasi Penjualan (Kasir Sederhana)**:
    * Klik gambar produk untuk menambahkan ke total penjualan.
    * Penghitungan otomatis "Total Penjualan".
    * Formulir Pembayaran untuk memproses transaksi.
* **Menu Layanan Pelanggan**:
    * 📞 **Call Center**: Menghubungi layanan pelanggan via telepon.
    * 📩 **SMS Center**: Mengirim pesan ke layanan pelanggan.
    * 📍 **Lokasi/Maps**: Melihat lokasi toko fisik.
* **Manajemen Akun**:
    * Login & Register.
    * Update Username & Password.
    * Logout.

## 🛠️ Teknologi yang Digunakan

* **Framework**: [Flutter](https://flutter.dev/) (SDK ^3.9.2)
* **Bahasa**: Dart
* **State Management**: `setState` (Native)
* **Penyimpanan Lokal**: `shared_preferences` (Untuk sesi login/data sederhana)
* **Fitur Eksternal**: `url_launcher` (Untuk fitur Call, SMS, dan Maps)

## 🚀 Cara Menjalankan Aplikasi

Pastikan kamu sudah menginstal Flutter SDK di komputer kamu.

1.  **Clone atau Download** repository ini.
2.  Buka terminal di dalam folder project.
3.  **Install Dependensi**:
    ```bash
    flutter pub get
    ```
4.  **Jalankan Aplikasi** (pastikan emulator atau device sudah tersambung):
    ```bash
    flutter run
    ```

## 📦 Dependensi Paket (`pubspec.yaml`)

Aplikasi ini menggunakan paket berikut:

* `cupertino_icons`: ^1.0.8
* `url_launcher`: ^6.1.10 (Untuk membuka dialer, sms, dan maps)
* `shared_preferences`: ^2.2.2 (Untuk menyimpan data lokal)
* `flutter_launcher_icons`: ^0.13.1 (Dev dependency untuk ikon aplikasi)

## 🖼️ Aset Gambar

Pastikan gambar-gambar berikut ada di folder `assets/` agar aplikasi berjalan lancar:
* `logo_blangkis.png`
* `blangkon_jawa.png`, `blangkon_jawa2.png`
* `blangkon_jogja.png`, `blangkon_jogja2.png`
* `blangkon_solo.png`, `blangkon_solo2.png`

---
**Dibuat oleh:** [Gani]