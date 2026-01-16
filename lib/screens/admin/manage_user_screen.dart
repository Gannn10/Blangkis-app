import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class ManageUserScreen extends StatefulWidget {
  const ManageUserScreen({super.key});

  @override
  State<ManageUserScreen> createState() => _ManageUserScreenState();
}

class _ManageUserScreenState extends State<ManageUserScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // --- 1. AMBIL DATA USER ---
  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('profiles')
          .select('id, email, role, created_at')
          .order('created_at', ascending: false);

      setState(() {
        _users = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error load users: $e");
      setState(() => _isLoading = false);
    }
  }

  // --- 2. UPDATE ROLE ---
  Future<void> _updateRole(String userId, String newRole) async {
    try {
      await _supabase.from('profiles').update({'role': newRole}).eq('id', userId);
      Fluttertoast.showToast(msg: "Role berhasil diubah!", backgroundColor: Colors.green, textColor: Colors.white);
      _loadUsers();
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal update role: $e", backgroundColor: Colors.red);
    }
  }

  // --- 3. PAKSA GANTI PASSWORD (VIA RPC SQL) ---
  Future<void> _forceChangePassword(String userId, String newPassword) async {
    try {
      // Memanggil fungsi SQL yang tadi kita buat di Supabase
      await _supabase.rpc('admin_ganti_password', params: {
        'target_user_id': userId,
        'password_baru': newPassword,
      });

      Fluttertoast.showToast(
        msg: "Password berhasil diganti secara paksa!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Gagal ganti password. Pastikan SQL sudah dijalankan! Error: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        timeInSecForIosWeb: 5,
      );
    }
  }

  // --- 4. DIALOG EDIT LENGKAP ---
  void _showEditDialog(Map<String, dynamic> user) {
    String selectedRole = user['role'] ?? 'user';
    final email = user['email'] ?? '';
    final passController = TextEditingController(); // Controller Password Baru

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edit User"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Email: $email", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // --- BAGIAN UBAH ROLE ---
                  const Text("Ubah Role:", style: TextStyle(color: Colors.grey)),
                  RadioListTile<String>(
                    title: const Text("User Biasa"),
                    value: 'user',
                    groupValue: selectedRole,
                    onChanged: (v) => setStateDialog(() => selectedRole = v!),
                  ),
                  RadioListTile<String>(
                    title: const Text("Admin"),
                    value: 'admin',
                    groupValue: selectedRole,
                    onChanged: (v) => setStateDialog(() => selectedRole = v!),
                  ),
                  
                  const Divider(thickness: 2),
                  
                  // --- BAGIAN GANTI PASSWORD (MANUAL) ---
                  const Text("Ganti Password User:", style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passController,
                    decoration: const InputDecoration(
                      labelText: "Password Baru",
                      hintText: "Masukkan password baru...",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.key),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text("*Isi jika ingin mereset password user ini.", style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
              ElevatedButton(
                onPressed: () async {
                  // 1. Update Role jika berubah
                  if (selectedRole != user['role']) {
                    await _updateRole(user['id'], selectedRole);
                  }

                  // 2. Update Password jika diisi
                  if (passController.text.isNotEmpty) {
                    if (passController.text.length < 6) {
                      Fluttertoast.showToast(msg: "Password minimal 6 karakter!");
                      return;
                    }
                    await _forceChangePassword(user['id'], passController.text.trim());
                  }

                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white),
                child: const Text("Simpan Perubahan"),
              ),
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola User'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text('Belum ada user.'))
              : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    final isAdmin = user['role'] == 'admin';
                    final date = user['created_at'] != null 
                        ? DateFormat('dd MMM yyyy').format(DateTime.parse(user['created_at']))
                        : '-';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAdmin ? Colors.red.shade100 : Colors.blue.shade100,
                          child: Icon(isAdmin ? Icons.security : Icons.person, color: isAdmin ? Colors.red : Colors.blue),
                        ),
                        title: Text(
                          user['email'] ?? 'No Email',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Role: ${user['role']?.toUpperCase()} • Join: $date"),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_square, color: Colors.brown),
                          onPressed: () => _showEditDialog(user),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}