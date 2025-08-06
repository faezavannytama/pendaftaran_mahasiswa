import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../models/mahasiswa.dart';
import '../../providers/mahasiswa_provider.dart';

class DaftarMahasiswa extends StatefulWidget {
  const DaftarMahasiswa({Key? key}) : super(key: key);

  @override
  State<DaftarMahasiswa> createState() => _DaftarMahasiswaState();
}

class _DaftarMahasiswaState extends State<DaftarMahasiswa> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MahasiswaProvider>(context, listen: false).fetchMahasiswas();
    });
  }

  void _refreshMahasiswaList() {
    Provider.of<MahasiswaProvider>(context, listen: false).fetchMahasiswas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Seleksi Mahasiswa",
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCcw, color: Colors.white),
            onPressed: _refreshMahasiswaList,
            tooltip: 'Refresh Daftar',
          ),
        ],
      ),
      body: Consumer<MahasiswaProvider>(
        builder: (context, mahasiswaProvider, child) {
          if (mahasiswaProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (mahasiswaProvider.errorMessage.isNotEmpty) {
            return _buildErrorState(mahasiswaProvider.errorMessage);
          } else if (mahasiswaProvider.mahasiswaList.isEmpty) {
            return _buildEmptyState();
          }

          final List<Mahasiswa> mahasiswas = mahasiswaProvider.mahasiswaList;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: mahasiswas.length,
            itemBuilder: (context, index) {
              final mahasiswa = mahasiswas[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16.0),
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade100,
                    child: Text(
                      mahasiswa.nama.isNotEmpty
                          ? mahasiswa.nama[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(mahasiswa.nama,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NIM: ${mahasiswa.nim}'),
                      Text('Status: ${mahasiswa.status}'),
                    ],
                  ),
                  trailing: _buildActionButtons(mahasiswa, mahasiswaProvider),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Tombol aksi admin
  Widget _buildActionButtons(Mahasiswa mahasiswa, MahasiswaProvider provider) {
    if (mahasiswa.status == 'pending') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Tombol approve (Hijau)
          IconButton(
            icon: const Icon(LucideIcons.checkCircle, color: Colors.green),
            tooltip: 'Terima',
            onPressed: () async {
              await provider.updateMahasiswaStatus(mahasiswa.id, 'approved');
              _refreshMahasiswaList();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${mahasiswa.nama} diterima ✅'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
          // ✅ Tombol reject (Kuning)
          IconButton(
            icon: const Icon(LucideIcons.xCircle, color: Colors.orange),
            tooltip: 'Tolak',
            onPressed: () async {
              await provider.updateMahasiswaStatus(mahasiswa.id, 'rejected');
              _refreshMahasiswaList();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${mahasiswa.nama} ditolak ⚠️'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
          ),
          // ✅ Tombol hapus (Merah)
          IconButton(
            icon: const Icon(LucideIcons.trash2, color: Colors.red),
            tooltip: 'Hapus',
            onPressed: () => _confirmDelete(mahasiswa, provider),
          ),
        ],
      );
    } else {
      // Kalau sudah approved/rejected → hanya tampilkan ikon status + hapus
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mahasiswa.status == 'approved')
            const Icon(LucideIcons.check, color: Colors.green),
          if (mahasiswa.status == 'rejected')
            const Icon(LucideIcons.x, color: Colors.orange),
          IconButton(
            icon: const Icon(LucideIcons.trash2, color: Colors.red),
            tooltip: 'Hapus',
            onPressed: () => _confirmDelete(mahasiswa, provider),
          ),
        ],
      );
    }
  }

  /// Dialog konfirmasi hapus (SnackBar Merah)
  void _confirmDelete(Mahasiswa mahasiswa, MahasiswaProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Konfirmasi Hapus"),
          content: Text(
              "Apakah Anda yakin ingin menghapus mahasiswa ${mahasiswa.nama}?"),
          actions: <Widget>[
            TextButton(
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Hapus"),
              onPressed: () async {
                Navigator.of(context).pop();
                await provider.deleteMahasiswa(mahasiswa.id);
                _refreshMahasiswaList();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Mahasiswa ${mahasiswa.nama} berhasil dihapus 🗑️'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  /// UI ketika error
  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.wifiOff, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              "Terjadi kesalahan: $errorMessage",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refreshMahasiswaList,
              icon: const Icon(LucideIcons.refreshCcw),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// UI ketika list kosong
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.info, color: Colors.grey, size: 48),
          const SizedBox(height: 16),
          const Text(
            "Belum ada mahasiswa yang mendaftar.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
