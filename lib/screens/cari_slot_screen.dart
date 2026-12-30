import 'package:flutter/material.dart';

import 'dashboard_screen.dart';

class CariSlotScreen extends StatefulWidget {
  const CariSlotScreen({super.key});

  @override
  State<CariSlotScreen> createState() => _CariSlotScreenState();
}

class _CariSlotScreenState extends State<CariSlotScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _kampus;
  String? _kelas;
  DateTime? _tanggal;
  TimeOfDay? _mulai;
  TimeOfDay? _selesai;
  String? _pesan;
  bool _tersedia = false;

  int _menit(TimeOfDay jam) => jam.hour * 60 + jam.minute;

  int _menitTeks(String jam) {
    final bagian = jam.trim().split('.');
    return int.parse(bagian[0]) * 60 + int.parse(bagian[1]);
  }

  // Cek sementara dengan data contoh. Nanti diganti logika dari Firebase.
  bool _bentrok() {
    return dataContoh.any((j) {
      if (!DateUtils.isSameDay(j.tanggal, _tanggal)) return false;
      final jeda = j.kampus == _kampus ? 0 : 60;
      final jam = j.jam.split('-');
      return _menit(_mulai!) < _menitTeks(jam[1]) + jeda &&
          _menitTeks(jam[0]) < _menit(_selesai!) + jeda;
    });
  }

  void _cek() {
    if (!_formKey.currentState!.validate()) return;

    String? salah;
    if (_tanggal == null || _mulai == null || _selesai == null) {
      salah = 'Tanggal dan jam wajib diisi';
    } else if (_menit(_selesai!) <= _menit(_mulai!)) {
      salah = 'Jam selesai harus setelah jam mulai';
    }

    setState(() {
      _tersedia = salah == null && !_bentrok();
      _pesan = salah ??
          (_tersedia ? 'Slot tersedia' : 'Bentrok dengan jadwal lain');
    });
  }

  // Hasil lama dihapus setiap kali isian berubah.
  void _ubah(VoidCallback perubahan) {
    setState(() {
      perubahan();
      _pesan = null;
      _tersedia = false;
    });
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
    );
    if (hasil != null && mounted) _ubah(() => _tanggal = hasil);
  }

  Future<void> _pilihJam(bool mulai) async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: (mulai ? _mulai : _selesai) ?? TimeOfDay.now(),
    );
    if (hasil == null || !mounted) return;
    _ubah(() => mulai ? _mulai = hasil : _selesai = hasil);
  }

  Widget _pilihan(
    String label,
    List<String> daftar,
    void Function(String?) simpan,
  ) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final item in daftar)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (nilai) => _ubah(() => simpan(nilai)),
      validator: (nilai) => nilai == null ? '$label wajib dipilih' : null,
    );
  }

  Widget _tombolPilih(String teks, IconData ikon, VoidCallback aksi) {
    return OutlinedButton.icon(
      onPressed: aksi,
      icon: Icon(ikon),
      label: Text(teks),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanggal = _tanggal;

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Slot Kosong')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _pilihan('Kampus', ['Purwakarta', 'Karawang'],
                      (v) => _kampus = v),
                  const SizedBox(height: 16),
                  _pilihan('Kelas', ['ASE Semester 3', 'ASE Semester 5'],
                      (v) => _kelas = v),
                  const SizedBox(height: 16),
                  _tombolPilih(
                    tanggal == null
                        ? 'Pilih tanggal'
                        : '${tanggal.day}/${tanggal.month}/${tanggal.year}',
                    Icons.calendar_today,
                    _pilihTanggal,
                  ),
                  const SizedBox(height: 12),
                  _tombolPilih(
                    _mulai?.format(context) ?? 'Jam mulai',
                    Icons.schedule,
                    () => _pilihJam(true),
                  ),
                  const SizedBox(height: 12),
                  _tombolPilih(
                    _selesai?.format(context) ?? 'Jam selesai',
                    Icons.schedule,
                    () => _pilihJam(false),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(onPressed: _cek, child: const Text('Cek Slot')),
                  if (_pesan != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _pesan!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _tersedia
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ],
                  if (_tersedia) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Form pengajuan $_kelas belum dibuat'),
                          ),
                        );
                      },
                      child: const Text('Lanjut Ajukan'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}