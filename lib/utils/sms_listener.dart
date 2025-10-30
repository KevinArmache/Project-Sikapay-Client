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
    try {
      _token = await SecureStorageService.getToken();
      _userInfo = await SecureStorageService.getUserData();

      debugPrint(
        _token == null
            ? "⚠️ Aucun token trouvé dans le SecureStorage."
            : "🔑 Token chargé avec succès.",
      );

      if (_userInfo != null) {
        debugPrint("👤 Utilisateur : ${_userInfo!['email'] ?? 'inconnu'}");
      }
    } catch (e) {
      debugPrint("❌ Erreur lors du chargement des données locales : $e");
    }
  }

  /// =============================
  /// 🧩 Initialisation du listener
  /// =============================
  Future<void> initialize() async {
    await _loadAuthData();
    await _requestSmsPermission();

    final userId = _userInfo?['id'];
    if (userId == null) {
      debugPrint("❌ Impossible d'initialiser : utilisateur introuvable.");
      return;
    }

    await _fetchOperatorsFromApi(
      "${dotenv.get('API_URL')}/api/operators/$userId",
    );

    // Démarrage de l’écoute réelle des SMS
    _nativeReceiver.onSmsReceived?.listen((SmsMessage msg) {
      final sender = msg.address ?? "inconnu";
      final body = msg.body ?? "";
      debugPrint("📩 [SMS reçu] De: $sender | Contenu: $body");

      _smsController.add(msg);
      _handleIncomingSms(msg);
    });

    debugPrint("✅ SmsListenerService initialisé et en écoute.");
  }

  /// =============================
  /// 📱 Permissions SMS
  /// =============================
  Future<void> _requestSmsPermission() async {
    var status = await Permission.sms.status;
    if (!status.isGranted) {
      status = await Permission.sms.request();
    }

    if (!status.isGranted) {
      debugPrint(
        "❌ Permission SMS refusée. Impossible d’écouter les messages.",
      );
    }
  }

  /// =============================
  /// 🌐 Chargement des opérateurs
  /// =============================
  Future<void> _fetchOperatorsFromApi(String apiUrl) async {
    try {
      debugPrint("🌍 Chargement des opérateurs depuis $apiUrl...");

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

        debugPrint("✅ ${_operators.length} opérateur(s) chargé(s).");
      } else {
        debugPrint("⚠️ Réponse inattendue : ${response.data}");
      }
    } catch (e) {
      debugPrint("❌ Erreur de chargement des opérateurs : $e");
    }
  }

  /// =============================
  /// 🔍 Analyse et traitement d’un SMS
  /// =============================
  void _handleIncomingSms(SmsMessage msg) {
    final body = msg.body ?? "";
    final sender = msg.address ?? "unknown";

    debugPrint("🔎 Analyse du SMS de $sender...");

    final operator = _detectOperator(body);
    if (operator == null) {
      debugPrint("⚠️ Aucun opérateur reconnu pour ce message.");
      return;
    }

    debugPrint("✅ Correspond à l’opérateur : ${operator.name}");
    final parsedData = _parseSms(body, operator.pattern);

    debugPrint("📦 Données extraites : $parsedData");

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
    return _operators
            .firstWhere(
              (op) => RegExp(op.pattern).hasMatch(body),
              orElse: () => OperatorConfig(name: '', pattern: ''),
            )
            .name
            .isNotEmpty
        ? _operators.firstWhere((op) => RegExp(op.pattern).hasMatch(body))
        : null;
  }

  /// =============================
  /// 🧩 Parsing du SMS avec le pattern
  /// =============================
  Map<String, dynamic> _parseSms(String body, String pattern) {
    final regex = RegExp(pattern);
    final match = regex.firstMatch(body);

    if (match == null) return {};

    return {
      "amount": match.group(1),
      "transaction_id": match.group(2),
      "raw": body,
      "timestamp": DateTime.now().toIso8601String(),
    };
  }

  /// =============================
  /// 🗄️ Envoi du message vers le backend Sikapay
  /// =============================
  Future<void> _sendToBackend(Map<String, dynamic> data) async {
    final apiUrl = "${dotenv.get('API_URL')}/api/messages";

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
        debugPrint("✅ Message enregistré sur le backend Sikapay.");
      } else {
        debugPrint("⚠️ Erreur backend (${res.statusCode}): ${res.data}");
      }
    } catch (e) {
      debugPrint("❌ Erreur lors de l’envoi du message au backend : $e");
    }
  }

  /// =============================
  /// 🧹 Nettoyage du listener
  /// =============================
  void dispose() {
    _smsController.close();
  }

  /// =============================
  /// 🧪 Simulation d’un SMS reçu (mode debug)
  /// =============================
  void simulateSms(String sender, String body) {
    final fakeMessage = SmsMessage(sender, body);
    print("🧪 Simulation d’un SMS reçu : $body");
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
