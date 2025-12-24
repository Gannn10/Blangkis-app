import '../models/product_model.dart';

class ProductService {
  static final List<Product> _products = [
    Product(
      id: 1,
      name: 'Blangkon Jawa Motif A', 
      price: 100000, 
      description: 'Blangkon Jawa premium dengan motif tradisional A.', 
      imageUrl: 'assets/blangkon_jawa.png', 
    ),
    Product(
      id: 2,
      name: 'Blangkon Jawa Motif B',
      price: 80000,
      description: 'Blangkon Jawa elegan dengan motif modern B.',
      imageUrl: 'assets/blangkon_jawa2.png',
    ),
    Product(
      id: 3,
      name: 'Blangkon Yogyakarta Motif A',
      price: 110000,
      description: 'Blangkon Yogyakarta elegan dengan motif modern A.',
      imageUrl: 'assets/blangkon_jogja.png',
    ),
    Product(
      id: 4,
      name: 'Blangkon Yogyakarta Motif B',
      price: 90000,
      description: 'Blangkon Yogyakarta elegan dengan motif modern B.',
      imageUrl: 'assets/blangkon_jogja2.png',
    ),
    Product(
      id: 5,
      name: 'Blangkon Solo Motif A',
      price: 110000,
      description: 'Blangkon Solo elegan dengan motif modern B.',
      imageUrl: 'assets/blangkon_solo.png',
    ),
    Product(
      id: 6,
      name: 'Blangkon Solo Motif B',
      price: 120000,
      description: 'Blangkon Solo elegan dengan motif modern B.',
      imageUrl: 'assets/blangkon_solo2.png',
    ),
  ];

  static List<Product> getProducts() {
    return _products;
  }
}