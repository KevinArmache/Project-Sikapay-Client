import 'dart:convert';
import 'package:sms_advanced/sms_advanced.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

class SmsListenerService {
  final SmsReceiver _receiver = SmsReceiver();

  Future<void> initialize() async {
    // 1️⃣ Vérifier et demander la permission SMS
    var status = await Permission.sms.status;
    if (!status.isGranted) {
      await Permission.sms.request();
    }

    // 2️⃣ Écoute des SMS entrants
    _receiver.onSmsReceived?.listen((SmsMessage msg) {
      final body = msg.body ?? "";
      final sender = msg.address ?? "unknown";

      print("📩 SMS reçu de $sender : $body");

      // 3️⃣ Vérifier si le message correspond à un opérateur connu
      final operator = _detectOperator(body);

      if (operator != null) {
        print("✅ SMS correspond à l'opérateur : ${operator['name']}");

        // 4️⃣ Parser les infos du SMS
        final parsed = _parseSms(body, operator['pattern']);
        print("📦 Données extraites : $parsed");

        // 5️⃣ Envoi au webhook
        _sendToWebhook(operator['webhook'], parsed);
      } else {
        print("⚠️ Aucun opérateur reconnu pour ce SMS");
      }
    });
  }

  // Liste d'opérateurs avec leurs patterns et endpoints
  List<Map<String, dynamic>> operators = [
    {
      "name": "Airtel Money",
      "pattern": r"Vous avez reçu (\d+) FCFA de ([\w\s]+)",
      "webhook": "https://api.sikapay.com/webhook/airtel",
    },
    {
      "name": "Orange Money",
      "pattern": r"Transfert de (\d+) FCFA effectué par ([\w\s]+)",
      "webhook": "https://api.sikapay.com/webhook/orange",
    },
    {
      "name": "M-Pesa",
      "pattern": r"You have received (\d+) KES from ([\w\s]+)",
      "webhook": "https://api.sikapay.com/webhook/mpesa",
    },
  ];

  // 🔍 Vérifie si le SMS correspond à un opérateur
  Map<String, dynamic>? _detectOperator(String body) {
    for (var op in operators) {
      final regex = RegExp(op['pattern']);
      if (regex.hasMatch(body)) {
        return op;
      }
    }
    return null;
  }

  // 🧠 Parse les infos du SMS selon le pattern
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

  // 🌍 Envoi des données au webhook configuré
  Future<void> _sendToWebhook(String url, Map<String, dynamic> data) async {
    try {
      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (res.statusCode == 200) {
        print("🚀 Webhook envoyé avec succès !");
      } else {
        print("❌ Erreur Webhook : ${res.statusCode} ${res.body}");
      }
    } catch (e) {
      print("⚠️ Erreur d’envoi webhook : $e");
    }
  }
}
