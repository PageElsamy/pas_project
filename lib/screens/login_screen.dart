import 'package:flutter/material.dart';

import 'dashboard_screen.dart';

// Akun contoh sementara. Hapus setelah Firebase Auth tersambung.
const akunContoh = {
  'admin@syncroom.com': ('admin123', 'Admin'),
  'dosen@syncroom.com': ('dosen123', 'Dosen'),
  'mahasiswa@syncroom.com': ('mhs123', 'Mahasiswa'),
};

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _sembunyikan = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    final akun = akunContoh[_emailController.text.trim().toLowerCase()];
    if (akun == null || akun.$1 != _passwordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email atau password salah')),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => DashboardScreen(peran: akun.$2)),
    );
  }

  InputDecoration _dekorasi(String label, {Widget? ikon}) => InputDecoration(
        labelText: label,
        suffixIcon: ikon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  @override
  Widget build(BuildContext context) {
    const judul = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
                    Icon(Icons.calendar_month,
                        size: 56, color: Color(0xFF4F46E5)),
                    SizedBox(height: 12),
                    Text(
                      'SyncRoom',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Kelas pengganti Purwakarta & Karawang',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
      ],
    );

    final isian = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _dekorasi('Email'),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Email wajib diisi';
                        if (!email.contains('@')) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _sembunyikan,
                      decoration: _dekorasi(
                        'Password',
                        ikon: IconButton(
                          icon: Icon(_sembunyikan
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _sembunyikan = !_sembunyikan),
                        ),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Password wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _login,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Login'),
                    ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, ukuran) {
            final lebar = ukuran.maxWidth >= 700;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: lebar ? 800 : 360),
                  child: Form(
                    key: _formKey,
                    child: Flex(
                      direction: lebar ? Axis.horizontal : Axis.vertical,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (lebar) const Expanded(child: judul) else judul,
                        const SizedBox(width: 48, height: 32),
                        if (lebar)
                          Expanded(child: isian)
                        else
                          isian,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}