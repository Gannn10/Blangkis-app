import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class ManageProductScreen extends StatefulWidget {
  const ManageProductScreen({super.key});

  @override
  State<ManageProductScreen> createState() => _ManageProductScreenState();
}

class _ManageProductScreenState extends State<ManageProductScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('produk')
          .select()
          .order('id', ascending: true);

      setState(() {
        _products = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal memuat produk: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct(int id) async {
    try {
      await _supabase.from('produk').delete().eq('id', id);
      Fluttertoast.showToast(msg: "Produk berhasil dihapus");
      _loadProducts();
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal menghapus produk");
    }
  }

  void _showAddEditDialog({Map<String, dynamic>? product}) {
    final isEdit = product != null;
    final namaCtrl = TextEditingController(text: product?['nama'] ?? '');
    final descCtrl = TextEditingController(text: product?['deskripsi'] ?? '');
    final hargaCtrl = TextEditingController(text: product?['harga']?.toString() ?? '');
    final gambarCtrl = TextEditingController(text: product?['gambar_url'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Produk *'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              TextField(
                controller: hargaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga *'),
              ),
              TextField(
                controller: gambarCtrl,
                decoration: const InputDecoration(labelText: 'URL Gambar (opsional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (namaCtrl.text.isEmpty || hargaCtrl.text.isEmpty) {
                Fluttertoast.showToast(msg: "Nama dan harga wajib diisi!");
                return;
              }

              final data = {
                'nama': namaCtrl.text.trim(),
                'deskripsi': descCtrl.text.trim(),
                'harga': double.tryParse(hargaCtrl.text) ?? 0,
                'gambar_url': gambarCtrl.text.trim().isEmpty ? null : gambarCtrl.text.trim(),
              };

              try {
                if (isEdit) {
                  await _supabase.from('produk').update(data).eq('id', product['id']);
                  Fluttertoast.showToast(msg: "Produk berhasil diupdate!");
                } else {
                  await _supabase.from('produk').insert(data);
                  Fluttertoast.showToast(msg: "Produk berhasil ditambahkan!");
                }
                if (mounted) Navigator.pop(context);
                _loadProducts();
              } catch (e) {
                Fluttertoast.showToast(msg: "Gagal menyimpan produk");
              }
            },
            child: Text(isEdit ? 'Update' : 'Tambah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Produk'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('Belum ada produk di database.'))
              : ListView.builder(
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: p['gambar_url'] != null && p['gambar_url'].toString().isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  p['gambar_url'],
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                                ),
                              )
                            : const Icon(Icons.image, size: 60),
                        title: Text(p['nama'] ?? 'Tanpa Nama'),
                        subtitle: Text(_currencyFormat.format(p['harga'] ?? 0)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showAddEditDialog(product: p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteProduct(p['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}