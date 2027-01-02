import 'package:flutter/material.dart';
import '../provider/app_provider.dart';
import '../widgets/tabel_data.dart';

/// Halaman Mahasiswa.
class MahasiswaScreen extends StatelessWidget {
  const MahasiswaScreen(this.data, {super.key});
  final AppProvider data;

  @override
  Widget build(BuildContext context) => TabelData(
        data: data,
        n: 'mahasiswa',
        judul: 'Mahasiswa',
        kolom: const {
          'nim': ('NIM', 'teks'),
          'nama': ('Nama', 'teks'),
          'prodi': ('Prodi', 'teks'),
          'semester': ('Semester', 'teks'),
          'kampus_id': ('Kampus', 'kampus'),
        },
      );
}
