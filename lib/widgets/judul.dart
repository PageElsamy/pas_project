import 'package:flutter/material.dart';

/// Tulisan bergradasi biru ke ungu.
class Judul extends StatelessWidget {
  const Judul(this.teks, {super.key, this.ukuran = 20});
  final String teks;
  final double ukuran;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (kotak) => const LinearGradient(colors: [Color(0xFF2D9CFF), Color(0xFF8F45FF)]).createShader(kotak),
        child: Text(teks, textAlign: TextAlign.center, style: TextStyle(fontSize: ukuran, fontWeight: FontWeight.bold)),
      );
}
