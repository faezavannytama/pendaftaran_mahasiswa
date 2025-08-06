import 'package:get/get.dart';

// 🔐 Auth Pages
import '../ui/auth/splash_page.dart';
import '../ui/auth/login_page.dart';
import '../ui/auth/register_page.dart';

// 🎓 Mahasiswa Pages
import '../ui/mahasiswa/dashboard_mahasiswa.dart';
import '../ui/mahasiswa/pendaftaran_form.dart';
import '../ui/mahasiswa/profile_page.dart';

// 🧑‍💼 Admin Pages
import '../ui/admin/dashboard_admin.dart';
import '../ui/admin/daftar_mahasiswa.dart';
import '../ui/admin/verifikasi_page.dart';

import 'app_routes.dart';

class AppPages {
  static final List<GetPage> pages = [
    // --- 🔐 AUTH ROUTES ---
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
    ),

    // --- 🎓 MAHASISWA ROUTES ---
    GetPage(
      name: AppRoutes.dashboardMahasiswa,
      page: () => const DashboardMahasiswa(),
    ),
    GetPage(
      name: AppRoutes.pendaftaranForm,
      page: () => const PendaftaranForm(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
    ),

    // --- 🧑‍💼 ADMIN ROUTES ---
    GetPage(
      name: AppRoutes.dashboardAdmin,
      page: () => const DashboardAdmin(),
    ),
    GetPage(
      name: AppRoutes.daftarMahasiswa,
      page: () => const DaftarMahasiswa(),
    ),
    GetPage(
      name: AppRoutes.verifikasi,
      page: () => const VerifikasiPage(),
    ),
  ];
}
