class Product {
  final int? id; // Nullable untuk produk baru yang belum punya ID
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final int stok;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    this.stok = 0,
  });

  // Konversi dari JSON Supabase ke Object
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['nama'] ?? '',
      price: (map['harga'] as num).toDouble(),
      description: map['deskripsi'] ?? '',
      imageUrl: map['gambar_url'] ?? '',
      stok: map['stok'] ?? 0,
    );
  }

  // Konversi dari Object ke Map untuk disimpan di database
  Map<String, dynamic> toMap() {
    return {
      'nama_produk': name,
      'harga': price,
      'deskripsi': description,
      'gambar_url': imageUrl,
      'stok': stok,
    };
  }
}