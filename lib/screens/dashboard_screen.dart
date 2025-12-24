import 'package:flutter/material.dart';
import 'package:blangkis_app/services/product_service.dart';
import 'package:blangkis_app/models/product_model.dart';
import 'package:blangkis_app/screens/product_detail_screen.dart';
import 'package:blangkis_app/screens/payment_form_screen.dart';
import 'package:blangkis_app/services/auth_service.dart';
import 'package:blangkis_app/screens/login_screen.dart'; 
import 'package:blangkis_app/screens/menu/call_center_screen.dart'; 
import 'package:blangkis_app/screens/menu/sms_center_screen.dart'; 
import 'package:blangkis_app/screens/menu/maps_screen.dart'; 
import 'package:blangkis_app/screens/menu/update_user_password_screen.dart'; 

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService(); 
  List<Product> products = ProductService.getProducts(); 
  double totalJual = 0.0; 

  // proses penjualan 
  void _addToTotalJual(double price) {
    setState(() {
      totalJual += price;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Produk ditambahkan! Total: Rp ${totalJual.toStringAsFixed(2)}')),
    );
  }

  //  Total Penjualan form pembayaran
  void _navigateToPayment() {
    if (totalJual > 0) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PaymentFormScreen(totalTransaksi: totalJual), 
        ),
      ).then((_) {
        setState(() {
          totalJual = 0.0;
        });
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Total Penjualan masih nol. Silakan tambahkan produk.')),
      );
    }
  }

  void _onMenuItemSelected(String value) async {
    Widget? screen;
    switch (value) {
      case 'call':
        screen = const CallCenterScreen();
        break;
      case 'sms':
        screen = const SmsCenterScreen();
        break;
      case 'maps':
        screen = const MapsScreen();
        break;
      case 'update':
        screen = const UpdateUserPasswordScreen();
        break;
      case 'logout': 
        await _authService.logoutUser(); 
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Anda berhasil Logout.')),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (Route<dynamic> route) => false, 
          );
        }
        return; 
        
      default:
        return;
    }
    
    // menu lainnya
    if (screen != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Produk Blangkis'),
  
        backgroundColor: const Color.fromARGB(237, 94, 44, 0), 
        foregroundColor: Colors.white, 
        actions: [
          // Menu kanan atas 
          PopupMenuButton<String>(
            onSelected: _onMenuItemSelected, 
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              
              const PopupMenuItem<String>(value: 'call', child: Text('Call Center')), 
              const PopupMenuItem<String>(value: 'sms', child: Text('SMS Center')), 
              const PopupMenuItem<String>(value: 'maps', child: Text('Lokasi/Maps')), 
              const PopupMenuItem<String>(value: 'update', child: Text('Update User & Password')), 
              const PopupMenuDivider(), 
              const PopupMenuItem<String>(value: 'logout', child: Text('Logout', style: TextStyle(color: Colors.red))), 
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // Dashboard katalog produk 
          GridView.builder(
            padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 10.0, bottom: 80.0), 
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, 
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              childAspectRatio: 0.75,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Area Gambar Produk (Aksi: menambah Total Jual)
                    Expanded(
                      child: InkWell(
                        onTap: () => _addToTotalJual(product.price), 
                        child: Container(
                          color: Colors.grey.shade200, 
                          child: product.imageUrl.isNotEmpty 
                              ? Image.asset(
                                  product.imageUrl, // Menampilkan gambar dari asset
                                  fit: BoxFit.cover,
                                )
                              : const Center(child: Icon(Icons.error, color: Colors.red)), // Placeholder
                        ),
                      ),
                    ),
                    // Area Nama Produk (Aksi: melihat Deskripsi)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              // Tampilkan deskripsi produk
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailScreen(product: product),
                                ),
                              );
                            },
                            child: Text(
                              product.name, 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          Text('Rp ${product.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)), 
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Bagian total penjualana
          Align(
            alignment: Alignment.bottomCenter,
            child: InkWell(
              onTap: _navigateToPayment, 
              child: Container(
                padding: const EdgeInsets.all(15.0),
                width: double.infinity,
                color: const Color.fromARGB(255, 145, 97, 0), 
                child: Text(
                  'Total Penjualan: Rp ${totalJual.toStringAsFixed(2)}', 
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}