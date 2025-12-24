
import 'package:flutter/material.dart';
import 'package:blangkis_app/screens/login_screen.dart'; 
import 'package:blangkis_app/screens/register_screen.dart'; 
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
    _checkRegistrationStatus();
  }

  void _checkRegistrationStatus() async {
    await Future.delayed(const Duration(seconds: 3));

    final bool isSessionActive = await _authService.isUserLoggedIn(); // Cek Sesi Aktif
    
    if (isSessionActive) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {

      final bool isRegistered = await _authService.isUserRegistered();

      Widget nextScreen = isRegistered ? const LoginScreen() : const RegisterScreen(); 
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => nextScreen),
      );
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
              'Blangkis (Blankon Pakis)', 
              style: TextStyle(fontSize: 30, color: Colors.blue, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 50),
            const CircularProgressIndicator(color: Colors.blue),
          ],
        ),
      ),
    );
  }
}