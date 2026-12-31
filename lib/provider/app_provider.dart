import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final db = Supabase.instance.client;
const tabel = ['kampus', 'users', 'mahasiswa', 'dosen', 'matakuliah', 'ruangan', 'jadwal', 'kelas_pengganti', 'kalender_akademik', 'pengumuman', 'reminder', 'nilai'];
const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
typedef Baris = Map<String, dynamic>;

class AppProvider extends ChangeNotifier {
  Map<String, List<Baris>> d = {};
  String? galat;
  late final RealtimeChannel kanal;

  // memuat data, dan memantau perubahan di supabase (real-time)
  AppProvider() {
    muat();
    kanal = db.channel('syncroom').onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', callback: (_) => muat()).subscribe();
  }

  // menghentikan pemantauan saat provider tidak dipakai (setelah logout)
  @override
  void dispose() {
    db.removeChannel(kanal);
    super.dispose();
  }

  // Mengambil isi tabel, disimpan di d. jika gagal pesan disimpan di galat
  Future<void> muat() async {
    try {
      final hasil = await Future.wait(tabel.map((t) => db.from(t).select()));
      d = Map.fromIterables(tabel, hasil);
      galat = null;
      notifyListeners();
    } catch (e) {
      galat = '$e';
      notifyListeners();
    }
  }

  // mengambil daftar baris 1 tabel
  List<Baris> t(String n) => d[n] ?? [];
  // mencari berdasarkan id
  Baris cari(String n, dynamic id) => t(n).firstWhere((b) => b['id'] == id, orElse: () => {});
  Baris get saya => cari('users', db.auth.currentUser?.id);

  // menghitung ipk, jumlah (bobot x sks) dibagi total sks
  String get ipk {
    double mutu = 0;
    int sks = 0;
    for (final n in t('nilai').where((n) => n['mahasiswa_id'] == saya['mahasiswa_id'])) {
      final s = (cari('matakuliah', n['matakuliah_id'])['sks'] ?? 0) as int;
      mutu += (n['bobot'] as num) * s;
      sks += s;
    }
    return sks == 0 ? '-' : (mutu / sks).toStringAsFixed(2);
  }

  // Jadwal yang berlangsung di satu kampus pada satu tanggal
  List<Baris> kelas(DateTime tgl, int kampus) {
    final iso = tgl.toIso8601String().substring(0, 10);
    bool dalam(String jenis) => t('kalender_akademik').any((k) => k['jenis'] == jenis && iso.compareTo(k['mulai']) >= 0 && iso.compareTo(k['selesai']) <= 0);
    final sah = t('kelas_pengganti').where((p) => p['status'] == 'disetujui');
    return[
      if (dalam('perkuliahan') && !dalam('libur'))
        ...t('jadwal').where((j) => j['hari'] == tgl.weekday && !sah.any((p) => p['jadwal_id'] == j['id'] && p['tanggal_asal'] == iso)),
      ...sah.where((p) => p['tanggal_pengganti'] == iso).map((p) => cari('jadwal', p['jadwal_id'])),
    ].where((j) => j.isNotEmpty && (j['kampus_id'] == null || j['kampus_id'] == kampus)).toList();
  }

  // menyusun teks jadwal, mata kuliah, jam, dosen, kampus, dan ruangan
  String info(Baris j) => '${cari('matakuliah', j['matakuliah_id'])['nama']} (${'${j['jam_mulai']}'.substring(0,5)}-${'${j['jam_selesai']}'.substring(0,5)})\n'
    '${cari('dosen', j['dosen_id'])['nama']}, ${j['kampus_id'] == null ? 'Online gabungan' : '${j['kampus_id'] == 1 ? 'Purwakarta' : 'Karawang'}, ${cari('ruangan', j['ruangan_id'])['nama'] ?? 'Online'}'}';

  // mengubah id menjadi nama untuk ditampilkan tabel
  String teks(String jenis, dynamic v) {
    if (v == null) return '-';
    if (!tabel.contains(jenis)) return '$v';
    final b = cari(jenis, v);
    return jenis == 'jadwal' ? info(b).replaceAll('\n', ', ') : '${b['nama']}';
  }

  // menentukan penanda baris untuk edit dan hapus
  Map<String, dynamic>kunci(String n, Baris b) => n == 'nilai' ? {'mahasiswa_id': b['mahasiswa_id'], 'matakuliah_id': b['matakuliah_id']} : {'id': b['id']};

}