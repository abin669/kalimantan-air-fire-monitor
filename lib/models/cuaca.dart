/// Prakiraan cuaca per jam.
class CuacaPerJam {
  final String waktu; // contoh: 2026-12-14T15:00
  final double suhu;
  final int? peluangHujan;
  final int kodeCuaca;

  CuacaPerJam({
    required this.waktu,
    required this.suhu,
    required this.peluangHujan,
    required this.kodeCuaca,
  });

  /// Jam saja, contoh: "15:00".
  String get jam => waktu.length >= 16 ? waktu.substring(11, 16) : waktu;
}

/// Data cuaca saat ini + prakiraan beberapa jam ke depan (Open-Meteo).
class Cuaca {
  final double suhu;
  final double terasaSeperti;
  final int kelembapan;
  final double curahHujan;
  final double kecepatanAngin;
  final double arahAngin;
  final int kodeCuaca;
  final String waktu;
  final String zonaWaktu;
  final List<CuacaPerJam> perJam;

  Cuaca({
    required this.suhu,
    required this.terasaSeperti,
    required this.kelembapan,
    required this.curahHujan,
    required this.kecepatanAngin,
    required this.arahAngin,
    required this.kodeCuaca,
    required this.waktu,
    required this.zonaWaktu,
    required this.perJam,
  });

  factory Cuaca.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;

    // Prakiraan per jam (boleh kosong).
    final hourly = json['hourly'] as Map<String, dynamic>?;
    final waktuList = (hourly?['time'] as List<dynamic>?) ?? <dynamic>[];
    final suhuList =
        (hourly?['temperature_2m'] as List<dynamic>?) ?? <dynamic>[];
    final peluangList =
        (hourly?['precipitation_probability'] as List<dynamic>?) ??
            <dynamic>[];
    final kodeList = (hourly?['weather_code'] as List<dynamic>?) ?? <dynamic>[];

    final jumlah =
        waktuList.length < suhuList.length ? waktuList.length : suhuList.length;
    final perJam = <CuacaPerJam>[];
    for (var i = 0; i < jumlah; i++) {
      perJam.add(CuacaPerJam(
        waktu: waktuList[i] as String,
        suhu: (suhuList[i] as num).toDouble(),
        peluangHujan:
            i < peluangList.length ? (peluangList[i] as num?)?.toInt() : null,
        kodeCuaca: i < kodeList.length ? (kodeList[i] as num?)?.toInt() ?? 0 : 0,
      ));
    }

    // Zona waktu dari offset UTC (timezone=auto).
    final offset = (json['utc_offset_seconds'] as num?)?.toInt() ?? 25200;
    final zona = offset == 28800
        ? 'WITA'
        : offset == 32400
            ? 'WIT'
            : 'WIB';

    return Cuaca(
      suhu: (current['temperature_2m'] as num).toDouble(),
      terasaSeperti: (current['apparent_temperature'] as num).toDouble(),
      kelembapan: (current['relative_humidity_2m'] as num).toInt(),
      curahHujan: (current['precipitation'] as num).toDouble(),
      kecepatanAngin: (current['wind_speed_10m'] as num).toDouble(),
      arahAngin: (current['wind_direction_10m'] as num).toDouble(),
      kodeCuaca: (current['weather_code'] as num).toInt(),
      waktu: current['time'] as String,
      zonaWaktu: zona,
      perJam: perJam,
    );
  }

  /// Deskripsi kondisi cuaca dari kode WMO.
  static String kondisiDariKode(int kode) {
    switch (kode) {
      case 0:
        return 'Cerah';
      case 1:
        return 'Cerah berawan';
      case 2:
        return 'Berawan sebagian';
      case 3:
        return 'Mendung';
      case 45:
      case 48:
        return 'Berkabut';
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return 'Gerimis';
      case 61:
        return 'Hujan ringan';
      case 63:
        return 'Hujan sedang';
      case 65:
      case 66:
      case 67:
        return 'Hujan lebat';
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return 'Salju';
      case 80:
        return 'Hujan lokal ringan';
      case 81:
        return 'Hujan lokal sedang';
      case 82:
        return 'Hujan lokal lebat';
      case 95:
        return 'Badai petir';
      case 96:
      case 99:
        return 'Badai petir disertai hujan es';
      default:
        return 'Tidak diketahui';
    }
  }

  String get kondisi => kondisiDariKode(kodeCuaca);

  /// Arah angin dalam bahasa Indonesia, contoh: "Barat Daya".
  String get arahAnginText {
    const arah = [
      'Utara',
      'Timur Laut',
      'Timur',
      'Tenggara',
      'Selatan',
      'Barat Daya',
      'Barat',
      'Barat Laut',
    ];
    final indeks = ((arahAngin + 22.5) / 45).floor() % 8;
    return arah[indeks];
  }
}
