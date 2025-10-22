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

  final StreamController<SmsMessage> _smsController =
      StreamController<SmsMessage>.broadcast();
  Stream<SmsMessage> get onSmsReceived => _smsController.stream;

  List<OperatorConfig> _operators = [];

  /// =============================
  /// 🔐 Chargement des données locales
  /// =============================
  Future<void> _loadAuthData() async {
    try {
      _token = await SecureStorageService.getToken();
      _userInfo = await SecureStorageService.getUserData();

      if (_token == null) {
        debugPrint("⚠️ Aucun token trouvé dans le SecureStorage.");
      } else {
        debugPrint("🔑 Token chargé avec succès.");
      }

      if (_userInfo != null) {
        debugPrint(
          "👤 Données utilisateur chargées : ${_userInfo!['email'] ?? 'inconnu'}",
        );
      }
    } catch (e) {
      debugPrint("❌ Erreur lors du chargement du token/user data : $e");
    }
  }

  /// =============================
  /// 🧩 Initialisation du listener
  /// =============================
  Future<void> initialize() async {
    await _loadAuthData();
    await _requestSmsPermission();
    await _fetchOperatorsFromApi("${dotenv.get('API_URL')}/api/operators/$_userInfo[id]");

    // Démarre l’écoute native des SMS
    _nativeReceiver.onSmsReceived?.listen((SmsMessage msg) {
      debugPrint("📩 SMS reçu de ${msg.address} : ${msg.body}");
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
  /// 🌐 Chargement des opérateurs dynamiques
  /// =============================
  Future<void> _fetchOperatorsFromApi(String apiUrl) async {
    try {
      debugPrint("🌍 Récupération des opérateurs depuis $apiUrl ...");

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
        final List list = response.data;
        _operators = list.map((op) {
          return OperatorConfig(
            name: op['name'] ?? '',
            pattern: op['pattern'] ?? '',
            webhook: op['webhook'] ?? '',
          );
        }).toList();

        debugPrint("✅ ${_operators.length} opérateurs chargés depuis l’API.");
        for (final op in _operators) {
          debugPrint("   • ${op.name} → ${op.webhook}");
        }
      } else {
        debugPrint(
          "⚠️ Réponse inattendue de l’API opérateurs : ${response.data}",
        );
      }
    } catch (e, stack) {
      debugPrint("❌ Erreur de chargement des opérateurs : $e\n$stack");
    }
  }

  /// =============================
  /// 🧪 Simulation manuelle (utile sur émulateur)
  /// =============================
  void simulateIncomingSms({required String sender, required String body}) {
    final fake = SmsMessage(sender, body);
    debugPrint("🧪 Simulation SMS depuis $sender : $body");
    _smsController.add(fake);
    _handleIncomingSms(fake);
  }

  /// =============================
  /// 🔍 Analyse et traitement d’un SMS
  /// =============================
  void _handleIncomingSms(SmsMessage msg) {
    final body = msg.body ?? "";
    final sender = msg.address ?? "unknown";

    debugPrint("🔎 Analyse du SMS de $sender : $body");

    final op = _detectOperator(body);
    if (op != null) {
      debugPrint("✅ Correspond à l’opérateur : ${op.name}");
      final parsed = _parseSms(body, op.pattern);
      debugPrint("📦 Données extraites : $parsed");
      _sendToWebhook(op.webhook, parsed);
    } else {
      debugPrint("⚠️ Aucun opérateur reconnu pour ce message.");
    }
  }

  OperatorConfig? _detectOperator(String body) {
    for (var op in _operators) {
      final regex = RegExp(op.pattern);
      if (regex.hasMatch(body)) return op;
    }
    return null;
  }

  Map<String, dynamic> _parseSms(String body, String pattern) {
    final regex = RegExp(pattern);
    final match = regex.firstMatch(body);
    if (match == null) return {};

    return {
      "amount": match.group(1),
      "sender": match.group(2),
      "raw": body,
      "timestamp": DateTime.now().toIso8601String(),
    };
  }

  /// =============================
  /// 🚀 Envoi vers le webhook correspondant
  /// =============================
  Future<void> _sendToWebhook(String url, Map<String, dynamic> data) async {
    if (data.isEmpty) {
      debugPrint("⚠️ Aucune donnée à envoyer au webhook ($url).");
      return;
    }

    try {
      final res = await _dio.post(
        url,
        data: jsonEncode(data),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            if (_token != null) 'Authorization': 'Bearer $_token',
          },
        ),
      );

      if (res.statusCode == 200) {
        debugPrint("🚀 Webhook envoyé avec succès à $url");
      } else {
        debugPrint(
          "❌ Erreur lors de l’envoi du webhook : ${res.statusCode} ${res.data}",
        );
      }
    } catch (e) {
      debugPrint("⚠️ Échec d’envoi vers le webhook $url : $e");
    }
  }

  void dispose() {
    _smsController.close();
  }
}

/// =============================
/// 🧱 Modèle opérateur
/// =============================
class OperatorConfig {
  final String name;
  final String pattern;
  final String webhook;

  OperatorConfig({
    required this.name,
    required this.pattern,
    required this.webhook,
  });
}
