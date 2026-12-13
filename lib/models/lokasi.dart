/// Lokasi yang dipakai untuk mengambil data kualitas udara.
class Lokasi {
  final String nama;
  final String provinsi;
  final double latitude;
  final double longitude;

  const Lokasi({
    required this.nama,
    required this.provinsi,
    required this.latitude,
    required this.longitude,
  });

  /// Daftar kota di Kalimantan. Item pertama adalah lokasi bawaan.
  static const List<Lokasi> daftarKota = [
    Lokasi(
        nama: 'Palangka Raya',
        provinsi: 'Kalimantan Tengah',
        latitude: -2.21,
        longitude: 113.92),
    Lokasi(
        nama: 'Pontianak',
        provinsi: 'Kalimantan Barat',
        latitude: -0.03,
        longitude: 109.34),
    Lokasi(
        nama: 'Banjarmasin',
        provinsi: 'Kalimantan Selatan',
        latitude: -3.32,
        longitude: 114.59),
    Lokasi(
        nama: 'Samarinda',
        provinsi: 'Kalimantan Timur',
        latitude: -0.50,
        longitude: 117.15),
    Lokasi(
        nama: 'Balikpapan',
        provinsi: 'Kalimantan Timur',
        latitude: -1.27,
        longitude: 116.83),
    Lokasi(
        nama: 'Tarakan',
        provinsi: 'Kalimantan Utara',
        latitude: 3.33,
        longitude: 117.58),
  ];
}
