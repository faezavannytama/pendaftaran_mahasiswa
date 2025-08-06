import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/mahasiswa_provider.dart';
import '../../models/mahasiswa.dart';
import '../../models/jurusan.dart';
import '../../models/prodi.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nimController;
  late final TextEditingController _alamatController;
  late final TextEditingController _tanggalLahirController;

  DateTime? _selectedDate;
  Jurusan? _selectedJurusan;
  Prodi? _selectedProdi;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _nimController = TextEditingController();
    _alamatController = TextEditingController();
    _tanggalLahirController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<MahasiswaProvider>(context, listen: false);
      await provider.fetchMahasiswaProfile();
      await provider.fetchJurusanProdi();
      final mahasiswa = provider.currentMahasiswa;
      if (mahasiswa != null) _populateControllers(mahasiswa);
    });
  }

  void _populateControllers(Mahasiswa mahasiswa) {
    _namaController.text = mahasiswa.nama;
    _nimController.text = mahasiswa.nim;
    _alamatController.text = mahasiswa.alamat;
    if (mahasiswa.tanggalLahir != null) {
      _selectedDate = mahasiswa.tanggalLahir;
      _tanggalLahirController.text =
          DateFormat('yyyy-MM-dd').format(_selectedDate!);
    }

    final provider = Provider.of<MahasiswaProvider>(context, listen: false);
    _selectedJurusan = provider.jurusans.firstWhere(
      (j) => j.id == mahasiswa.jurusanId,
      orElse: () => provider.jurusans.isNotEmpty
          ? provider.jurusans.first
          : Jurusan(id: 0, namaJurusan: ''),
    );
    _selectedProdi = provider.prodis.firstWhere(
      (p) => p.id == mahasiswa.prodiId,
      orElse: () => provider.prodis.isNotEmpty
          ? provider.prodis.first
          : Prodi(id: 0, namaProdi: '', jurusanId: 0),
    );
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

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedJurusan == null || _selectedProdi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon pilih Jurusan dan Program Studi.')),
      );
      return;
    }

    final provider = Provider.of<MahasiswaProvider>(context, listen: false);

    final updatedData = {
      'nama': _namaController.text,
      'nim': _nimController.text,
      'tanggal_lahir': _selectedDate != null
          ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
          : null,
      'alamat': _alamatController.text,
      'jurusan_id': _selectedJurusan!.id,
      'prodi_id': _selectedProdi!.id,
    };

    final success = await provider.updateMahasiswaProfile(updatedData);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui!')),
      );
      setState(() => _isEditing = false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(provider.errorMessage.isNotEmpty
                ? provider.errorMessage
                : 'Terjadi kesalahan saat memperbarui profil.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Mahasiswa',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : LucideIcons.edit,
                color: Colors.white),
            onPressed: _isEditing
                ? _saveProfile
                : () => setState(() => _isEditing = true),
            tooltip: _isEditing ? 'Simpan Perubahan' : 'Edit Profil',
          ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.cancel, color: Colors.white),
              onPressed: () {
                setState(() => _isEditing = false);
                final provider =
                    Provider.of<MahasiswaProvider>(context, listen: false);
                final mahasiswa = provider.currentMahasiswa;
                if (mahasiswa != null) _populateControllers(mahasiswa);
              },
              tooltip: 'Batal Edit',
            ),
        ],
      ),
      body: Consumer<MahasiswaProvider>(
        builder: (context, provider, _) {
          final mahasiswa = provider.currentMahasiswa;

          if (provider.isLoading ||
              mahasiswa == null ||
              provider.jurusans.isEmpty ||
              provider.prodis.isEmpty) {
            return const Center(child: CircularProgressIndicator());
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
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(_getStatusIcon(mahasiswa.status),
                              color: _getStatusColor(mahasiswa.status),
                              size: 28),
                          const SizedBox(width: 10),
                          Text(
                            'Status: ${mahasiswa.status.toUpperCase()}',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(mahasiswa.status)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _namaController,
                    decoration:
                        const InputDecoration(labelText: 'Nama Lengkap'),
                    readOnly: !_isEditing,
                    validator: (val) => val == null || val.isEmpty
                        ? 'Nama tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _nimController,
                    decoration: const InputDecoration(labelText: 'NIM'),
                    readOnly: !_isEditing,
                    validator: (val) => val == null || val.isEmpty
                        ? 'NIM tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _tanggalLahirController,
                    readOnly: true,
                    onTap: _isEditing ? () => _selectDate(context) : null,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Lahir (YYYY-MM-DD)',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (val) => val == null || val.isEmpty
                        ? 'Tanggal lahir tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _alamatController,
                    readOnly: !_isEditing,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Alamat'),
                    validator: (val) => val == null || val.isEmpty
                        ? 'Alamat tidak boleh kosong'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<Jurusan>(
                    value: _selectedJurusan,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: 'Jurusan', border: OutlineInputBorder()),
                    items: provider.jurusans
                        .map<DropdownMenuItem<Jurusan>>((j) =>
                            DropdownMenuItem<Jurusan>(
                                value: j, child: Text(j.namaJurusan)))
                        .toList(),
                    onChanged: _isEditing
                        ? (Jurusan? val) => setState(() {
                              _selectedJurusan = val;
                              _selectedProdi = null;
                            })
                        : null,
                    validator: (val) => val == null ? 'Pilih jurusan' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<Prodi>(
                    value: _selectedProdi,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: 'Program Studi',
                        border: OutlineInputBorder()),
                    items: filteredProdis
                        .map<DropdownMenuItem<Prodi>>((p) =>
                            DropdownMenuItem<Prodi>(
                                value: p, child: Text(p.namaProdi)))
                        .toList(),
                    onChanged: _isEditing
                        ? (Prodi? val) => setState(() => _selectedProdi = val)
                        : null,
                    validator: (val) =>
                        val == null ? 'Pilih program studi' : null,
                  ),
                  const SizedBox(height: 30),
                  if (_isEditing)
                    ElevatedButton(
                      onPressed: provider.isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: provider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Simpan Perubahan',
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'verified':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return LucideIcons.hourglass;
      case 'verified':
        return LucideIcons.checkCircle;
      case 'rejected':
        return LucideIcons.xCircle;
      default:
        return LucideIcons.helpCircle;
    }
  }
}
