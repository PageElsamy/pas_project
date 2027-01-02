import 'package:flutter/material.dart';
import '../provider/app_provider.dart';
import '../widgets/kalender.dart';
import '../widgets/kartu.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen(this.data, {super.key});
  final AppProvider data;

  @override
  Widget build(BuildContext context) {
    final hariIni = DateTime.now();
    final sekarang = {for (final j in [...data.kelas(hariIni, 1), ...data.kelas(hariIni, 2)]) j['id']: j}.values;
    final sks = data.t('nilai').where((x) => x['mahasiswa_id'] == data.saya['mahasiswa_id']).fold<int>(0, (a, x) => a + ((data.cari('matakuliah', x['matakuliah_id'])['sks'] ?? 0) as int));
    final angka = {
      'Jadwal hari ini': '${sekarang.length}',
      'Mata kuliah': '${data.t('matakuliah').length}',
      if (data.saya['role'] == 'mahasiswa') ...{'SKS diambil': '$sks', 'IPK': data.ipk} else ...{'Dosen': '${data.t('dosen').length}', 'Mahasiswa': '${data.t('mahasiswa').length}', 'Kelas pengganti': '${data.t('kelas_pengganti').length}'},
    };
    return ListView(padding: const EdgeInsets.all(16), children: [
      LayoutBuilder(builder: (_, c) {
        final perBaris = c.maxWidth >= 700 ? angka.length : 2;
        return Wrap(children: [
          for (final a in angka.entries)
            SizedBox(
              width: (c.maxWidth / perBaris).floorToDouble(),
              child: kartu(Column(children: [
                Text(a.value, style: const TextStyle(fontSize: 28, color: Color(0xFF6C63FF))),
                Text(a.key, textAlign: TextAlign.center),
              ])),
            ),
        ]);
      }),
      DuaKalender(data),
      daftar(context, 'Jadwal hari ini', Icons.schedule, 'Belum ada jadwal hari ini', [for (final j in sekarang) data.info(j)]),
      daftar(context, 'Pengumuman terbaru', Icons.campaign, 'Belum ada pengumuman', [for (final p in data.t('pengumuman')) '${p['judul']}\n${p['tanggal']}']),
    ]);
  }

  /// Kartu daftar; dipencet untuk melihat isi lengkapnya.
  Widget daftar(BuildContext context, String judul, IconData ikon, String kosong, List<String> isi) {
    void buka() => showDialog(
          context: context,
          builder: (_) => SimpleDialog(
            title: Text(judul),
            contentPadding: const EdgeInsets.all(24),
            children: [for (final x in isi.isEmpty ? [kosong] : isi) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(x))],
          ),
        );
    return kartu(Column(children: [
      ListTile(leading: Icon(ikon), title: Text(judul), trailing: const Icon(Icons.chevron_right), onTap: buka),
      if (isi.isEmpty) Text(kosong),
      for (final x in isi.take(3)) ListTile(title: Text(x), onTap: buka),
    ]));
  }
}
