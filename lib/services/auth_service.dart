import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool get isUserLoggedIn => _supabase.auth.currentSession != null;

  User? get currentUser => _supabase.auth.currentUser;

  String get currentUserRole => currentUser?.userMetadata?['role'] ?? 'user';

  Stream<User?> get authStateChanges => 
    _supabase.auth.onAuthStateChange.map((data) => data.session?.user);

  String _getRedirectUrl() {
    if (kIsWeb) {
      return '${Uri.base.origin}/';
    } else {
      return 'io.supabase.blangkis://login-callback/';
    }
  }

  Future<AuthResponse> registerUser(String email, String password, String fullName) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'role': 'user',
      },
    );
  }

  Future<AuthResponse> loginUser(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> loginWithGoogle() async {
    final redirectUrl = _getRedirectUrl();
    await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
    );
  }

  Future<void> loginWithFacebook() async {
    final redirectUrl = _getRedirectUrl();
    await _supabase.auth.signInWithOAuth(
      OAuthProvider.facebook,
      redirectTo: redirectUrl,
    );
  }

  Future<void> logoutUser() async {
    await _supabase.auth.signOut();
  }

  Future<void> updatePassword(String newPassword) async {
    await _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  // UPDATE: Sekarang mendukung Nama Lengkap dan Alamat
  Future<void> updateUserData(String fullName, String address) async {
    await _supabase.auth.updateUser(
      UserAttributes(
        data: {
          'full_name': fullName,
          'address': address,
        },
      ),
    );
  }
}