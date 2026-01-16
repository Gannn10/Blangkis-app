import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatelessWidget {
  final Map<String, dynamic> pesanan;

  const OrderDetailScreen({super.key, required this.pesanan});

  String _formatRupiah(num value) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (e) {
      return isoDate.split('T')[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalHarga = (pesanan['total_harga'] as num?) ?? 0;
    final ongkir = (pesanan['ongkir'] as num?) ?? 0;
    final subtotal = totalHarga - ongkir;

    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Pesanan #${pesanan['id'] ?? '-'}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tanggal: ${_formatDate(pesanan['created_at'].toString())}",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Status: ${pesanan['status'] ?? 'Pending'}",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: (pesanan['status'] == 'Lunas' ? Colors.green : Colors.orange),
                    ),
                  ),
                  const Divider(height: 32),
                  Text(
                    "Items: ${pesanan['items'] ?? 'Produk Blangkon'}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Subtotal", style: TextStyle(fontSize: 16)),
                      Text(_formatRupiah(subtotal), style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Ongkir", style: TextStyle(fontSize: 16)),
                      Text(_formatRupiah(ongkir), style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Bayar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(
                        _formatRupiah(totalHarga),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ],
                  ),
                  if (pesanan['bukti_bayar_url'] != null) ...[
                    const Divider(height: 32),
                    const Text("Bukti Pembayaran:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SelectableText(pesanan['bukti_bayar_url']),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}