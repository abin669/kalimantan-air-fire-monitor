import 'package:flutter/material.dart';
import '../services/notification_service.dart';

/// Halaman pengaturan notifikasi peringatan kualitas udara.
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  final NotificationService _layanan = NotificationService.instance;
  bool? _izin;

  static const Map<int, String> _pilihanBatas = {
    51: 'Sedang (AQI 51+)',
    101: 'Tidak Sehat bagi Kelompok Sensitif (AQI 101+)',
    151: 'Tidak Sehat (AQI 151+)',
    201: 'Sangat Tidak Sehat (AQI 201+)',
  };

  @override
  void initState() {
    super.initState();
    _muatIzin();
  }

  Future<void> _muatIzin() async {
    final izin = await _layanan.izinDiberikan();
    if (!mounted) return;
    setState(() => _izin = izin);
  }

  Future<void> _mintaIzin() async {
    await _layanan.mintaIzin();
    await _muatIzin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Pengaturan Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              title: const Text(
                'Peringatan kualitas udara',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                  'Kirim notifikasi saat AQI melewati batas yang dipilih.'),
              value: _layanan.aktif,
              onChanged: (nilai) async {
                setState(() => _layanan.aktif = nilai);
                if (nilai) await _mintaIzin();
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Batas peringatan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<int>(
                    value: _layanan.batasAqi,
                    isExpanded: true,
                    items: [
                      for (final e in _pilihanBatas.entries)
                        DropdownMenuItem<int>(
                          value: e.key,
                          child: Text(e.value),
                        ),
                    ],
                    onChanged: (nilai) {
                      if (nilai == null) return;
                      setState(() => _layanan.batasAqi = nilai);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(
                _izin == true
                    ? Icons.notifications_active
                    : Icons.notifications_off,
                color: _izin == true
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFFC62828),
              ),
              title: const Text('Izin notifikasi'),
              subtitle: Text(_izin == null
                  ? 'Memeriksa...'
                  : (_izin! ? 'Diberikan' : 'Belum diberikan')),
              trailing: _izin == false
                  ? TextButton(
                      onPressed: _mintaIzin,
                      child: const Text('Minta izin'),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await _layanan.kirimUji();
              },
              icon: const Icon(Icons.send),
              label: const Text('Kirim notifikasi uji'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A237E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Notifikasi diperiksa setiap data kualitas udara dimuat '
            '(saat aplikasi dibuka, tombol refresh, atau ganti lokasi). '
            'Pemeriksaan di latar belakang belum didukung.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
