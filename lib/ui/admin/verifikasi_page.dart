import 'package:flutter/material.dart';

class VerifikasiPage extends StatelessWidget {
  const VerifikasiPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verifikasi Mahasiswa")),
      body: const Center(child: Text("Halaman Verifikasi Data Mahasiswa")),
    );
  }
}
