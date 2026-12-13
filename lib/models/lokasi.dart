import 'dart:math' as math;
import 'wildfire_event.dart';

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

  static double _rad(double derajat) => derajat * math.pi / 180;

  /// Jarak (km) dari lokasi ini ke titik lat/lon (rumus Haversine).
  double jarakKm(double lat, double lon) {
    const radiusBumi = 6371.0;
    final dLat = _rad(lat - latitude);
    final dLon = _rad(lon - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(latitude)) *
            math.cos(_rad(lat)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * radiusBumi * math.asin(math.sqrt(a));
  }

  /// Jarak (km) ke kejadian kebakaran; null jika koordinatnya tidak ada.
  double? jarakKeEvent(WildfireEvent event) {
    final lat = event.latitude;
    final lon = event.longitude;
    if (lat == null || lon == null) return null;
    return jarakKm(lat, lon);
  }

  /// Urutkan kejadian dari yang terdekat; yang tanpa koordinat di paling akhir.
  List<WildfireEvent> urutkanTerdekat(List<WildfireEvent> events) {
    final denganKoordinat = events.where((e) => jarakKeEvent(e) != null).toList()
      ..sort((a, b) => jarakKeEvent(a)!.compareTo(jarakKeEvent(b)!));
    final tanpaKoordinat = events.where((e) => jarakKeEvent(e) == null);
    return [...denganKoordinat, ...tanpaKoordinat];
  }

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
