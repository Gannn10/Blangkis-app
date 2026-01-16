import 'package:flutter/material.dart';
import 'package:blangkis_app/services/auth_service.dart';

class UpdateUserPasswordScreen extends StatefulWidget {
  const UpdateUserPasswordScreen({super.key});

  @override
  State<UpdateUserPasswordScreen> createState() => _UpdateUserPasswordScreenState();
}

class _UpdateUserPasswordScreenState extends State<UpdateUserPasswordScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _emailDisplayController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentData(); 
  }

  // Membaca data profil yang sudah tersimpan di metadata
  void _loadCurrentData() {
    final user = _authService.currentUser;
    if (user != null) {
      setState(() {
        _emailDisplayController.text = user.email ?? '';
        // Load data dari metadata jika tersedia
        _namaController.text = user.userMetadata?['full_name'] ?? '';
        _alamatController.text = user.userMetadata?['address'] ?? '';
      });
    }
  }

  void _doUpdate() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // 1. Update Password jika diisi
        if (_passwordController.text.isNotEmpty) {
          if (_passwordController.text.length < 6) throw 'Password minimal 6 karakter';
          await _authService.updatePassword(_passwordController.text);
        }
        
        // 2. Simpan Nama & Alamat ke Metadata Supabase
        await _authService.updateUserData(
          _namaController.text.trim(), 
          _alamatController.text.trim()
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal Update: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }
  
  @override
  void dispose() {
    _emailDisplayController.dispose();
    _passwordController.dispose();
    _namaController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update User & Password'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _emailDisplayController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email Akun (Tidak bisa diubah)',
                  filled: true,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 25),
              
              const Text("PENGATURAN PROFIL", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
              const Divider(),
              
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (val) => val!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _alamatController,
                decoration: const InputDecoration(
                  labelText: 'Alamat Pengiriman',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
              ),
              const SizedBox(height: 25),

              const Text("KEAMANAN", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
              const Divider(),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Ganti Password Baru',
                  hintText: 'Kosongkan jika tidak ingin ganti',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_reset),
                ),
              ),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _isLoading ? null : _doUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('SIMPAN SEMUA PERUBAHAN', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}