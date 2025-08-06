import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:pendaftaran_mahasiswa/providers/auth_provider.dart';
import '../../../routes/app_routes.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.blue,
      ),
    );
  }

  Future<void> _registerUser() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // ✅ Validasi frontend
    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showSnackbar("Semua field wajib diisi.", isError: true);
      return;
    }

    if (password.length < 6) {
      _showSnackbar("Password minimal 6 karakter.", isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showSnackbar("Konfirmasi password tidak cocok.", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final result =
        await Provider.of<AuthProvider>(context, listen: false).register({
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': confirmPassword,
      'role': 'mahasiswa',
    });

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnackbar("Pendaftaran berhasil, silakan login.");
      Get.offNamed(AppRoutes.login);
    } else {
      final message = _parseError(result);
      _showSnackbar(message, isError: true);
    }
  }

  String _parseError(Map<String, dynamic> result) {
    if (result.containsKey('errors')) {
      final errors = result['errors'] as Map<String, dynamic>;
      return errors.values
          .map((e) => e is List ? e[0] : e.toString())
          .join('\n');
    }
    return result['message'] ?? 'Pendaftaran gagal.';
  }

  Widget _buildTextField(
    TextEditingController controller,
    IconData icon,
    String hint, {
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_add_alt_1,
                      size: 60, color: Colors.blue),
                ),
                const SizedBox(height: 30),
                const Text(
                  "Create Account",
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Sign up to get started with our app",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 40),
                _buildTextField(
                    _nameController, Icons.person_outline, "Full Name"),
                const SizedBox(height: 15),
                _buildTextField(
                    _emailController, Icons.email_outlined, "Email"),
                const SizedBox(height: 15),
                _buildTextField(
                    _passwordController, Icons.lock_outline, "Password",
                    isPassword: true),
                const SizedBox(height: 15),
                _buildTextField(_confirmPasswordController, Icons.lock_reset,
                    "Confirm Password",
                    isPassword: true),
                const SizedBox(height: 25),
                _isLoading
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _registerUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            "Register",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? ",
                        style: TextStyle(color: Colors.grey)),
                    GestureDetector(
                      onTap: () => Get.offNamed(AppRoutes.login),
                      child: const Text(
                        "Sign In",
                        style: TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
