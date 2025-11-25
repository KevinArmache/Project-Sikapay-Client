// lib/services/sms_listener_service.dart

import 'dart:async';
// import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sms_advanced/sms_advanced.dart';

import 'package:flutter/services.dart'; // Ajoute ça tout en haut si pas encore fait

class SmsListenerService {
  final SmsReceiver _nativeReceiver = SmsReceiver();
  static const platform = MethodChannel('sikapay/sms');

  final StreamController<SmsMessage> _smsController =
      StreamController<SmsMessage>.broadcast();

  Stream<SmsMessage> get onSmsReceived => _smsController.stream;

  /// ==============================
  /// 🧩 Initialisation du listener
  /// ==============================
  Future<void> initialize() async {
    print("🚀 Initialisation du SmsListenerService (Permissions uniquement)...");
    
    // Demander les permissions SMS
    await _requestSmsPermission();

    // On garde l'écoute locale juste pour le debug ou si on veut afficher des toasts/snackbars dans le futur
    // Mais on n'envoie PLUS rien au backend d'ici (c'est géré par le natif Android)
    _nativeReceiver.onSmsReceived?.listen((SmsMessage msg) {
      final sender = msg.address ?? "inconnu";
      final body = msg.body ?? "";

      print("📩 Nouveau SMS détecté par Flutter (Info seulement) !");
      print("   • Expéditeur : $sender");
      print("   • Contenu    : $body");

      _smsController.add(msg);
    });

    print("✅ SmsListenerService prêt (Mode passif) 📱\n");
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
      print("❌ Permission SMS refusée. Le natif ne pourra pas lire les messages.\n");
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
    print("🧪 Simulation d’un SMS reçu (Flutter seulement) : $body");
    final fakeMessage = SmsMessage(sender, body);
    _smsController.add(fakeMessage);
    // On n'envoie plus au backend d'ici
  }
}
