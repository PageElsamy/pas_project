import 'package:flutter/material.dart';

import 'cari_slot_screen.dart';
import 'login_screen.dart';

class Jadwal {
  const Jadwal(this.kampus, this.tanggal, this.matkul, this.jam, this.ruangan);

  final String kampus, matkul, jam, ruangan;
  final DateTime tanggal;
}

// Data contoh. Nanti diganti data dari Firebase.
final List<Jadwal> dataContoh = [
  Jadwal('Purwakarta', DateTime(2026, 12, 7), 'Pemrograman Mobile',
      '13.00 - 14.40', 'PWK-204'),
  Jadwal('Purwakarta', DateTime(2026, 12, 28), 'Basis Data', '09.00 - 10.40',
      'PWK-101'),
  Jadwal('Karawang', DateTime(2026, 12, 16), 'Jaringan Komputer',
      '15.00 - 16.40', 'KRW-102'),
];

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.peran});

  final String peran;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);

  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
    'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const _menu = {
    'Admin': ['Tambah Jadwal', 'Verifikasi', 'Rekap'],
    'Dosen': ['Cari Slot', 'Pengajuan Saya', 'Rekap'],
    'Mahasiswa': <String>[],
  };

  void _belumDibuat(String nama) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Halaman $nama belum dibuat')),
    );
  }

  void _geserBulan(int jumlah) {
    setState(() => _bulan = DateTime(_bulan.year, _bulan.month + jumlah));
  }

  List<Jadwal> _jadwalPada(String kampus, DateTime tanggal) => dataContoh
      .where((j) =>
          j.kampus == kampus && DateUtils.isSameDay(j.tanggal, tanggal))
      .toList();

  void _tampilkanDetail(String kampus, DateTime tanggal) {
    final daftar = _jadwalPada(kampus, tanggal);
    final judul =
        '$kampus, ${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul, style: const TextStyle(fontSize: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (daftar.isEmpty) const Text('Belum ada jadwal.'),
              for (final j in daftar)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(j.matkul),
                  subtitle: Text('${j.jam}\nRuang ${j.ruangan}'),
                ),
            ],
          ),
        ),
        actions: [
          if (widget.peran == 'Admin' && daftar.isNotEmpty) ...[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _belumDibuat('Edit Jadwal');
              },
              child: const Text('Edit'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _belumDibuat('Hapus Jadwal');
              },
              child: const Text('Hapus'),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _kalender(String kampus) {
    final jumlahHari = DateUtils.getDaysInMonth(_bulan.year, _bulan.month);
    final kosong = DateTime(_bulan.year, _bulan.month, 1).weekday - 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(kampus, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final hari in ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
                  Expanded(child: Center(child: Text(hari))),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                for (var i = 0; i < kosong; i++) const SizedBox(),
                for (var hari = 1; hari <= jumlahHari; hari++)
                  _kotakTanggal(
                      kampus, DateTime(_bulan.year, _bulan.month, hari)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kotakTanggal(String kampus, DateTime tanggal) {
    final adaJadwal = _jadwalPada(kampus, tanggal).isNotEmpty;

    return Material(
      color: adaJadwal ? Colors.red.shade700 : Colors.green.shade700,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => _tampilkanDetail(kampus, tanggal),
        child: Center(
          child: Text(
            '${tanggal.day}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SyncRoom - ${widget.peran}'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, ukuran) {
          final lebar = ukuran.maxWidth >= 700;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: lebar ? 900 : 420),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final nama in _menu[widget.peran]!)
                          OutlinedButton(
                            onPressed: () {
                              if (nama == 'Cari Slot') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CariSlotScreen(),
                                  ),
                                );
                              } else {
                                _belumDibuat(nama);
                              }
                            },
                            child: Text(nama),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'Bulan sebelumnya',
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () => _geserBulan(-1),
                        ),
                        Text(
                          '${_namaBulan[_bulan.month - 1]} ${_bulan.year}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        IconButton(
                          tooltip: 'Bulan berikutnya',
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () => _geserBulan(1),
                        ),
                      ],
                    ),
                    const Text('Merah: ada jadwal. Hijau: tidak ada jadwal.'),
                    const SizedBox(height: 12),
                    if (lebar)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _kalender('Purwakarta')),
                          const SizedBox(width: 12),
                          Expanded(child: _kalender('Karawang')),
                        ],
                      )
                    else ...[
                      _kalender('Purwakarta'),
                      const SizedBox(height: 12),
                      _kalender('Karawang'),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}