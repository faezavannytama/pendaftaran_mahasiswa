// routes/app_routes.dart

abstract class AppRoutes {
  // 🔐 Auth
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  // 🎓 Mahasiswa
  static const dashboardMahasiswa = '/dashboard-mahasiswa';
  static const pendaftaranForm = '/pendaftaran-form';
  static const profile = '/profile';

  // 🧑‍💼 Admin
  static const dashboardAdmin = '/dashboard-admin';
  static const daftarMahasiswa = '/daftar-mahasiswa';
  static const verifikasi = '/verifikasi';
}
