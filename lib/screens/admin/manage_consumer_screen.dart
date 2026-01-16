import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManageConsumerScreen extends StatefulWidget {
  const ManageConsumerScreen({super.key});

  @override
  State<ManageConsumerScreen> createState() => _ManageConsumerScreenState();
}

class _ManageConsumerScreenState extends State<ManageConsumerScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _consumers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConsumers();
  }

  // --- READ ---
  Future<void> _loadConsumers() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('konsumen')
          .select()
          .order('id', ascending: true);

      setState(() {
        _consumers = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal memuat: $e");
      setState(() => _isLoading = false);
    }
  }

  // --- DELETE ---
  Future<void> _deleteConsumer(int id) async {
    try {
      await _supabase.from('konsumen').delete().eq('id', id);
      Fluttertoast.showToast(msg: "Data dihapus");
      _loadConsumers();
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal menghapus");
    }
  }

  // --- CREATE / UPDATE ---
  void _showAddEditDialog({Map<String, dynamic>? consumer}) {
    final isEdit = consumer != null;
    final namaCtrl = TextEditingController(text: consumer?['nama_konsumen'] ?? '');
    final emailCtrl = TextEditingController(text: consumer?['email'] ?? '');
    final telpCtrl = TextEditingController(text: consumer?['telepon'] ?? '');
    final alamatCtrl = TextEditingController(text: consumer?['alamat'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Konsumen' : 'Tambah Konsumen'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap *')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: telpCtrl, decoration: const InputDecoration(labelText: 'Telepon')),
              TextField(controller: alamatCtrl, decoration: const InputDecoration(labelText: 'Alamat')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (namaCtrl.text.isEmpty) {
                Fluttertoast.showToast(msg: "Nama wajib diisi!");
                return;
              }
              final data = {
                'nama_konsumen': namaCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
                'telepon': telpCtrl.text.trim(),
                'alamat': alamatCtrl.text.trim(),
              };
              try {
                if (isEdit) {
                  await _supabase.from('konsumen').update(data).eq('id', consumer['id']);
                  Fluttertoast.showToast(msg: "Data diupdate!");
                } else {
                  await _supabase.from('konsumen').insert(data);
                  Fluttertoast.showToast(msg: "Data ditambahkan!");
                }
                if (mounted) Navigator.pop(context);
                _loadConsumers();
              } catch (e) {
                Fluttertoast.showToast(msg: "Gagal menyimpan");
              }
            },
            child: Text(isEdit ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Konsumen (Manual)'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _consumers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.person_off, size: 60, color: Colors.grey),
                      SizedBox(height: 10),
                      Text("Tabel Konsumen Kosong (Isi Manual)"),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _consumers.length,
                  itemBuilder: (context, index) {
                    final c = _consumers[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(c['nama_konsumen'][0].toUpperCase())),
                        title: Text(c['nama_konsumen']),
                        subtitle: Text("${c['email']} | ${c['telepon']}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAddEditDialog(consumer: c)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteConsumer(c['id'])),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}