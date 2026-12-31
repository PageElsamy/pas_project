import 'package:flutter/material.dart';

Widget kartu(Widget isi) => Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), child: Padding(padding: const EdgeInsets.all(16), child: isi));
