import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:midtrans_sdk/midtrans_sdk.dart';
import 'payment_web_screen.dart'; 
import 'package:blangkis_app/screens/dashboard_screen.dart'; // Pastikan import dashboard ada

class PaymentFormScreen extends StatefulWidget {
  final double totalTransaksi;
  const PaymentFormScreen({super.key, required this.totalTransaksi});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _alamatController = TextEditingController();
  final _provinsiController = TextEditingController();
  final _kotaController = TextEditingController();
  final _kodePosController = TextEditingController();
  final _beratController = TextEditingController(text: '1000');

  // State Variables
  String _kurir = 'jne';
  double _ongkir = 0.0;
  double _grandTotal = 0.0;
  File? _buktiBayar;
  bool _isLoading = false;
  bool _isSearching = false;

  // RajaOngkir Vars
  String? _selectedWilayahId; 
  List<Map<String, dynamic>> _citySuggestions = [];
  bool _showSuggestions = false;
  
  // List Layanan
  List<dynamic> _layananList = [];
  int _selectedLayananIndex = -1;

  final Dio _dio = Dio();
  final SupabaseClient _supabase = Supabase.instance.client;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _grandTotal = widget.totalTransaksi;
  }

  @override
  void dispose() {
    _alamatController.dispose();
    _provinsiController.dispose();
    _kotaController.dispose();
    _kodePosController.dispose();
    _beratController.dispose();
    super.dispose();
  }

  // --- 1. CARI KECAMATAN ---
  Future<void> _searchCity() async {
    String query = _kotaController.text.trim();
    if (query.length < 3) {
      Fluttertoast.showToast(msg: "Ketik minimal 3 huruf nama kecamatan");
      return;
    }

    setState(() {
      _isSearching = true;
      _citySuggestions = [];
      _showSuggestions = false;
      _selectedWilayahId = null;
    });

    try {
      final apiKey = dotenv.env['KOMERCE_API_KEY'];
      if (apiKey == null) throw Exception("API Key Missing");

      final response = await _dio.get(
        'https://rajaongkir.komerce.id/api/v1/destination/domestic-destination',
        queryParameters: {'search': query, 'limit': '20', 'offset': '0'},
        options: Options(headers: {'key': apiKey, 'Accept': 'application/json'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['data'] != null && (data['data'] as List).isNotEmpty) {
          setState(() {
            _citySuggestions = List<Map<String, dynamic>>.from(data['data']);
            _showSuggestions = true;
          });
          FocusScope.of(context).unfocus(); 
        } else {
          Fluttertoast.showToast(msg: "Wilayah tidak ditemukan.");
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal koneksi: $e");
    } finally {
      setState(() => _isSearching = false);
    }
  }

  // --- 2. HITUNG ONGKIR ---
  Future<void> _hitungOngkir() async {
    if (_selectedWilayahId == null) {
      Fluttertoast.showToast(msg: "Pilih wilayah tujuan dulu!");
      return;
    }

    setState(() {
      _isLoading = true;
      _layananList = [];
      _selectedLayananIndex = -1;
      _ongkir = 0;
      _grandTotal = widget.totalTransaksi;
    });

    try {
      final apiKey = dotenv.env['KOMERCE_API_KEY'];
      int berat = int.tryParse(_beratController.text) ?? 1000;

      final response = await _dio.post(
        'https://rajaongkir.komerce.id/api/v1/calculate/domestic-cost', 
        data: {
          'origin': '5873', // ID Kecamatan Asal (Sesuaikan)
          'destination': _selectedWilayahId, 
          'weight': berat,
          'courier': _kurir,
        },
        options: Options(headers: {'key': apiKey, 'content-type': 'application/x-www-form-urlencoded'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        List rawList = data['data'] ?? [];
        
        setState(() {
          _layananList = rawList;
          _isLoading = false;
        });
      } else {
        throw Exception("Gagal hitung ongkir");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: "Error Ongkir: $e", backgroundColor: Colors.red);
    }
  }

  // --- 3. PROSES PEMBAYARAN MIDTRANS ---
  
  // Upload Bukti (Opsional jika pakai manual transfer)
  Future<String?> _uploadBuktiBayar() async {
    if (_buktiBayar == null) return null;
    try {
      final fileName = 'bukti_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _supabase.storage.from('bukti_bayar').upload(fileName, _buktiBayar!);
      return _supabase.storage.from('bukti_bayar').getPublicUrl(fileName);
    } catch (e) { return null; }
  }

  Future<void> _pickBuktiBayar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _buktiBayar = File(picked.path));
  }

  Future<String> _getSnapUrl(String orderId) async {
    final serverKey = dotenv.env['MIDTRANS_SERVER_KEY']; 
    final authString = base64Encode(utf8.encode('$serverKey:'));

    final response = await _dio.post(
      'https://app.sandbox.midtrans.com/snap/v1/transactions',
      data: {
        'transaction_details': {
          'order_id': orderId,
          'gross_amount': _grandTotal.toInt(),
        },
        'customer_details': {
          'first_name': 'Pelanggan',
          'email': _supabase.auth.currentUser?.email ?? 'user@example.com',
        },
      },
      options: Options(
        headers: {
          'Authorization': 'Basic $authString',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    return response.data['redirect_url'];
  }

  Future<void> _prosesPembayaran() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLayananIndex == -1) {
      Fluttertoast.showToast(msg: "Pilih layanan pengiriman dulu!");
      return;
    }

    setState(() => _isLoading = true);
    try {
      final buktiUrl = await _uploadBuktiBayar();
      final orderId = "BLK-${DateTime.now().millisecondsSinceEpoch}";
      
      // A. Dapatkan Link Pembayaran Midtrans
      final snapUrl = await _getSnapUrl(orderId);
      
      final layananDipilih = _layananList[_selectedLayananIndex];
      String serviceName = layananDipilih['service'] ?? layananDipilih['code'] ?? _kurir;

      // B. Simpan Order ke Database (Status Awal: pending)
      await _supabase.from('pesanan').insert({
        'user_id': _supabase.auth.currentUser!.id,
        'order_id': orderId,
        'total_harga': _grandTotal,
        'ongkir': _ongkir,
        'bukti_bayar_url': buktiUrl,
        'status': 'pending', // Masih pending
        'alamat': _alamatController.text,
        'kota_tujuan_id': _selectedWilayahId,
        'kurir': "$_kurir - $serviceName",
        'created_at': DateTime.now().toIso8601String(),
      });

      // C. Buka Halaman WebView & Tunggu Hasilnya
      if (mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentWebScreen(paymentUrl: snapUrl),
          ),
        );

        // D. Cek Hasil Balikan dari WebView
        if (result == true) {
          // JIKA SUKSES (WebView mendeteksi settlement/success)
          await _updateStatusSuccess(orderId);
        } else {
          // JIKA DI-CLOSE MANUAL / GAGAL
          // Kita tampilkan konfirmasi manual sebagai cadangan
          if (mounted) _showManualCheckDialog(orderId);
        }
      }
      
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal: $e", backgroundColor: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Update Status Jadi LUNAS di Database
  Future<void> _updateStatusSuccess(String orderId) async {
    try {
      setState(() => _isLoading = true);
      await _supabase
          .from('pesanan')
          .update({'status': 'Lunas Bro'}) // Update jadi LUNAS
          .eq('order_id', orderId);
      
      if (mounted) {
        // Tampilkan Dialog Sukses
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Column(children: [Icon(Icons.check_circle, color: Colors.green, size: 50), SizedBox(height: 10), Text("Pembayaran Berhasil!")]),
            content: const Text("Terima kasih, pesanan Anda sedang diproses."),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Tutup dialog
                  // Kembali ke Dashboard (Hapus semua history route)
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const DashboardScreen()),
                    (route) => false,
                  );
                },
                child: const Text("OK"),
              )
            ],
          ),
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Gagal update status: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Dialog Konfirmasi Manual (Backup Plan)
  void _showManualCheckDialog(String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi Pembayaran"),
        content: const Text("Apakah Anda sudah menyelesaikan pembayaran di halaman tadi?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Tetap di halaman ini atau kembali ke dashboard (opsional)
            },
            child: const Text("Belum / Gagal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _updateStatusSuccess(orderId); // Paksa update jadi sukses
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text("SUDAH BAYAR"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Pengiriman'), backgroundColor: const Color.fromARGB(255, 115, 57, 32), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info Total Belanja
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Belanja:", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(_currencyFormat.format(widget.totalTransaksi), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Form Alamat
              TextFormField(controller: _alamatController, decoration: const InputDecoration(labelText: 'Alamat Lengkap (Jalan/RT/RW)', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Isi alamat!' : null),
              const SizedBox(height: 15),

              // Search Kota
              TextFormField(
                controller: _kotaController,
                decoration: InputDecoration(
                  labelText: 'Cari Kecamatan / Kota',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _searchCity),
                ),
                onFieldSubmitted: (v) => _searchCity(),
              ),
              if (_showSuggestions) 
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                  child: ListView.builder(
                    itemCount: _citySuggestions.length,
                    itemBuilder: (ctx, i) {
                      final city = _citySuggestions[i];
                      return ListTile(
                        title: Text("${city['subdistrict_name']}, ${city['city_name']}"),
                        onTap: () {
                          setState(() {
                            _selectedWilayahId = city['id'].toString();
                            _kotaController.text = "${city['subdistrict_name']}, ${city['city_name']}";
                            _showSuggestions = false;
                          });
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 15),
              Row(
                children: [
                   Expanded(child: TextFormField(controller: _beratController, decoration: const InputDecoration(labelText: 'Berat (gram)', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                   const SizedBox(width: 10),
                   Expanded(
                     child: DropdownButtonFormField<String>(
                       value: _kurir,
                       decoration: const InputDecoration(labelText: 'Kurir', border: OutlineInputBorder()),
                       items: ['jne', 'pos', 'tiki'].map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase()))).toList(),
                       onChanged: (v) => setState(() => _kurir = v!),
                     ),
                   ),
                ],
              ),
              const SizedBox(height: 15),
              ElevatedButton(onPressed: _isLoading ? null : _hitungOngkir, child: const Text("HITUNG ONGKIR")),
              
              const SizedBox(height: 15),
              // List Ongkir
              if (_layananList.isNotEmpty) ...[
                const Text("Pilih Layanan Pengiriman:", style: TextStyle(fontWeight: FontWeight.bold)),
                ...List.generate(_layananList.length, (index) {
                  final item = _layananList[index];
                  final isSelected = _selectedLayananIndex == index;
                  final cost = (item['cost'] is num) ? item['cost'] : item['cost'][0]['value'];
                  return Card(
                    color: isSelected ? Colors.green.shade50 : Colors.white,
                    shape: isSelected ? RoundedRectangleBorder(side: const BorderSide(color: Colors.green), borderRadius: BorderRadius.circular(8)) : null,
                    child: ListTile(
                      title: Text("${item['service']} (${item['description']})"),
                      subtitle: Text("Est: ${item['etd']} hari"),
                      trailing: Text(_currencyFormat.format(cost), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                      onTap: () {
                        setState(() {
                          _selectedLayananIndex = index;
                          _ongkir = (cost as num).toDouble();
                          _grandTotal = widget.totalTransaksi + _ongkir;
                        });
                      },
                    ),
                  );
                }),
              ],

              const Divider(height: 40),
              // Total Akhir
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Ongkir:", style: TextStyle(fontSize: 16)), Text(_currencyFormat.format(_ongkir), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("TOTAL BAYAR:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(_currencyFormat.format(_grandTotal), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green))]),
              
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: (_isLoading || _selectedLayananIndex == -1) ? null : _prosesPembayaran,
                style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 148, 80, 40), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("BAYAR SEKARANG", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}