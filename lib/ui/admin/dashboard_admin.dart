// lib/ui/admin/dashboard_admin.dart
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/dashboard.dart';
import '../../providers/dashboard_provider.dart';
import '../admin/daftar_mahasiswa.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({Key? key}) : super(key: key);

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  late Future<Dashboard> dashboardFuture;

  @override
  void initState() {
    super.initState();
    dashboardFuture = DashboardProvider().fetchDashboard();
  }

  void _refreshDashboardData() {
    setState(() {
      dashboardFuture = DashboardProvider().fetchDashboard();
    });
  }

  void _onSyncData() {
    Navigator.pop(context); // Tutup drawer lebih awal
    print('Melakukan sinkronisasi data...');
    _refreshDashboardData();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sinkronisasi data berhasil!')),
    );
  }

  void _onLogout() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Anda telah berhasil logout.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text("Dashboard Admin",
            style: TextStyle(color: Colors.white)),
        elevation: 0,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(LucideIcons.user,
                        size: 30, color: Colors.deepPurple),
                  ),
                  SizedBox(height: 10),
                  Text('Admin Panel',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  Text('admin@example.com',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(LucideIcons.refreshCcw),
              title: const Text('Refresh Data'),
              onTap: () {
                Navigator.pop(context);
                _refreshDashboardData();
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_sync),
              title: const Text('Sinkronisasi Data'),
              onTap: _onSyncData,
            ),
            ListTile(
              leading: const Icon(LucideIcons.users),
              title: const Text('Kelola Mahasiswa'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DaftarMahasiswa()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(LucideIcons.logOut),
              title: const Text('Logout'),
              onTap: _onLogout,
            ),
          ],
        ),
      ),
      body: FutureBuilder<Dashboard>(
        future: dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          } else if (!snapshot.hasData) {
            return _buildError("Data tidak ditemukan. Silakan coba lagi.");
          }

          final data = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _DashboardCard(
                      icon: LucideIcons.users,
                      title: "Total Mahasiswa",
                      value: "${data.totalMahasiswa}",
                      color: Colors.blue,
                      width: _cardWidth(screenSize)),
                  _DashboardCard(
                      icon: LucideIcons.bookOpen,
                      title: "Jumlah Jurusan",
                      value: "${data.totalJurusan}",
                      color: Colors.green,
                      width: _cardWidth(screenSize)),
                  _DashboardCard(
                      icon: LucideIcons.userCheck,
                      title: "Sudah Diverifikasi",
                      value: "${data.sudahVerifikasi}",
                      color: Colors.orange,
                      width: _cardWidth(screenSize)),
                  _DashboardCard(
                      icon: LucideIcons.userX,
                      title: "Belum Diverifikasi",
                      value: "${data.belumVerifikasi}",
                      color: Colors.red,
                      width: _cardWidth(screenSize)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Gagal memuat data: $message',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refreshDashboardData,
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

  double _cardWidth(Size screenSize) {
    return (screenSize.width / 2) - 24 > 200
        ? (screenSize.width / 2) - 24
        : screenSize.width - 32;
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final double width;

  const _DashboardCard(
      {required this.icon,
      required this.title,
      required this.value,
      required this.color,
      required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 120, maxWidth: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 12),
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
