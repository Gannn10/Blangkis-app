import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SmsCenterScreen extends StatelessWidget {
  const SmsCenterScreen({super.key});

  final String phoneNumber = '082225987635'; 
  final String message = 'Halo, saya ingin bertanya tentang produk Blangkis.'; 

  void _sendSms() async {

    final Uri launchUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      queryParameters: {'body': message}, 
    );
    
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      debugPrint('Tidak bisa mengirim SMS ke $phoneNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SMS ke Penjual')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.sms, size: 80, color: Colors.orange),
              const SizedBox(height: 20),
              const Text(
                'Kirim Pesan Teks (SMS Center)',
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Nomor: $phoneNumber',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Pesan Awal: "$message"',
                style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _sendSms,
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text('Kirim SMS Sekarang', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}