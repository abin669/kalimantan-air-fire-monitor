import 'package:flutter/material.dart';
import '../models/route_args.dart';

/// Halaman informasi & tips kesehatan.
/// Saran menyesuaikan nilai AQI di lokasi yang dipilih (dikirim lewat
/// arguments Named Route).
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  static const Color _biru = Color(0xFF1A237E);
  static const Color _oranye = Color(0xFFE65100);

  static const List<_Tingkat> _daftar = [
    _Tingkat(0, 50, 'Baik', 0xFF00E400,
        'Kualitas udara baik. Aman untuk beraktivitas di luar ruangan.'),
    _Tingkat(51, 100, 'Sedang', 0xFFFFFF00,
        'Kualitas udara dapat diterima. Orang yang sangat sensitif sebaiknya mengurangi aktivitas berat di luar ruangan.'),
    _Tingkat(101, 150, 'Tidak Sehat bagi Kelompok Sensitif', 0xFFFF7E00,
        'Anak-anak, lansia, serta penderita gangguan pernapasan atau jantung sebaiknya membatasi aktivitas di luar ruangan.'),
    _Tingkat(151, 200, 'Tidak Sehat', 0xFFFF0000,
        'Semua orang mulai dapat merasakan dampaknya. Kurangi aktivitas berat di luar ruangan dan gunakan masker.'),
    _Tingkat(201, 300, 'Sangat Tidak Sehat', 0xFF8F3F97,
        'Hindari aktivitas di luar ruangan. Tetap di dalam ruangan dengan jendela tertutup dan gunakan masker bila harus keluar.'),
    _Tingkat(301, 9999, 'Berbahaya', 0xFF7E0023,
        'Kondisi darurat kesehatan. Tetap di dalam ruangan dan ikuti arahan pemerintah daerah.'),
  ];

  static const List<String> _tipsKebakaran = [
    'Gunakan masker (misalnya N95/KN95) saat asap tebal.',
    'Tutup pintu dan jendela saat udara berasap.',
    'Pantau informasi resmi dari BMKG dan BPBD setempat.',
    'Jangan membakar lahan atau sampah di area terbuka.',
    'Laporkan titik api ke BPBD atau pihak berwenang setempat.',
  ];

  _Tingkat _tingkatUntuk(int aqi) {
    return _daftar.firstWhere(
      (t) => aqi >= t.min && aqi <= t.max,
      orElse: () => _daftar.last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final InfoArgs? data = args is InfoArgs ? args : null;
    final _Tingkat? sekarang =
        data == null ? null : _tingkatUntuk(data.airQuality.usAqi);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Informasi & Tips',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: _biru,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (data != null && sekarang != null) ...[
            _judulBagian(Icons.health_and_safety, 'Kondisi Saat Ini'),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _titikWarna(sekarang.warna),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${sekarang.nama} • AQI ${data.airQuality.usAqi}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${data.lokasi.nama}, ${data.lokasi.provinsi}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Text(sekarang.saran),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          _judulBagian(Icons.format_list_bulleted, 'Kategori US AQI'),
          for (final t in _daftar)
            Card(
              elevation: t == sekarang ? 4 : 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: t == sekarang
                    ? const BorderSide(color: _oranye, width: 2)
                    : BorderSide.none,
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titikWarna(t.warna),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${t.nama} (${t.max >= 9999 ? '${t.min}+' : '${t.min}-${t.max}'})',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(t.saran, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          _judulBagian(Icons.local_fire_department, 'Tips Saat Asap Kebakaran'),
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final tip in _tipsKebakaran)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline,
                              size: 18, color: Color(0xFF2E7D32)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(tip)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Kategori mengikuti standar US EPA. Informasi ini bersifat umum dan bukan pengganti saran tenaga kesehatan.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _judulBagian(IconData icon, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: _oranye, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _biru,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _titikWarna(int warna) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: Color(warna),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black26),
      ),
    );
  }
}

class _Tingkat {
  final int min;
  final int max;
  final String nama;
  final int warna;
  final String saran;

  const _Tingkat(this.min, this.max, this.nama, this.warna, this.saran);
}
