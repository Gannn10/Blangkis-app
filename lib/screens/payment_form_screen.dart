import 'package:flutter/material.dart';

class PaymentFormScreen extends StatefulWidget {
  final double totalTransaksi;
  const PaymentFormScreen({super.key, required this.totalTransaksi}); //

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final TextEditingController _jumlahBayarController = TextEditingController();
  double _kembalian = 0.0;

  void _hitungKembalian(String value) {
    final double? jumlahBayar = double.tryParse(value); //
    if (jumlahBayar != null && jumlahBayar >= widget.totalTransaksi) {
      setState(() {
        _kembalian = jumlahBayar - widget.totalTransaksi; //
      });
    } else {
      setState(() {
        _kembalian = 0.0;
      });
    }
  }

  void _prosesPembayaran() {
    final double? jumlahBayar = double.tryParse(_jumlahBayarController.text);
    if (jumlahBayar == null || jumlahBayar < widget.totalTransaksi) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah Pembayaran tidak mencukupi.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pembayaran Sukses! Kembalian: Rp ${_kembalian.toStringAsFixed(2)}')),
    );

    Navigator.of(context).pop(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')), 
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Total Transaksi:', style: TextStyle(fontSize: 18)), 
            Text(
              'Rp ${widget.totalTransaksi.toStringAsFixed(2)}', 
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _jumlahBayarController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Pembayaran (Rp)', 
                hintText: 'Masukkan jumlah uang tunai', 
                border: OutlineInputBorder(),
              ),
              onChanged: _hitungKembalian,
            ),
            const SizedBox(height: 20),
            const Text('Kembalian:', style: TextStyle(fontSize: 18)),
            Text(
              'Rp ${_kembalian.toStringAsFixed(2)}', 
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _prosesPembayaran,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.green.shade700,
                ),
                child: const Text('Proses Pembayaran', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(), //
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.red.shade700,
                ),
                child: const Text('Kembali', style: TextStyle(fontSize: 18, color: Colors.white)), //
              ),
            ),
          ],
        ),
      ),
    );
  }
}