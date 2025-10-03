import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  // 📌 Instance unique de FlutterSecureStorage
  static const _storage = FlutterSecureStorage();

  // 🔒 Sauvegarder le token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  // 🔑 Lire le token
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // 🗑️ Supprimer le token
  static Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // 🚮 Supprimer tout (si besoin)
  static Future<void> clearStorage() async {
    await _storage.deleteAll();
  }
}
