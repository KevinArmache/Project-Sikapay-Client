// lib/services/sms_listener_service.dart

import 'dart:async';
import 'dart:convert';
// import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:sms_advanced/sms_advanced.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../utils/secure_storage_service.dart';

import 'package:flutter/services.dart'; // Ajoute ça tout en haut si pas encore fait

class SmsListenerService {
  final SmsReceiver _nativeReceiver = SmsReceiver();
  static const platform = MethodChannel('sikapay/sms');
  static const configPlatform = MethodChannel('sikapay/config');

  final Dio _dio = Dio();

  String? _token;
  Map<String, dynamic>? _userInfo;

  final StreamController<SmsMessage> _smsController =
      StreamController<SmsMessage>.broadcast();

  Stream<SmsMessage> get onSmsReceived => _smsController.stream;

  /// ==============================
  /// 🔐 Chargement des données locales
  /// ==============================
  Future<void> _loadAuthData() async {
    print("🧩 [Étape 1] Chargement des données locales... ");
    try {
      _token = await SecureStorageService.getToken();
      _userInfo = await SecureStorageService.getUserData();

      print(
        _token == null
            ? "⚠️ Aucun token trouvé dans le SecureStorage."
            : "🔑 Token chargé avec succès !",
      );
      if (_userInfo != null) {
        print("👤 Utilisateur : ${_userInfo!['email'] ?? 'inconnu'}");
      }
      print("✅ [OK] Données locales prêtes.\n");
      
      // 🔥 CRITIQUE : Synchroniser les credentials vers SharedPreferences
      // pour que le code Android natif puisse envoyer les SMS au backend
      // même si Flutter n'est pas disponible (important pour Tecno, Xiaomi, etc.)
      await _syncCredentialsToNative();
    } catch (e) {
      print("❌ Erreur lors du chargement des données locales : $e");
    }
  }

  /// ==============================
  /// 🔄 Synchronisation des credentials vers Android natif
  /// ==============================
  Future<void> _syncCredentialsToNative() async {
    try {
      final apiUrl = dotenv.get('API_URL');
      final userId = _userInfo?['id']?.toString();
      
      if (apiUrl != null && _token != null) {
        print("🔄 Synchronisation des credentials vers Android natif...");
        await configPlatform.invokeMethod('saveCredentials', {
          'apiUrl': apiUrl,
          'token': _token,
          'userId': userId,
        });
        print("✅ Credentials synchronisés vers SharedPreferences\n");
      } else {
        print("⚠️ Credentials incomplets - synchronisation ignorée\n");
      }
    } catch (e) {
      print("❌ Erreur lors de la synchronisation des credentials : $e\n");
    }
  }

  /// ==============================
  /// 🧩 Initialisation du listener
  /// ==============================
  Future<void> initialize() async {
    platform.setMethodCallHandler((call) async {
      if (call.method == "onSmsReceived") {
        final args = Map<String, dynamic>.from(call.arguments);
        final sender = args['sender'] ?? "inconnu";
        final body = args['body'] ?? "";

        print("📲 SMS reçu (via Android natif) !");
        print("   • Expéditeur : $sender");
        print("   • Contenu    : $body");

        _sendToBackend(sender, body);
      }
    });

    print("🚀 Initialisation du SmsListenerService...");
    await _loadAuthData();
    await _requestSmsPermission();

    print("📡 Démarrage de l’écoute des SMS...");
    _nativeReceiver.onSmsReceived?.listen((SmsMessage msg) {
      final sender = msg.address ?? "inconnu";
      final body = msg.body ?? "";

      print("📩 Nouveau SMS détecté !");
      print("   • Expéditeur : $sender");
      print("   • Contenu    : $body");

      _smsController.add(msg);

      // 🔹 Étape principale : envoi du SMS brut au backend pour traitement
      _sendToBackend(sender, body);
    });

    print("✅ SmsListenerService prêt et en écoute 📱\n");
  }

  /// ==============================
  /// 📱 Permissions SMS
  /// ==============================
  Future<void> _requestSmsPermission() async {
    print("🔒 Vérification de la permission SMS...");
    var status = await Permission.sms.status;
    if (!status.isGranted) {
      print("📨 Demande de permission SMS à l’utilisateur...");
      status = await Permission.sms.request();
    }

    if (status.isGranted) {
      print("✅ Permission SMS accordée.\n");
    } else {
      print("❌ Permission SMS refusée. Impossible d’écouter les messages.\n");
    }
  }

  /// ==============================
  /// 🗄️ Envoi du SMS brut vers le backend
  /// ==============================
  Future<void> _sendToBackend(String sender, String body) async {
    final apiUrl = "${dotenv.get('API_URL')}/api/messages/parse-sms/";
    print("🌍 Envoi du SMS au backend : $apiUrl");

    final data = {
      "sender": sender,
      "content": body,
      "user_id": _userInfo?['id'],
      "received_at": DateTime.now().toIso8601String(),
    };

    try {
      final res = await _dio.post(
        apiUrl,
        data: jsonEncode(data),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            if (_token != null) 'Authorization': 'Bearer $_token',
          },
        ),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        print("✅ SMS enregistré et envoyer au backend. ${res.data}");
      } else {
        print("⚠️ Erreur backend (${res.statusCode}) : ${res.data}");
      }
    } catch (e) {
      print("❌ Erreur lors de l’envoi du SMS au backend : $e");
    }
  }

  /// ==============================
  /// 🧹 Nettoyage du listener
  /// ==============================
  void dispose() {
    print("🧹 Nettoyage du listener et fermeture du flux SMS...");
    _smsController.close();
    print("✅ SmsListenerService correctement arrêté.\n");
  }

  /// ==============================
  /// 🧪 Simulation d’un SMS reçu (mode debug)
  /// ==============================
  void simulateSms(String sender, String body) {
    print("🧪 Simulation d’un SMS reçu : $body");
    final fakeMessage = SmsMessage(sender, body);
    _smsController.add(fakeMessage);
    _sendToBackend(sender, body);
  }
}
