// lib/services/sms_listener_service.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:sms_advanced/sms_advanced.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../utils/secure_storage_service.dart';

class SmsListenerService {
  final SmsReceiver _nativeReceiver = SmsReceiver();
  final Dio _dio = Dio();

  String? _token;
  Map<String, dynamic>? _userInfo;
  List<OperatorConfig> _operators = [];

  final StreamController<SmsMessage> _smsController =
      StreamController<SmsMessage>.broadcast();

  Stream<SmsMessage> get onSmsReceived => _smsController.stream;

  /// =============================
  /// 🔐 Chargement des données locales
  /// =============================
  Future<void> _loadAuthData() async {
    print("🧩 [Étape 1] Chargement des données locales...");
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
    } catch (e) {
      print("❌ Erreur lors du chargement des données locales : $e");
    }
  }

  /// =============================
  /// 🧩 Initialisation du listener
  /// =============================
  Future<void> initialize() async {
    print("🚀 Initialisation du SmsListenerService...");
    await _loadAuthData();
    await _requestSmsPermission();

    final userId = _userInfo?['id'];
    if (userId == null) {
      print("❌ Impossible d'initialiser : utilisateur introuvable.");
      return;
    }

    print("🌐 Récupération des opérateurs liés à l’utilisateur ($userId)...");
    await _fetchOperatorsFromApi(
      "${dotenv.get('API_URL')}/api/operators/$userId",
    );

    print("📡 Démarrage de l’écoute des SMS...");
    _nativeReceiver.onSmsReceived?.listen((SmsMessage msg) {
      final sender = msg.address ?? "inconnu";
      final body = msg.body ?? "";
      print("📩 Nouveau SMS détecté !");
      print("   • Expéditeur : $sender");
      print("   • Contenu    : $body");

      _smsController.add(msg);
      _handleIncomingSms(msg);
    });

    print("✅ SmsListenerService prêt et en écoute 📱\n");
  }

  /// =============================
  /// 📱 Permissions SMS
  /// =============================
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

  /// =============================
  /// 🌐 Chargement des opérateurs
  /// =============================
  Future<void> _fetchOperatorsFromApi(String apiUrl) async {
    print("🔁 Chargement des opérateurs depuis l’API...");
    try {
      final response = await _dio.get(
        apiUrl,
        options: Options(
          headers: {
            'Authorization': _token != null ? 'Bearer $_token' : '',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data is List) {
        final List operatorsData = response.data;
        _operators = operatorsData
            .map(
              (op) => OperatorConfig(
                name: op['name'] ?? '',
                pattern: op['pattern'] ?? '',
              ),
            )
            .toList();

        print("✅ ${_operators.length} opérateur(s) chargé(s) avec succès.\n");
      } else {
        print("⚠️ Réponse inattendue du serveur : ${response.data}");
      }
    } catch (e) {
      print("❌ Erreur de chargement des opérateurs : $e");
    }
  }

  /// =============================
  /// 🔍 Analyse et traitement d’un SMS
  /// =============================
  void _handleIncomingSms(SmsMessage msg) {
    final body = msg.body ?? "";
    final sender = msg.address ?? "unknown";

    print("🔎 Étape 1 : Analyse du SMS reçu de $sender...");
    final operator = _detectOperator(body);
    if (operator == null) {
      print("⚠️ Aucun opérateur reconnu pour ce message ❌");
      return;
    }

    print("✅ Étape 2 : Opérateur détecté → ${operator.name}");
    final parsedData = _parseSms(body, operator.pattern);

    print("📦 Étape 3 : Données extraites du SMS : $parsedData");

    print("🚀 Étape 4 : Envoi du message vers le backend Sikapay...");
    _sendToBackend({
      "sender": sender,
      "content": body,
      "amount": parsedData["amount"],
      "transaction_id": parsedData["transaction_id"],
      "operator_name": operator.name,
      "received_at": DateTime.now().toIso8601String(),
    });
  }

  /// =============================
  /// 🔎 Détection de l’opérateur via regex
  /// =============================
  OperatorConfig? _detectOperator(String body) {
    print("🧠 Détection de l’opérateur via les regex...");
    final op = _operators.firstWhere(
      (op) => RegExp(op.pattern).hasMatch(body),
      orElse: () => OperatorConfig(name: '', pattern: ''),
    );
    if (op.name.isEmpty) {
      print("❌ Aucun opérateur ne correspond à ce SMS.");
      return null;
    }
    print("🎯 Opérateur trouvé : ${op.name}");
    return op;
  }

  /// =============================
  /// 🧩 Parsing du SMS avec le pattern
  /// =============================
  Map<String, dynamic> _parseSms(String body, String pattern) {
    print("🧩 Parsing du contenu du SMS selon le pattern...");
    final regex = RegExp(pattern);
    final match = regex.firstMatch(body);

    if (match == null) {
      print("⚠️ Aucun match trouvé dans le message avec le pattern : $pattern");
      return {};
    }

    final parsed = {
      "amount": match.group(1),
      "transaction_id": match.group(2),
      "raw": body,
      "timestamp": DateTime.now().toIso8601String(),
    };

    print("✅ Parsing réussi → $parsed");
    return parsed;
  }

  /// =============================
  /// 🗄️ Envoi du message vers le backend Sikapay
  /// =============================
  Future<void> _sendToBackend(Map<String, dynamic> data) async {
    final apiUrl = "${dotenv.get('API_URL')}/api/messages";
    print("🌍 Envoi des données au backend : $apiUrl");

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
        print("✅ Message enregistré sur le backend Sikapay !");
      } else {
        print("⚠️ Erreur backend (${res.statusCode}) : ${res.data}");
      }
    } catch (e) {
      print("❌ Erreur lors de l’envoi du message au backend : $e");
    }
  }

  /// =============================
  /// 🧹 Nettoyage du listener
  /// =============================
  void dispose() {
    print("🧹 Nettoyage du listener et fermeture du flux SMS...");
    _smsController.close();
    print("✅ SmsListenerService correctement arrêté.\n");
  }

  /// =============================
  /// 🧪 Simulation d’un SMS reçu (mode debug)
  /// =============================
  void simulateSms(String sender, String body) {
    print("🧪 Simulation d’un SMS reçu : $body");
    final fakeMessage = SmsMessage(sender, body);
    _smsController.add(fakeMessage);
    _handleIncomingSms(fakeMessage);
  }
}

/// =============================
/// 🧱 Modèle opérateur
/// =============================
class OperatorConfig {
  final String name;
  final String pattern;

  OperatorConfig({required this.name, required this.pattern});
}
