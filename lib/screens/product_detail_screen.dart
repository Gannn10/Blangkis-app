import 'package:flutter/material.dart';
import 'package:blangkis_app/models/product_model.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: const Color.fromARGB(237, 94, 44, 0), 
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              height: 250, 
              width: double.infinity,
              color: Colors.grey.shade300,
              child: product.imageUrl.isNotEmpty
                  ? Image.asset(
                      product.imageUrl, 
                      fit: BoxFit.cover, 
                    )
                  : const Center(child: Text('Gambar Produk Tidak Ditemukan')), // Placeholder jika URL kosong
            ),
   

            const SizedBox(height: 20),
            Text(
              product.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Harga: Rp ${product.price.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, color: Colors.green),
            ),
            const Divider(),
            const Text(
              'Deskripsi Produk:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            Text(
              product.description, 
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}