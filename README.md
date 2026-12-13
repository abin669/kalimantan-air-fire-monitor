# Kalimantan Air & Fire Monitor

Aplikasi Flutter untuk memantau **kualitas udara**, **cuaca**, dan **kejadian kebakaran hutan** di wilayah Kalimantan. Proyek ini adalah pengembangan UAS dari aplikasi UTS mata kuliah Pemrograman Mobile.

## Deskripsi Singkat

Kebakaran hutan dan lahan di Kalimantan sering menimbulkan kabut asap yang menurunkan kualitas udara. Aplikasi ini menampilkan data kualitas udara, kejadian kebakaran hutan, dan kondisi cuaca berdasarkan lokasi yang dipilih pengguna, lengkap dengan informasi kesehatan dan notifikasi peringatan.

## Fitur Utama (dari UTS)

- Menampilkan kualitas udara terkini (US AQI, PM2.5, PM10) dari Open-Meteo Air Quality API.
- Menampilkan daftar kejadian kebakaran hutan dari NASA EONET API.
- Tampilan berwarna sesuai kategori AQI (hijau sampai maroon).
- Tombol refresh, indikator loading, dan penanganan error (`FutureBuilder`).

## Fitur dan Halaman Baru (UAS)

Aplikasi memakai **Named Route** untuk navigasi antarhalaman.

| Halaman | Route | Penjelasan |
|---|---|---|
| Beranda | `/` | Halaman UTS, kini memiliki baris lokasi dan tombol navigasi ke halaman lain. |
| Pilih Lokasi | `/lokasi` | Memilih satu dari 6 kota Kalimantan. Lokasi dikembalikan ke beranda lewat `Navigator.pop`, lalu data kualitas udara dimuat ulang sesuai lokasi. |
| Detail Cuaca | `/cuaca` | Mengambil data dari Open-Meteo Forecast API: suhu, kondisi cuaca, kelembapan, kecepatan dan arah angin, curah hujan, serta prakiraan 12 jam ke depan. Memakai model data dan `FutureBuilder` (loading, success, error). |
| Statistik Kebakaran | `/statistik` | Ringkasan kejadian (total, aktif, selesai), luas area, kejadian terluas dan terbaru, jumlah per tahun, serta kejadian di sekitar lokasi terpilih (radius dan jarak terdekat). |
| Informasi & Tips | `/info` | Saran kesehatan sesuai AQI di lokasi terpilih, daftar kategori US AQI, dan tips saat asap kebakaran. |
| Pengaturan Notifikasi | `/notifikasi` | Mengatur peringatan kualitas udara (aktif/nonaktif dan batas AQI), status izin, dan tombol notifikasi uji. |

Perubahan pada fitur lama:
- Koordinat kualitas udara tidak lagi tetap, tetapi mengikuti lokasi yang dipilih.
- Daftar kebakaran diurutkan dari yang terdekat ke lokasi terpilih dan menampilkan jarak (perkiraan garis lurus).
- Notifikasi peringatan muncul saat data dimuat dan AQI melewati batas yang dipilih.

## Teknologi dan Package

- Flutter dan Dart
- `http`: permintaan HTTP ke API
- `intl`: pendukung format
- `cupertino_icons`: ikon
- `flutter_local_notifications`: notifikasi lokal peringatan kualitas udara

Sumber data (API):
- Open-Meteo Air Quality API: `https://air-quality-api.open-meteo.com/v1/air-quality`
- Open-Meteo Forecast API: `https://api.open-meteo.com/v1/forecast`
- NASA EONET (kategori wildfires): `https://eonet.gsfc.nasa.gov/api/v3/events`

## Struktur Folder `lib`

```
lib/
├── main.dart                  # MaterialApp dan daftar Named Route
├── models/                    # Model data (AirQuality, Cuaca, WildfireEvent, Lokasi, dll.)
├── screens/                   # Halaman aplikasi
├── services/                  # ApiService dan NotificationService
└── utils/                     # Fungsi bantu (format angka)
```

## Langkah Menjalankan Aplikasi

1. Pastikan Flutter SDK sudah terpasang (`flutter doctor`). Proyek ini dikembangkan dengan Flutter 3.38.3 dan JDK 17.
2. Clone repositori ini:
   ```bash
   git clone https://github.com/abin669/kalimantan-air-fire-monitor.git
   cd kalimantan-air-fire-monitor
   ```
3. Unduh dependensi:
   ```bash
   flutter pub get
   ```
4. Sambungkan HP Android atau jalankan emulator, lalu:
   ```bash
   flutter run
   ```
5. Aplikasi membutuhkan koneksi internet. Pada Android 13 ke atas, izinkan notifikasi saat diminta.

## Batasan

- Notifikasi diperiksa saat data dimuat (aplikasi dibuka, refresh, atau ganti lokasi), belum berjalan di latar belakang.
- Pengaturan notifikasi dan lokasi belum tersimpan setelah aplikasi ditutup.
- Pilihan lokasi terbatas pada 6 kota di Kalimantan.

## Pembuat

Dhamar Abinaya F (NIM 240605110186), Teknik Informatika, UIN Maulana Malik Ibrahim Malang. Tugas UAS mata kuliah Pemrograman Mobile.