import 'package:flutter/material.dart';
import 'package:blangkis_app/screens/login_screen.dart';
import 'package:blangkis_app/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  final _namaController = TextEditingController(); 
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final Color _primaryColor = const Color(0xFF5D4037);

  void _doRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _authService.registerUser(
          _emailController.text.trim(),
          _passwordController.text,
          _namaController.text.trim(), 
        );
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Column(children: [Icon(Icons.check_circle, color: Colors.green, size: 50), SizedBox(height: 10), Text("Registrasi Berhasil")]),
              content: const Text("Akun berhasil dibuat! Silakan login.", textAlign: TextAlign.center),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                    }, 
                    child: const Text("OK, Login Sekarang")
                  ),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: _primaryColor), onPressed: () => Navigator.pop(context)),
        title: Text("Kembali", style: TextStyle(color: _primaryColor, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // --- HEADER ---
                        Image.asset('assets/logo_blangkis.png', width: 90, height: 90),
                        const SizedBox(height: 10),
                        Text("Monggo Daftar", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _primaryColor)),
                        Text("Lengkapi data diri anda", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        
                        const SizedBox(height: 25), // Jarak ke Form
                        
                        // --- FORM ---
                        _buildInput(_namaController, 'Nama Lengkap', Icons.person_outline, false),
                        const SizedBox(height: 12),
                        _buildInput(_emailController, 'Email', Icons.email_outlined, false, isEmail: true),
                        const SizedBox(height: 12),
                        _buildInput(_passwordController, 'Password', Icons.lock_outline, true),
                        const SizedBox(height: 12),
                        _buildInput(_confirmPasswordController, 'Ulangi Password', Icons.lock_clock_outlined, true, isConfirm: true),
                        
                        const SizedBox(height: 25),

                        // --- TOMBOL DAFTAR ---
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _doRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isLoading 
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('DAFTAR SEKARANG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        
                        // --- SPACER (Dorong footer ke bawah) ---
                        const Spacer(),

                        // --- FOOTER ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Sudah punya akun? ", style: TextStyle(color: Colors.grey[600])),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Text("Masuk disini", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      ),
    );
  }

  // Helper Widget agar kodingan pendek
  Widget _buildInput(TextEditingController controller, String label, IconData icon, bool obscure, {bool isEmail = false, bool isConfirm = false}) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF5D4037)),
        filled: true,
        fillColor: Colors.grey[50],
        isDense: true, // Compact mode
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF5D4037), width: 1.5)),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) return '$label wajib diisi';
        if (isEmail && !val.contains('@')) return 'Email tidak valid';
        if (obscure && !isConfirm && val.length < 6) return 'Minimal 6 karakter';
        if (isConfirm && val != _passwordController.text) return 'Password tidak sama';
        return null;
      },
    );
  }
}