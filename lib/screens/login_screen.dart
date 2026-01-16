import 'package:blangkis_app/screens/admin/admin_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:blangkis_app/screens/dashboard_screen.dart';
import 'package:blangkis_app/screens/register_screen.dart';
import 'package:blangkis_app/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final Color _primaryColor = const Color(0xFF5D4037); // Coklat Tua

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  void _checkSession() {
    _authService.authStateChanges.listen((user) {
      if (user != null && mounted) {
        final role = user.userMetadata?['role'] as String? ?? 'user';
        
        Fluttertoast.showToast(
          msg: "Sugeng Rawuh, ${user.email}!",
          gravity: ToastGravity.TOP,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );

        if (role == 'admin') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const AdminDashboard()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        }
      }
    });
  }

  void _doLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _authService.loginUser(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Email atau password salah!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _doGoogleLogin() async {
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.blangkis://login-callback',
      );
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal login Google: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder digunakan agar kita tahu tinggi layar HP
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            // ConstrainedBox memaksa konten minimal setinggi layar
            // Jadi kalau layarnya besar, dia akan memenuhi layar (Pas).
            // Kalau keyboard muncul, dia tetap bisa discroll.
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // --- JARAK ATAS ---
                        const SizedBox(height: 40),

                        // --- HEADER ---
                        Center(
                          child: Image.asset(
                            'assets/logo_blangkis.png',
                            width: 120, 
                            height: 120,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Sugeng Rawuh!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: _primaryColor,
                          ),
                        ),
                        Text(
                          "Silakan masuk untuk mulai berbelanja",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                        
                        const SizedBox(height: 30), // Jarak ke Form

                        // --- FORM INPUT ---
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration('Email', Icons.email_outlined),
                          validator: (value) => value!.isEmpty ? 'Email wajib diisi' : null,
                        ),
                        const SizedBox(height: 15),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: _inputDecoration('Password', Icons.lock_outline),
                          validator: (value) => value!.isEmpty ? 'Password wajib diisi' : null,
                        ),
                        
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Fluttertoast.showToast(msg: "Segera hadir!"), 
                            child: Text("Lupa Password?", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                          ),
                        ),

                        // --- TOMBOL LOGIN ---
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _doLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('MASUK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // --- GOOGLE ---
                        const Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.all(8), child: Text("atau")), Expanded(child: Divider())]),
                        const SizedBox(height: 20),
                        
                        SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _doGoogleLogin,
                            icon: const Icon(Icons.g_mobiledata, color: Colors.red, size: 28),
                            label: const Text("Google", style: TextStyle(color: Colors.black87)),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),

                        // --- SPACER (Mendorong elemen bawah ke dasar layar) ---
                        const Spacer(),

                        // --- FOOTER ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Belum punya akun?", style: TextStyle(color: Colors.grey[600])),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const RegisterScreen()));
                              },
                              child: Text('Daftar Sekarang', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10), // Jarak aman bawah
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Helper Style Input
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _primaryColor),
      filled: true,
      fillColor: Colors.grey[50],
      isDense: true, // Membuat input lebih compact
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _primaryColor, width: 1.5)),
    );
  }
}