import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebScreen extends StatefulWidget {
  final String paymentUrl;

  const PaymentWebScreen({super.key, required this.paymentUrl});

  @override
  State<PaymentWebScreen> createState() => _PaymentWebScreenState();
}

class _PaymentWebScreenState extends State<PaymentWebScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() => _isLoading = true);
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
          },
          // --- LOGIKA DETEKSI SUKSES ---
          onUrlChange: (UrlChange change) {
            final url = change.url ?? '';
            debugPrint("🔗 URL Berubah: $url");

            // Midtrans biasanya redirect ke URL yang mengandung parameter ini saat sukses
            // Contoh: http://example.com/?order_id=123&status_code=200&transaction_status=settlement
            if (url.contains('status_code=200') && url.contains('transaction_status=settlement')) {
              // Tutup WebView dan kirim sinyal 'true' (artinya sukses)
              Navigator.pop(context, true); 
            }
            
            // Atau jika redirect ke finish url default
            if (url.contains('capture') || url.contains('accept')) {
               // Kadang statusnya capture (untuk kartu kredit)
               Navigator.pop(context, true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pembayaran"),
        backgroundColor: const Color(0xFF5E2C91), 
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Jika user tutup manual, kita anggap 'false' (belum tentu sukses)
            Navigator.pop(context, false); 
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Color(0xFF5E2C91))),
        ],
      ),
    );
  }
}