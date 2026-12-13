import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/air_quality.dart';
import '../models/lokasi.dart';

/// Pembungkus notifikasi lokal untuk peringatan kualitas udara.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _siap = false;
  String? _terakhirKey;

  /// Pengaturan (disimpan di memori selama aplikasi berjalan).
  bool aktif = true;
  int batasAqi = 101; // notifikasi muncul jika AQI >= batas

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'kualitas_udara',
    'Peringatan Kualitas Udara',
    channelDescription: 'Peringatan saat kualitas udara melewati batas',
    importance: Importance.high,
    priority: Priority.high,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_siap) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings);
      await _android?.requestNotificationsPermission();
      _siap = true;
    } catch (_) {
      // Jika gagal, aplikasi tetap berjalan tanpa notifikasi.
      _siap = false;
    }
  }

  Future<bool> izinDiberikan() async {
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> mintaIzin() async {
    try {
      await _android?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> _tampilkan(String judul, String isi) async {
    if (!_siap) return;
    await _plugin.show(
      1,
      judul,
      isi,
      const NotificationDetails(android: _androidDetails),
    );
  }

  /// Dipanggil setiap data kualitas udara selesai dimuat.
  /// Notifikasi dikirim jika AQI >= batas, dan tidak diulang untuk
  /// lokasi + kategori yang sama.
  Future<void> periksaDanNotifikasi(Lokasi lokasi, AirQuality aq) async {
    try {
      if (!aktif || aq.usAqi < batasAqi) {
        _terakhirKey = null;
        return;
      }
      final key = '${lokasi.nama}-${aq.category}';
      if (key == _terakhirKey) return;
      _terakhirKey = key;
      await _tampilkan(
        'Peringatan udara: ${aq.category}',
        '${lokasi.nama}: US AQI ${aq.usAqi} '
            '(PM2.5 ${aq.pm25.toStringAsFixed(1)} µg/m³). '
            'Kurangi aktivitas di luar ruangan.',
      );
    } catch (_) {}
  }

  /// Notifikasi percobaan dari halaman pengaturan.
  Future<void> kirimUji() async {
    try {
      await _tampilkan(
        'Notifikasi uji',
        'Peringatan kualitas udara berfungsi dengan baik.',
      );
    } catch (_) {}
  }
}
