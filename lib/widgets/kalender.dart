import 'package:flutter/material.dart';
import '../provider/app_provider.dart';
import 'kartu.dart';

class DuaKalender extends StatefulWidget {
  const DuaKalender(this.data, {super.key});
  final AppProvider data;
  @override
  State<DuaKalender> createState() => _DuaKalenderState();
}

class _DuaKalenderState extends State<DuaKalender> {
  AppProvider get data => widget.data;
  DateTime bulan = DateTime(DateTime.now().year, DateTime.now().month);

  Widget kalender(String nama, int kampus) {
    final kosong = bulan.weekday - 1;
    final jumlah = DateTime(bulan.year, bulan.month + 1, 0).day;
    return kartu(Column(children: [
      Text('Kalender $nama', style: const TextStyle(fontWeight: FontWeight.bold)),
      LayoutBuilder(builder: (_, c) => GridView.count(
        // Tinggi tiap tanggal tetap 44 piksel di semua ukuran layar.
        childAspectRatio: c.maxWidth / 7 / 44,
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final h in hari) Center(child: Text(h.substring(0, 3))),
          for (var i = 0; i < kosong; i++) const SizedBox(),
          for (var n = 1; n <= jumlah; n++) sel(DateTime(bulan.year, bulan.month, n), kampus),
        ],
      )),
    ]));
  }

  Widget sel(DateTime tgl, int kampus) {
    final isi = data.kelas(tgl, kampus);
    final bentrok = data.kelas(tgl, 1).isNotEmpty && data.kelas(tgl, 2).isNotEmpty;
    return InkWell(
      onTap: () => showDialog(context: context, builder: (_) => SimpleDialog(
        title: Text('${tgl.day}/${tgl.month}/${tgl.year}'),
        contentPadding: const EdgeInsets.all(24),
        children: isi.isEmpty ? [const Text('Tidak ada kelas')] : [for (final j in isi) Text('${data.info(j)}\n')],
      )),
      child: Container(
        margin: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bentrok ? Colors.red : isi.isNotEmpty ? const Color(0xFFE4E2FF) : null, borderRadius: BorderRadius.circular(8)),
        child: Text('${tgl.day}', style: TextStyle(color: bentrok ? Colors.white : null)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(tooltip: 'Bulan sebelumnya', icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => bulan = DateTime(bulan.year, bulan.month - 1))),
          Text('${bulan.month}/${bulan.year}', style: const TextStyle(fontSize: 18)),
          IconButton(tooltip: 'Bulan berikutnya', icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => bulan = DateTime(bulan.year, bulan.month + 1))),
        ]),
        LayoutBuilder(builder: (_, c) {
          final lebar = c.maxWidth > 700 ? c.maxWidth / 2 : c.maxWidth;
          return Wrap(children: [SizedBox(width: lebar, child: kalender('Purwakarta', 1)), SizedBox(width: lebar, child: kalender('Karawang', 2))]);
        }),
        const Text('Merah: ada kelas di kedua kampus pada tanggal itu. Ketuk tanggal untuk detail.'),
      ]);
}
