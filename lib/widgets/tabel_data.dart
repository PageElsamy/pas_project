// dipakai disemua halaman data (dosen, mahasiswa, jadwal, dll)
import 'package:flutter/material.dart';
import '../provider/app_provider.dart';
import 'kalender.dart';
import 'kartu.dart';

class TabelData extends StatelessWidget {
  // parameter
  const TabelData(
    {
      super.key, 
      required this.data, 
      required this.n, 
      required this.judul, 
      required this.kolom
    }
  );
  final AppProvider data;
  final String n, judul;
  final Map<String, (String, String)> kolom;

  // menjalankan aksi database, memuat ulang, dan pesan error
  Future<void> jalankan(BuildContext context, Future<dynamic> Function() aksi) async {
    try {
      await aksi();
      await data.muat();
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  // tambah atau edit
  // (-)lama : tambah (insert)
  // (+)lama : edit (update)
  Future<void> formulir(BuildContext context, [Baris? lama]) async {
    final isian = Map.of(kolom);
    if (n == 'kelas_pengganti' && data.saya['role'] != 'admin') isian.remove('status');
    final v = <String, dynamic>{for (final k in isian.keys) k: lama?[k]};
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text('${lama == null ? 'Tambah' : 'Edit'} $judul'),
      content: 
      SizedBox(width: 400, 
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final MapEntry(
                key: k, 
                value: (label, jenis)) in isian.entries
              ) if (jenis == 'teks') TextFormField(
                initialValue: v[k]?.toString(), 
                decoration: InputDecoration(labelText: label), 
                onChanged: (x) => v[k] = x.isEmpty ? null : x
              ) else DropdownButtonFormField<String>(
                initialValue: v[k]?.toString(),
                isExpanded: true,
                decoration: InputDecoration(labelText: label),
                items: [
                  const DropdownMenuItem(child: Text('-')),
                  if (jenis.contains('|'))
                    for (final o in jenis.split('|')) DropdownMenuItem(value: o, child: Text(o))
                  else
                    for (final b in data.t(jenis)) DropdownMenuItem(
                      value: '${b['id']}', 
                      child: 
                        Text(data.teks(jenis, b['id']), 
                        overflow: TextOverflow.ellipsis)
                    ),
                ],
                onChanged: (x) => v[k] = x,
              ),
            ]
          )
        )
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c), 
          child: const Text('Batal')
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true), 
          child: const Text('Simpan')
        ),
      ],
    ));
    if (ok != true) return;
    // Nilai kosong tidak dikirim saat menambah, agar default database dipakai.
    if (lama == null) v.removeWhere((_, x) => x == null);
    await jalankan(context, () async => lama == null ? await db.from(n).insert(v) : await db.from(n).update(v).match(Map<String, Object>.from(data.kunci(n, lama))));
  }

  // minta konfirmasi, dan hapus baris (delete)
  Future<void> hapus(BuildContext context, Baris b) async {
    final ya = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Hapus data ini?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c), 
          child: const Text('Batal')
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true), 
          child: const Text('Hapus')
        ),
      ],
    ));
    if (ya == true) await jalankan(context, () async => await db.from(n).delete().match(Map<String, Object>.from(data.kunci(n, b))));
  }

  // menampilkan judul, tombol tambah, dan tabel
  // admin : semua hak akses
  // dosen : tambah jadwal, kelas pengganti, reminder, update dan hapus jadwal, reminder
  // mahasiswa : tambah reminder, update dan hapus reminder
  @override
  Widget build(BuildContext context) {
    final role = data.saya['role'];
    final penuh = role == 'admin' || n == 'reminder' || (role == 'dosen' && n == 'jadwal');
    final tambah = penuh && n != 'users' || role == 'dosen' && n == 'kelas_pengganti';
    return ListView(
      padding: const EdgeInsets.all(20), 
      children: [
        if (n == 'kalender_akademik') DuaKalender(data),
        Text(
          judul, 
          style: const TextStyle(
            fontSize: 24, 
            color: Color(0xFF8F45FF), 
            fontWeight: FontWeight.bold
          )
        ),
        if (tambah) Align(alignment: Alignment.centerLeft, child: FilledButton.icon(onPressed: () => formulir(context), icon: const Icon(Icons.add), label: Text('Tambah $judul'))),
        kartu(
          LayoutBuilder(
            builder: (_, c) => SingleChildScrollView(
              scrollDirection: Axis.horizontal, 
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: c.maxWidth), 
                child: DataTable(
                  columns: [for (final k in kolom.values) 
                    DataColumn(label: 
                      Text(
                        k.$1.split(' (').first
                      )
                    ), 
                    if (penuh) const DataColumn(label: 
                      Text('Aksi')
                    )
                  ],
                  rows: [
                    for (final b in data.t(n))
                    DataRow(cells: [
                      for (final k in kolom.entries) 
                      DataCell(
                        Text(k.key == 'hari' ? hari[b['hari'] - 1] : data.teks(k.value.$2, b[k.key]))
                      ),
                      if (penuh) DataCell(
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Edit', 
                              icon: const Icon(Icons.edit), 
                              onPressed: () => formulir(context, b)
                            ),
                            if (n != 'users') 
                            IconButton(
                              tooltip: 'Hapus', 
                              icon: const Icon(Icons.delete), 
                              onPressed: () => hapus(context, b)
                            ),
                          ]
                        )
                      ),
                    ]),
                  ],
                )
              )
            ) 
          )
        ),
      ]
    );
  }
}
