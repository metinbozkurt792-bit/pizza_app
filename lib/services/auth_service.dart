import 'dart:async';
import 'package:flutter/foundation.dart'; 

class MockGoogleUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;

  MockGoogleUser({
    required this.id, 
    required this.email, 
    this.displayName, 
    this.photoUrl
  });
}

class AuthService {
  static Future<MockGoogleUser?> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));

    return MockGoogleUser(
      id: "google_user_unique_id_999", 
      email: "test.google@gmail.com",
      displayName: "Google Test Kullanıcısı",
      photoUrl: "https://via.placeholder.com/150", 
    );
  }

  static Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    debugPrint("Google oturumu kapatıldı (Simülasyon)"); 
  }
}