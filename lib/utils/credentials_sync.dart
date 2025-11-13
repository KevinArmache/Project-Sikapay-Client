import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'secure_storage_service.dart';

/// Service pour synchroniser les credentials vers Android SharedPreferences
class CredentialsSyncService {
  static const configPlatform = MethodChannel('sikapay/config');

  /// Synchronise les credentials depuis SecureStorage vers Android SharedPreferences
  /// Cette fonction doit être appelée au démarrage de l'application si l'utilisateur est déjà connecté
  static Future<void> syncCredentialsToNative() async {
    try {
      final token = await SecureStorageService.getToken();
      final userData = await SecureStorageService.getUserData();
      final apiUrl = dotenv.get('API_URL');

      if (apiUrl == null || apiUrl.isEmpty) {
        debugPrint("⚠️ API_URL non trouvée dans .env");
        return;
      }

      if (token == null || token.isEmpty) {
        debugPrint("⚠️ Token non trouvé - utilisateur non connecté");
        return;
      }

      final userId = userData?['id']?.toString();

      debugPrint("🔄 Synchronisation des credentials vers Android natif...");
      debugPrint("   API URL: $apiUrl");
      debugPrint("   Token: ${token.substring(0, 20)}...");
      debugPrint("   User ID: $userId");

      await configPlatform.invokeMethod('saveCredentials', {
        'apiUrl': apiUrl,
        'token': token,
        'userId': userId,
      });

      debugPrint("✅ Credentials synchronisés vers SharedPreferences");
    } catch (e) {
      debugPrint("❌ Erreur lors de la synchronisation des credentials : $e");
    }
  }
}

