import 'air_quality.dart';
import 'lokasi.dart';
import 'wildfire_event.dart';

/// Data yang dikirim ke halaman Statistik lewat Named Route.
class StatistikArgs {
  final List<WildfireEvent> wildfires;
  final Lokasi lokasi;

  const StatistikArgs({required this.wildfires, required this.lokasi});
}

/// Data yang dikirim ke halaman Informasi lewat Named Route.
class InfoArgs {
  final AirQuality airQuality;
  final Lokasi lokasi;

  const InfoArgs({required this.airQuality, required this.lokasi});
}
