import 'package:flutter/material.dart';
import '../provider/auth_provider.dart';
import '../widgets/judul.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _sembunyikan = true;
  final _auth = AuthProvider();

  @override
  void dispose() {
    _auth.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final galat = await _auth.login(_email.text.trim(), _password.text);
    if (galat != null && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login gagal: $galat')));
  }

  InputDecoration _dekorasi(String label, {Widget? ikon}) => InputDecoration(labelText: label, suffixIcon: ikon, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)));

  @override
  Widget build(BuildContext context) {
    const judul = Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.calendar_month, size: 56, color: Color(0xFF4F46E5)),
      SizedBox(height: 12),
      Judul('SyncRoom', ukuran: 36),
      SizedBox(height: 6),
      Judul('Kelas pengganti Purwakarta & Karawang', ukuran: 14),
    ]);
    final isian = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextFormField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        decoration: _dekorasi('Email'),
        validator: (v) => (v ?? '').contains('@') ? null : 'Masukkan email yang valid',
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _password,
        obscureText: _sembunyikan,
        decoration: _dekorasi('Password', ikon: IconButton(icon: Icon(_sembunyikan ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _sembunyikan = !_sembunyikan))),
        validator: (v) => (v ?? '').isEmpty ? 'Password wajib diisi' : null,
      ),
      const SizedBox(height: 24),
      ListenableBuilder(
        listenable: _auth,
        builder: (_, __) => FilledButton(
          onPressed: _auth.proses ? null : _login,
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), padding: const EdgeInsets.symmetric(vertical: 16)),
          child: Text(_auth.proses ? 'Memproses...' : 'Login'),
        ),
      ),
    ]);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: LayoutBuilder(builder: (context, ukuran) {
        final lebar = ukuran.maxWidth >= 700;
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: lebar ? 800 : 360),
              child: Form(
                key: _formKey,
                child: Flex(direction: lebar ? Axis.horizontal : Axis.vertical, mainAxisSize: MainAxisSize.min, children: [
                  if (lebar) const Expanded(child: judul) else judul,
                  const SizedBox(width: 48, height: 32),
                  if (lebar) Expanded(child: isian) else isian,
                ]),
              ),
            ),
          ),
        );
      })),
    );
  }
}
