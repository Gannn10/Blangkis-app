import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class ProductService {
  final _supabase = Supabase.instance.client;

  // READ: Ambil produk tanpa 'created_at'
  Future<List<Product>> getProducts() async {
    final response = await _supabase.from('produk').select();
    return response.map((item) => Product.fromMap(item)).toList();
  }

  // CREATE & UPDATE
  Future<void> saveProduct(Product product) async {
    final data = product.toMap();
    if (product.id == null) {
      await _supabase.from('produk').insert(data);
    } else {
      await _supabase.from('produk').update(data).match({'id': product.id!});
    }
  }

  // DELETE
  Future<void> deleteProduct(int id) async {
    await _supabase.from('produk').delete().match({'id': id});
  }
}