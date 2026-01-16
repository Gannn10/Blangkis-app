import 'package:flutter/material.dart';
import 'package:blangkis_app/services/pesanan_service.dart';
import 'package:intl/intl.dart';
import 'package:blangkis_app/screens/order_detail_screen.dart'; // Sesuaikan path jika perlu, misal: 'screens/order_detail_screen.dart'

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final PesananService _pesananService = PesananService();
  late Future<List<Map<String, dynamic>>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _historyFuture = _pesananService.getPesananHistory();
  }

  // Format tanggal dari created_at (ISO string) ke format Indonesia
  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return 'Tanggal tidak valid';
    }
  }

  // Format rupiah
  String _formatRupiah(num amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("History Belanja"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _loadHistory(); // Refresh manual
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text("Gagal memuat riwayat: ${snapshot.error}"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() => _loadHistory()),
                    child: const Text("Coba Lagi"),
                  ),
                ],
              ),
            );
          }

          // Empty state
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Belum ada riwayat belanja",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final historyData = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: historyData.length,
            itemBuilder: (context, index) {
              final data = historyData[index];
              final total = (data['total_harga'] as num?) ?? 0;
              final items = (data['items'] as String?) ?? 'Produk Blangkon';
              final status = (data['status'] as String?) ?? 'Pending';
              final date = _formatDate(data['created_at'].toString());

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: status == 'Lunas' ? Colors.green : Colors.orange,
                    child: const Icon(
                      Icons.receipt_long,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    items,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text("Tanggal: $date\nStatus: $status"),
                  trailing: Text(
                    _formatRupiah(total),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.green,
                    ),
                  ),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderDetailScreen(pesanan: data),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}