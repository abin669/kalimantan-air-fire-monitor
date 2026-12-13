import 'package:flutter/material.dart';
import '../models/lokasi.dart';
import '../models/route_args.dart';
import '../models/wildfire_event.dart';
import '../utils/format.dart';

/// Halaman statistik kebakaran hutan.
/// Data dan lokasi diterima dari HomeScreen lewat arguments Named Route,
/// jadi tidak perlu memanggil API lagi.
class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  static const Color _biru = Color(0xFF1A237E);
  static const Color _oranye = Color(0xFFE65100);
  static const double _radiusKm = 300;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final StatistikArgs? data = args is StatistikArgs ? args : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Statistik Kebakaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: _biru,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: (data == null || data.wildfires.isEmpty)
          ? const Center(child: Text('Tidak ada data untuk dihitung.'))
          : _buildBody(data.wildfires, data.lokasi),
    );
  }

  Widget _buildBody(List<WildfireEvent> wildfires, Lokasi lokasi) {
    // ---- Hitung statistik ----
    final total = wildfires.length;
    final aktif = wildfires.where((e) => !e.isClosed).length;
    final selesai = total - aktif;

    // Kejadian di sekitar lokasi terpilih
    final terdekat = lokasi
        .urutkanTerdekat(wildfires)
        .where((e) => lokasi.jarakKeEvent(e) != null)
        .take(3)
        .toList();
    final dalamRadius = wildfires.where((e) {
      final jarak = lokasi.jarakKeEvent(e);
      return jarak != null && jarak <= _radiusKm;
    }).length;

    // Luas area: hanya yang punya nilai, dengan satuan yang sama
    final denganLuas = wildfires.where((e) => e.magnitudeValue != null).toList();
    final String? unit =
        denganLuas.isEmpty ? null : denganLuas.first.magnitudeUnit;
    final luasSatuUnit =
        denganLuas.where((e) => e.magnitudeUnit == unit).toList();
    final totalLuas =
        luasSatuUnit.fold<double>(0, (sum, e) => sum + e.magnitudeValue!);
    final rataLuas =
        luasSatuUnit.isEmpty ? 0.0 : totalLuas / luasSatuUnit.length;
    final terbesar = luasSatuUnit.isEmpty
        ? null
        : luasSatuUnit.reduce(
            (a, b) => a.magnitudeValue! >= b.magnitudeValue! ? a : b);

    // Kejadian terbaru & jumlah per tahun
    final denganTanggal = wildfires.where((e) => e.date != null).toList();
    final terbaru = denganTanggal.isEmpty
        ? null
        : denganTanggal
            .reduce((a, b) => a.date!.isAfter(b.date!) ? a : b);
    final perTahun = <int, int>{};
    for (final e in denganTanggal) {
      final tahun = e.date!.year;
      perTahun[tahun] = (perTahun[tahun] ?? 0) + 1;
    }
    final tahunUrut = perTahun.keys.toList()..sort((a, b) => b.compareTo(a));
    final maksPerTahun = perTahun.values.fold<int>(0, (a, b) => a > b ? a : b);

    final satuan = (unit == null || unit.isEmpty) ? '' : ' $unit';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _judulBagian(Icons.near_me, 'Sekitar ${lokasi.nama}'),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _barisInfo('Dalam radius ${_radiusKm.round()} km',
                    '$dalamRadius kejadian'),
                if (terdekat.isNotEmpty)
                  _barisInfo('Kejadian terdekat',
                      '${lokasi.jarakKeEvent(terdekat.first)!.round()} km'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < terdekat.length; i++)
          _kartuSorotan(
            Icons.place,
            'Terdekat ke-${i + 1}',
            terdekat[i].title,
            '${lokasi.jarakKeEvent(terdekat[i])!.round()} km • '
            '${terdekat[i].formattedDate} • '
            '${terdekat[i].isClosed ? 'Selesai' : 'Aktif'}',
          ),
        const SizedBox(height: 14),
        _judulBagian(Icons.insights, 'Ringkasan Kejadian (Kalimantan)'),
        Row(
          children: [
            Expanded(child: _kotakStat('Total', '$total', _biru)),
            const SizedBox(width: 10),
            Expanded(
                child: _kotakStat('Aktif', '$aktif', const Color(0xFFC62828))),
            const SizedBox(width: 10),
            Expanded(
                child:
                    _kotakStat('Selesai', '$selesai', const Color(0xFF2E7D32))),
          ],
        ),
        const SizedBox(height: 24),
        _judulBagian(Icons.area_chart, 'Luas Area Terbakar'),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: luasSatuUnit.isEmpty
                ? const Text('Tidak ada data luas area.')
                : Column(
                    children: [
                      _barisInfo(
                          'Total luas', '${formatAngka(totalLuas)}$satuan'),
                      _barisInfo('Rata-rata per kejadian',
                          '${formatAngka(rataLuas)}$satuan'),
                      _barisInfo('Kejadian dengan data luas',
                          '${luasSatuUnit.length} dari $total'),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 24),
        _judulBagian(Icons.flag, 'Sorotan'),
        if (terbesar != null)
          _kartuSorotan(
            Icons.local_fire_department,
            'Kejadian terluas',
            terbesar.title,
            '${formatAngka(terbesar.magnitudeValue!)}$satuan • ${terbesar.formattedDate}',
          ),
        if (terbaru != null)
          _kartuSorotan(
            Icons.schedule,
            'Kejadian terbaru',
            terbaru.title,
            '${terbaru.formattedDate} • ${terbaru.isClosed ? 'Selesai' : 'Aktif'}',
          ),
        if (tahunUrut.isNotEmpty) ...[
          const SizedBox(height: 24),
          _judulBagian(Icons.bar_chart, 'Jumlah Kejadian per Tahun'),
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final tahun in tahunUrut)
                    _barisTahun(tahun, perTahun[tahun]!, maksPerTahun),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'Statistik dihitung dari data NASA EONET yang dimuat di halaman utama.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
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

  Widget _kotakStat(String label, String nilai, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: warna)),
        ],
      ),
    );
  }

  Widget _barisInfo(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text(
            nilai,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _kartuSorotan(
      IconData icon, String label, String judul, String detail) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _oranye),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    judul,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(detail, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barisTahun(int tahun, int jumlah, int maks) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text('$tahun',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: maks == 0 ? 0 : jumlah / maks,
                minHeight: 14,
                backgroundColor: const Color(0xFFFFF3E0),
                color: _oranye,
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 28,
            child: Text('$jumlah', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
