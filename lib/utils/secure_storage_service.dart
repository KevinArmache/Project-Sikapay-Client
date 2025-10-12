import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class SecureStorageService {
  // 📌 Instance unique de FlutterSecureStorage
  static const _storage = FlutterSecureStorage();

  // 🔑 Clés utilisées pour stocker les données
  static const String _keyAuthToken = 'auth_token';
  static const String _keyUserData = 'user_data';

  // 🔒 Sauvegarder le token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _keyAuthToken, value: token);
  }

  // 🔑 Lire le token
  static Future<String?> getToken() async {
    return await _storage.read(key: _keyAuthToken);
  }

  // 🗑️ Supprimer le token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _keyAuthToken);
  }

  // 🚮 Supprimer tout (si besoin)
  static Future<void> clearStorage() async {
    await _storage.deleteAll();
  }

  // ✅ Sauvegarder les infos utilisateur
  static Future<void> saveUserData(Map<String, dynamic> user) async {
    final jsonString = jsonEncode(user);
    await _storage.write(key: _keyUserData, value: jsonString);
  }

  // ✅ Récupérer les infos utilisateur
  static Future<Map<String, dynamic>?> getUserData() async {
    final jsonString = await _storage.read(key: _keyUserData);
    if (jsonString == null) return null;
    return jsonDecode(jsonString);
  }

  // 🧹 Supprimer toutes les données
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
