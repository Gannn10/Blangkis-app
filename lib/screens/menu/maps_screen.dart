import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MapsScreen extends StatelessWidget {
  const MapsScreen({super.key});


  final String locationQuery = 'Desa Pakis, Beringin, Kab. Semarang'; 

  void _openMaps() async {
    final Uri googleMapsUri = Uri.https(
      'www.google.com', 
      '/maps/search/', 
      {'api': '1', 'query': locationQuery},
    );
    
    if (await canLaunchUrl(googleMapsUri)) {
      await launchUrl(googleMapsUri);
    } else {
      debugPrint('Tidak bisa membuka Maps untuk $locationQuery');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maps Lokasi Agen')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.map, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                'Lihat Lokasi Agen Penjual di Peta',
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Alamat: $locationQuery',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _openMaps,
                icon: const Icon(Icons.directions, color: Colors.white),
                label: const Text('Buka di Google Maps', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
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