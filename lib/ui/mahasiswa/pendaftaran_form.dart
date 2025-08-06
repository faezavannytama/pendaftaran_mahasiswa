import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../providers/mahasiswa_provider.dart';
import '../../models/jurusan.dart';
import '../../models/prodi.dart';
import 'dashboard_mahasiswa.dart';

class PendaftaranForm extends StatefulWidget {
  const PendaftaranForm({Key? key}) : super(key: key);

  @override
  State<PendaftaranForm> createState() => _PendaftaranFormState();
}

class _PendaftaranFormState extends State<PendaftaranForm> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _alamatController = TextEditingController();
  final _tanggalLahirController = TextEditingController();

  DateTime? _selectedDate;
  Jurusan? _selectedJurusan;
  Prodi? _selectedProdi;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MahasiswaProvider>(context, listen: false)
          .fetchJurusanProdi();
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _alamatController.dispose();
    _tanggalLahirController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedJurusan == null || _selectedProdi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon pilih Jurusan dan Prodi.')),
      );
      return;
    }

    final provider = Provider.of<MahasiswaProvider>(context, listen: false);

    final data = {
      'nama': _namaController.text.trim(),
      'nim': _nimController.text.trim(),
      'tanggal_lahir': _tanggalLahirController.text.trim(),
      'alamat': _alamatController.text.trim(),
      'jurusan_id': _selectedJurusan!.id,
      'prodi_id': _selectedProdi!.id,
    };

    final success =
        await provider.registerMahasiswa(data, fotoFile: _selectedImage);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Pendaftaran berhasil!')),
      );

      await provider.fetchDashboardData();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const DashboardMahasiswa(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage)),
      );
    }
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      suffixIcon: icon != null ? Icon(icon) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pendaftaran Mahasiswa',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1DA1F2),
      ),
      body: Consumer<MahasiswaProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.jurusans.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage.trim().isNotEmpty &&
              provider.jurusans.isEmpty) {
            return Center(
                child: Text('Gagal memuat data: ${provider.errorMessage}'));
          }

          final List<Prodi> filteredProdis = _selectedJurusan == null
              ? []
              : provider.prodis
                  .where((p) => p.jurusanId == _selectedJurusan!.id)
                  .toList();

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: _selectedImage != null
                          ? FileImage(_selectedImage!)
                          : const NetworkImage(
                                  'https://via.placeholder.com/150')
                              as ImageProvider,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Klik foto untuk mengganti',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _namaController,
                    decoration: _inputDecoration('Nama Lengkap'),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nimController,
                    decoration: _inputDecoration('NIM'),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'NIM wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _tanggalLahirController,
                    readOnly: true,
                    decoration: _inputDecoration('Tanggal Lahir',
                        icon: Icons.calendar_today),
                    onTap: () => _selectDate(context),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Tanggal lahir wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _alamatController,
                    maxLines: 3,
                    decoration: _inputDecoration('Alamat'),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Alamat wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Jurusan>(
                    value: _selectedJurusan,
                    decoration: _inputDecoration('Jurusan'),
                    items: provider.jurusans
                        .map((j) => DropdownMenuItem(
                            value: j, child: Text(j.namaJurusan)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedJurusan = val;
                        _selectedProdi = null;
                      });
                    },
                    validator: (val) =>
                        val == null ? 'Jurusan wajib dipilih' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Prodi>(
                    value: _selectedProdi,
                    decoration: _inputDecoration('Program Studi'),
                    items: filteredProdis
                        .map((p) => DropdownMenuItem(
                            value: p, child: Text(p.namaProdi)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedProdi = val),
                    validator: (val) =>
                        val == null ? 'Prodi wajib dipilih' : null,
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: provider.isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DA1F2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Daftar Sekarang',
                            style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
