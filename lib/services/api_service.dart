import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/air_quality.dart';
import '../models/cuaca.dart';
import '../models/home_data.dart';
import '../models/lokasi.dart';
import '../models/wildfire_event.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // Open-Meteo Air Quality API: koordinat mengikuti lokasi yang dipilih
  String _airQualityUrl(Lokasi lokasi) =>
      'https://air-quality-api.open-meteo.com/v1/air-quality'
      '?latitude=${lokasi.latitude}&longitude=${lokasi.longitude}'
      '&current=pm2_5,pm10,us_aqi';

  // NASA EONET Wildfire Events (bbox Kalimantan)
  static const String _wildfireUrl =
      'https://eonet.gsfc.nasa.gov/api/v3/events'
      '?category=wildfires'
      '&bbox=108,5,119,-4.5'
      '&status=all'
      '&limit=50';

  static const Duration _timeout = Duration(seconds: 15);

  Future<http.Response> _get(String url) async {
    try {
      return await http.get(Uri.parse(url)).timeout(_timeout);
    } on TimeoutException {
      throw ApiException(
          'Permintaan melebihi batas waktu. Periksa koneksi internet Anda.');
    } catch (_) {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    }
  }

  Future<AirQuality> fetchAirQuality(Lokasi lokasi) async {
    final response = await _get(_airQualityUrl(lokasi));

    if (response.statusCode != 200) {
      throw ApiException(
          'Gagal mengambil data kualitas udara (kode ${response.statusCode}).');
    }

    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return AirQuality.fromJson(data);
    } catch (_) {
      throw ApiException('Data kualitas udara tidak dapat diproses.');
    }
  }

  Future<List<WildfireEvent>> fetchWildfires() async {
    final response = await _get(_wildfireUrl);

    if (response.statusCode != 200) {
      throw ApiException(
          'Gagal mengambil data kebakaran hutan (kode ${response.statusCode}).');
    }

    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final events = data['events'] as List<dynamic>? ?? [];
      return events
          .map((e) => WildfireEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw ApiException('Data kebakaran hutan tidak dapat diproses.');
    }
  }

  // Open-Meteo Forecast API: cuaca saat ini + prakiraan 12 jam ke depan
  String _cuacaUrl(Lokasi lokasi) =>
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${lokasi.latitude}&longitude=${lokasi.longitude}'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
      'precipitation,weather_code,wind_speed_10m,wind_direction_10m'
      '&hourly=temperature_2m,precipitation_probability,weather_code'
      '&forecast_hours=12&timezone=auto';

  Future<Cuaca> fetchCuaca(Lokasi lokasi) async {
    final response = await _get(_cuacaUrl(lokasi));

    if (response.statusCode != 200) {
      throw ApiException(
          'Gagal mengambil data cuaca (kode ${response.statusCode}).');
    }

    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Cuaca.fromJson(data);
    } catch (_) {
      throw ApiException('Data cuaca tidak dapat diproses.');
    }
  }

  /// Mengambil kedua data sekaligus (paralel).
  Future<HomeData> fetchHomeData(Lokasi lokasi) async {
    final results =
        await Future.wait([fetchAirQuality(lokasi), fetchWildfires()]);
    return HomeData(
      airQuality: results[0] as AirQuality,
      wildfires: results[1] as List<WildfireEvent>,
    );
  }
}