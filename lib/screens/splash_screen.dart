import 'package:flutter/material.dart';
import 'package:blangkis_app/screens/login_screen.dart'; 
import 'package:blangkis_app/screens/dashboard_screen.dart'; 
import 'package:blangkis_app/services/auth_service.dart'; 
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  void _checkSession() async {
    // 1. Tunda 3 detik untuk menampilkan logo
    await Future.delayed(const Duration(seconds: 3));
    final bool isSessionActive = _authService.isUserLoggedIn;
    
    if (mounted) {
      if (isSessionActive) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      } else {
        // Jika tidak ada sesi, langsung ke Login
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/logo_blangkis.png', 
              width: 180, 
              height: 180,
            ),
            const SizedBox(height: 30),
            const Text(
              'Selamat Datang', 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text('di'), 
            const Text(
              'Blangkon Pakis', 
              style: TextStyle(fontSize: 30, color: Colors.brown, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 50),
            const CircularProgressIndicator(color: Colors.brown),
          ],
        ),
      ),
    );
  }
}