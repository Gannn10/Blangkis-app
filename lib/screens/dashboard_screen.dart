import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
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
import 'package:blangkis_app/screens/menu/history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final ProductService _productService = ProductService();
  double totalJual = 0.0;

  // Warna Tema Konsisten
  final Color _primaryColor = const Color(0xFF5D4037);

  String _formatRupiah(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  void _navigateToPayment() {
    if (totalJual > 0) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PaymentFormScreen(totalTransaksi: totalJual),
        ),
      ).then((_) {
        setState(() => totalJual = 0.0);
      });
    } else {
      Fluttertoast.showToast(
        msg: "Keranjang kosong. Pilih produk dulu!",
        gravity: ToastGravity.CENTER, // Pindah ke tengah biar jelas
        backgroundColor: Colors.orange,
      );
    }
  }

  void _addToTotalJual(double price) {
    setState(() {
      totalJual += price;
    });
    // PERBAIKAN: Pindah ke ATAS (TOP) agar tidak menutupi tombol bayar
    Fluttertoast.showToast(
      msg: "+ ${_formatRupiah(price)}",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP, // <--- PINDAH KE ATAS
      backgroundColor: Colors.green.shade700, // Warna hijau sesuai request
      textColor: Colors.white,
      fontSize: 14,
    );
  }

  void _onMenuItemSelected(String value) async {
    Widget? screen;
    switch (value) {
      case 'call': screen = const CallCenterScreen(); break;
      case 'sms': screen = const SmsCenterScreen(); break;
      case 'maps': screen = const MapsScreen(); break;
      case 'history': screen = const HistoryScreen(); break;
      case 'update': screen = const UpdateUserPasswordScreen(); break;
      case 'logout':
        await _authService.logoutUser();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
        return;
    }
    if (screen != null && mounted) {
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Blangkis', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // MENU DENGAN IKON HAMBURGER (GARIS 3)
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, size: 28), 
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            offset: const Offset(0, 50),
            onSelected: _onMenuItemSelected,
            itemBuilder: (context) => [
              _buildPopupItem('call', 'Call Center', Icons.phone),
              _buildPopupItem('sms', 'SMS Penjual', Icons.sms),
              _buildPopupItem('maps', 'Lokasi Agen', Icons.location_on),
              _buildPopupItem('history', 'Riwayat Belanja', Icons.history),
              _buildPopupItem('update', 'Ganti Password', Icons.lock_reset),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Keluar', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _productService.getProducts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));

                final products = snapshot.data ?? [];
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailScreen(
                                product: product,
                                onAddToCart: _addToTotalJual, 
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                child: Image.network(
                                  product.imageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (c, e, s) => Container(
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatRupiah(product.price),
                                        style: TextStyle(color: _primaryColor, fontWeight: FontWeight.w900),
                                      ),
                                      
                                      // TOMBOL KERANJANG KECIL
                                      InkWell(
                                        onTap: () => _addToTotalJual(product.price),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: _primaryColor.withOpacity(0.1), 
                                            shape: BoxShape.circle
                                          ),
                                          child: Icon(Icons.shopping_cart, size: 20, color: _primaryColor),
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          // FOOTER PEMBAYARAN (Sekarang aman dari notifikasi)
          GestureDetector(
            onTap: _navigateToPayment,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: _primaryColor,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, -2))
                ],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Pembayaran", style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Text(_formatRupiah(totalJual), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text("Bayar Sekarang", style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value, String text, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: _primaryColor, size: 22),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}