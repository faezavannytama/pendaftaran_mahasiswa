import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/mahasiswa_provider.dart';
import '../../models/mahasiswa.dart';
import 'profile_page.dart' as profile;
import 'pendaftaran_form.dart' as form;

class DashboardMahasiswa extends StatefulWidget {
  const DashboardMahasiswa({Key? key}) : super(key: key);

  @override
  State<DashboardMahasiswa> createState() => _DashboardMahasiswaState();
}

class _DashboardMahasiswaState extends State<DashboardMahasiswa> {
  bool _navigatedToForm = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        await _refreshDashboard();
        final mahasiswa = Provider.of<MahasiswaProvider>(context, listen: false)
            .currentMahasiswa;
        if (mahasiswa == null && !_navigatedToForm) {
          _navigatedToForm = true;
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const form.PendaftaranForm()),
          );
          if (result == true) {
            await _refreshDashboard();
          }
        }
      }
    });
  }

  Future<void> _refreshDashboard() async {
    await Provider.of<MahasiswaProvider>(context, listen: false)
        .fetchDashboardData();
  }

  Color _getStatusColor(String? status) {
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

  IconData _getStatusIcon(String? status) {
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

  String _getStatusMessage(String? status) {
    switch (status) {
      case 'pending':
        return 'Pendaftaran Anda sedang dalam proses verifikasi. Mohon tunggu informasi selanjutnya.';
      case 'verified':
        return 'Selamat! Pendaftaran Anda telah diverifikasi. Anda sekarang adalah mahasiswa aktif.';
      case 'rejected':
        return 'Maaf, pendaftaran Anda ditolak. Silakan hubungi admin untuk informasi lebih lanjut.';
      default:
        return 'Status pendaftaran tidak diketahui.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Mahasiswa',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        actions: [
          Consumer<MahasiswaProvider>(
            builder: (context, provider, _) => IconButton(
              icon: provider.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(LucideIcons.refreshCcw, color: Colors.white),
              onPressed: provider.isLoading ? null : _refreshDashboard,
              tooltip: 'Refresh Data',
            ),
          ),
        ],
      ),
      body: Consumer<MahasiswaProvider>(
        builder: (context, mahasiswaProvider, child) {
          final isLoading = mahasiswaProvider.isLoading;
          final error = mahasiswaProvider.errorMessage;
          final mahasiswa = mahasiswaProvider.currentMahasiswa;

          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (error.isNotEmpty) {
            return _buildErrorState(error);
          } else if (mahasiswa == null) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildStatusCard(mahasiswa),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => profile.ProfilePage(),
                      ),
                    );
                  },
                  icon: const Icon(LucideIcons.user),
                  label: const Text('Lihat & Edit Profil'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(Mahasiswa mahasiswa) {
    final status = mahasiswa.status;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status Pendaftaran Anda:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(_getStatusIcon(status),
                    color: _getStatusColor(status), size: 32),
                const SizedBox(width: 10),
                Text(
                  status.toUpperCase(),
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(status)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(_getStatusMessage(status),
                style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.wifiOff, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text("Terjadi kesalahan: $errorMessage",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refreshDashboard,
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.userPlus, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            const Text("Anda belum mengisi data pendaftaran.",
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const form.PendaftaranForm()),
                );
                if (result == true) {
                  await _refreshDashboard();
                }
              },
              icon: const Icon(LucideIcons.filePlus),
              label: const Text("Isi Formulir"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            )
          ],
        ),
      ),
    );
  }
}
