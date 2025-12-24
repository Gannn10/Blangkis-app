import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; 

class CallCenterScreen extends StatelessWidget {
  const CallCenterScreen({super.key});

  final String phoneNumber = '082225987635'; 

  void _callNumber() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      debugPrint('Tidak bisa melakukan panggilan ke $phoneNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Call Center Penjual')), 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.phone, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              'Hubungi Penjual (Call Center)', 
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 10),
            Text(
              phoneNumber,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _callNumber,
              icon: const Icon(Icons.call, color: Colors.white),
              label: const Text('Panggil Sekarang', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
