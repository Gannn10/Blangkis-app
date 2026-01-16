import 'package:flutter/material.dart';
import 'package:blangkis_app/screens/login_screen.dart';
import 'package:blangkis_app/services/auth_service.dart';

// --- IMPORT MENU ---
import 'manage_product_screen.dart';
import 'manage_user_screen.dart';      
import 'sales_report_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel Blangkis'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logoutUser();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            // 1. KELOLA PRODUK
            _buildMenuCard(
              context,
              'Kelola Produk',
              Icons.inventory_2,
              Colors.orange,
              const ManageProductScreen(),
            ),
            
            // 2. KELOLA USER (Ini yang Anda butuhkan)
            _buildMenuCard(
              context,
              'Kelola User',
              Icons.manage_accounts, 
              Colors.indigo,
              const ManageUserScreen(), 
            ),
            
            // 3. LAPORAN GLOBAL
            _buildMenuCard(
              context,
              'Laporan Global',
              Icons.public,
              Colors.green,
              const SalesReportScreen(isGlobal: true),
            ),
            
            // 4. LAPORAN PERIODIK
            _buildMenuCard(
              context,
              'Laporan Periodik',
              Icons.date_range,
              Colors.red,
              const SalesReportScreen(isGlobal: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, Widget page) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}