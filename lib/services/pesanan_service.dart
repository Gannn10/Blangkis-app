import 'package:supabase_flutter/supabase_flutter.dart';

class PesananService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user ID
  String? get _userId => _supabase.auth.currentUser?.id;

  // 1. Ambil semua pesanan user (untuk History Screen)
  Future<List<Map<String, dynamic>>> getPesananHistory() async {
    if (_userId == null) {
      throw Exception('User belum login');
    }

    try {
      final response = await _supabase
          .from('pesanan')
          .select()
          .eq('user_id', _userId!)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getPesananHistory: $e');
      rethrow;
    }
  }

  // 2. Buat pesanan baru
  Future<Map<String, dynamic>> createPesanan({
    required double totalHarga,
    required String items,
    double ongkir = 0,
    String status = 'Pending',
    String? buktiBayarUrl,
  }) async {
    if (_userId == null) {
      throw Exception('User belum login');
    }

    try {
      final data = {
        'user_id': _userId,
        'total_harga': totalHarga,
        'items': items,
        'status': status,
        'ongkir': ongkir,
      };

      // Tambahkan bukti bayar jika ada
      if (buktiBayarUrl != null) {
        data['bukti_bayar_url'] = buktiBayarUrl;
      }

      final response = await _supabase
          .from('pesanan')
          .insert(data)
          .select()
          .single();

      print('✅ Pesanan created: ${response['id']}');
      return response;
    } catch (e) {
      print('❌ Error createPesanan: $e');
      rethrow;
    }
  }

  // 3. Update status pesanan
  Future<void> updateStatusPesanan(int pesananId, String newStatus) async {
    try {
      await _supabase
          .from('pesanan')
          .update({'status': newStatus})
          .eq('id', pesananId)
          .eq('user_id', _userId!); // Security: pastikan user owner

      print('✅ Status updated: $pesananId → $newStatus');
    } catch (e) {
      print('❌ Error updateStatusPesanan: $e');
      rethrow;
    }
  }

  // 4. Update bukti bayar
  Future<void> updateBuktiBayar(int pesananId, String buktiUrl) async {
    try {
      await _supabase
          .from('pesanan')
          .update({
            'bukti_bayar_url': buktiUrl,
            'status': 'Menunggu Verifikasi'
          })
          .eq('id', pesananId)
          .eq('user_id', _userId!); // Security: pastikan user owner

      print('✅ Bukti bayar updated: $pesananId');
    } catch (e) {
      print('❌ Error updateBuktiBayar: $e');
      rethrow;
    }
  }

  // 5. Get detail pesanan by ID
  Future<Map<String, dynamic>?> getPesananById(int pesananId) async {
    try {
      final response = await _supabase
          .from('pesanan')
          .select()
          .eq('id', pesananId)
          .eq('user_id', _userId!) // Security: hanya pesanan user sendiri
          .maybeSingle();

      return response;
    } catch (e) {
      print('❌ Error getPesananById: $e');
      rethrow;
    }
  }

  // 6. Delete pesanan (opsional - untuk cancel order)
  Future<void> deletePesanan(int pesananId) async {
    try {
      await _supabase
          .from('pesanan')
          .delete()
          .eq('id', pesananId)
          .eq('user_id', _userId!); // Security: hanya bisa delete pesanan sendiri

      print('✅ Pesanan deleted: $pesananId');
    } catch (e) {
      print('❌ Error deletePesanan: $e');
      rethrow;
    }
  }

  // 7. Get pesanan by status (misal: untuk filter)
  Future<List<Map<String, dynamic>>> getPesananByStatus(String status) async {
    if (_userId == null) {
      throw Exception('User belum login');
    }

    try {
      final response = await _supabase
          .from('pesanan')
          .select()
          .eq('user_id', _userId!)
          .eq('status', status)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getPesananByStatus: $e');
      rethrow;
    }
  }

  // 8. Get total spent (total belanja user)
  Future<double> getTotalSpent() async {
    if (_userId == null) {
      throw Exception('User belum login');
    }

    try {
      final response = await _supabase
          .from('pesanan')
          .select('total_harga')
          .eq('user_id', _userId!)
          .eq('status', 'Lunas'); // Hanya yang lunas

      double total = 0;
      for (var item in response) {
        final harga = item['total_harga'];
        if (harga is num) {
          total += harga.toDouble();
        } else if (harga is String) {
          total += double.tryParse(harga) ?? 0;
        }
      }

      return total;
    } catch (e) {
      print('❌ Error getTotalSpent: $e');
      return 0;
    }
  }

  // 9. Count pesanan by status
  Future<int> countPesananByStatus(String status) async {
    if (_userId == null) return 0;

    try {
      final response = await _supabase
          .from('pesanan')
          .select('id')
          .eq('user_id', _userId!)
          .eq('status', status);

      return response.length;
    } catch (e) {
      print('❌ Error countPesananByStatus: $e');
      return 0;
    }
  }
}