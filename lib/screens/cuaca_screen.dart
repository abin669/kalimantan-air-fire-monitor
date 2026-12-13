import 'package:flutter/material.dart';
import '../models/cuaca.dart';
import '../models/lokasi.dart';
import '../services/api_service.dart';

/// Halaman detail cuaca. Lokasi diterima dari HomeScreen lewat arguments
/// Named Route, lalu data cuaca diambil dari API (FutureBuilder).
class CuacaScreen extends StatelessWidget {
  const CuacaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Lokasi lokasi = args is Lokasi ? args : Lokasi.daftarKota.first;
    return _CuacaView(lokasi: lokasi);
  }
}

class _CuacaView extends StatefulWidget {
  final Lokasi lokasi;
  const _CuacaView({required this.lokasi});

  @override
  State<_CuacaView> createState() => _CuacaViewState();
}

class _CuacaViewState extends State<_CuacaView> {
  static const Color _biru = Color(0xFF1A237E);
  static const Color _oranye = Color(0xFFE65100);

  final ApiService _apiService = ApiService();
  late Future<Cuaca> _future;

  @override
  void initState() {
    super.initState();
    _future = _apiService.fetchCuaca(widget.lokasi);
  }

  void _muatUlang() {
    setState(() {
      _future = _apiService.fetchCuaca(widget.lokasi);
    });
  }

  IconData _ikon(int kode) {
    if (kode == 0 || kode == 1) return Icons.wb_sunny;
    if (kode == 2) return Icons.cloud_queue;
    if (kode == 3) return Icons.cloud;
    if (kode == 45 || kode == 48) return Icons.blur_on;
    if (kode >= 51 && kode <= 57) return Icons.grain;
    if ((kode >= 61 && kode <= 67) || (kode >= 80 && kode <= 82)) {
      return Icons.water_drop;
    }
    if ((kode >= 71 && kode <= 77) || kode == 85 || kode == 86) {
      return Icons.ac_unit;
    }
    if (kode >= 95) return Icons.flash_on;
    return Icons.cloud;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Detail Cuaca',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: _biru,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _muatUlang,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: FutureBuilder<Cuaca>(
        future: _future,
        builder: (context, snapshot) {
          // 1. Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat data cuaca...'),
                ],
              ),
            );
          }
          // 2. Error
          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }
          if (!snapshot.hasData) {
            return _buildError('Data tidak tersedia.');
          }
          // 3. Success
          return _buildIsi(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildError(String pesan) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Terjadi kesalahan',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _muatUlang,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIsi(Cuaca c) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Kartu utama
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${widget.lokasi.nama}, ${widget.lokasi.provinsi}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(_ikon(c.kodeCuaca), color: Colors.white, size: 56),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${c.suhu.toStringAsFixed(1)}°C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c.kondisi,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Data: ${c.waktu.replaceFirst('T', ' ')} ${c.zonaWaktu}',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Detail
        Row(
          children: [
            Expanded(
              child: _kotakMetrik(Icons.thermostat, 'Terasa seperti',
                  '${c.terasaSeperti.toStringAsFixed(1)}°C'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _kotakMetrik(
                  Icons.water_drop, 'Kelembapan', '${c.kelembapan}%'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _kotakMetrik(
                Icons.air,
                'Angin (${c.arahAnginText})',
                '${c.kecepatanAngin.toStringAsFixed(1)} km/j',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _kotakMetrik(Icons.umbrella, 'Curah hujan',
                  '${c.curahHujan.toStringAsFixed(1)} mm'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Prakiraan per jam
        const Row(
          children: [
            Icon(Icons.schedule, color: _oranye, size: 22),
            SizedBox(width: 8),
            Text(
              'Prakiraan Beberapa Jam ke Depan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _biru,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (c.perJam.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Prakiraan per jam tidak tersedia.'),
            ),
          )
        else
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: c.perJam.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => _kartuJam(c.perJam[i]),
            ),
          ),
        const SizedBox(height: 16),
        const Text(
          'Sumber data: Open-Meteo. Waktu mengikuti zona waktu lokasi.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _kotakMetrik(IconData icon, String label, String nilai) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: _oranye),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    nilai,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuJam(CuacaPerJam j) {
    return Container(
      width: 76,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(j.jam, style: const TextStyle(fontSize: 12)),
          Icon(_ikon(j.kodeCuaca), color: _oranye),
          Text(
            '${j.suhu.toStringAsFixed(0)}°C',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            j.peluangHujan == null ? '-' : 'Hujan ${j.peluangHujan}%',
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
