import 'package:flutter/material.dart';
import '../provider/app_provider.dart';
import '../widgets/tabel_data.dart';

/// Halaman Kalender Akademik.
class KalenderAkademikScreen extends StatelessWidget {
  const KalenderAkademikScreen(this.data, {super.key});
  final AppProvider data;

  @override
  Widget build(BuildContext context) => TabelData(
        data: data,
        n: 'kalender_akademik',
        judul: 'Kalender Akademik',
        kolom: const {
          'judul': ('Kegiatan', 'teks'),
          'jenis': ('Jenis', 'perkuliahan|libur|ujian'),
          'mulai': ('Mulai (YYYY-MM-DD)', 'teks'),
          'selesai': ('Selesai (YYYY-MM-DD)', 'teks'),
        },
      );
}
