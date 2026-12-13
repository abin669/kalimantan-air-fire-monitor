import 'package:flutter/material.dart';
import '../models/lokasi.dart';

/// Halaman untuk memilih lokasi. Lokasi terpilih dikembalikan ke
/// halaman sebelumnya lewat Navigator.pop.
class LokasiScreen extends StatelessWidget {
  const LokasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Lokasi? terpilih = args is Lokasi ? args : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Pilih Lokasi',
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
          const Text(
            'Data kualitas udara akan mengikuti lokasi yang dipilih.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 12),
          for (final kota in Lokasi.daftarKota)
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(
                  Icons.location_on,
                  color: kota.nama == terpilih?.nama
                      ? const Color(0xFFE65100)
                      : Colors.grey,
                ),
                title: Text(
                  kota.nama,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${kota.provinsi} • ${kota.latitude.toStringAsFixed(2)}, '
                  '${kota.longitude.toStringAsFixed(2)}',
                ),
                trailing: kota.nama == terpilih?.nama
                    ? const Icon(Icons.check_circle, color: Color(0xFF2E7D32))
                    : null,
                onTap: () => Navigator.pop(context, kota),
              ),
            ),
        ],
      ),
    );
  }
}
