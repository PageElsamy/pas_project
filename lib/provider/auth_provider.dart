import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  bool proses = false;

  // Mengembalikan null jika login berhasil, atau pesan error 
  Future<String?> login(String email, String password) async {
    proses = true;
    notifyListeners();
    try {
      await Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
      return null; //kalau berhasil
    } on AuthException catch (e) {
      return e.message; //kalau gagal
    } finally {
      proses = false;
      notifyListeners(); //tombol kembali menjadi login jika login gagal
    }
  }
}