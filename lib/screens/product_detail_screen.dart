import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:blangkis_app/models/product_model.dart';
import 'package:intl/intl.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  
  // --- TAMBAHAN PENTING: Kabel penghubung ke Dashboard ---
  final Function(double) onAddToCart; 

  const ProductDetailScreen({
    super.key, 
    required this.product,
    required this.onAddToCart, // Wajib diisi saat dipanggil
  });

  String _formatRupiah(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  void _tambahKeKeranjang(BuildContext context) {
    // 1. Jalankan fungsi update harga punya Dashboard
    onAddToCart(product.price); 

    // 2. Tampilkan Notifikasi
    Fluttertoast.showToast(
      msg: "Sukses! ${product.name} masuk keranjang.",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      backgroundColor: Colors.green.shade700,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Warna Tema Coklat Blangkon
    final Color primaryColor = const Color(0xFF5D4037);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // --- GAMBAR PRODUK ---
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.grey.shade200,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  product.imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(child: CircularProgressIndicator(color: primaryColor));
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image, size: 50, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('Gambar tidak tersedia', style: TextStyle(color: Colors.grey)),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 25),
            
            // --- NAMA & HARGA ---
            Text(
              product.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _formatRupiah(product.price),
              style: TextStyle(fontSize: 22, color: primaryColor, fontWeight: FontWeight.w800),
            ),
            const Divider(height: 40, thickness: 1.5),
            
            // --- DESKRIPSI ---
            const Text(
              'Deskripsi Produk:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                product.description,
                style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 80), // Jarak aman agar tidak tertutup tombol
          ],
        ),
      ),
      
      // --- TOMBOL TAMBAH KERANJANG (Floating) ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () => _tambahKeKeranjang(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text(
            'Tambah ke Keranjang',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}