import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import 'package:getwidget/getwidget.dart';
import "../widgets/custom_info_tile.dart";

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sikapay'), elevation: 18.0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const LogoWidget(radius: 50),
            const SizedBox(height: 16),
            const TitleText(),
            const SizedBox(height: 8),
            const SubtitleText(),
            const SizedBox(height: 32),
            const PaymentInfoText(),
            const SizedBox(height: 8),
            const AdditionalInfoText(),
            const SizedBox(height: 32),
            const Text(
              "Pourquoi choisir Sikapay ?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 32),
            CustomInfoTile(
              title: "Automatisation complète",
              subtitle:
                  "Réception automatique des SMS et envoi des webhooks en temps réel",
              icon: Icons.electric_bolt,
            ),
            const SizedBox(height: 16),
            CustomInfoTile(
              title: "Sécurité renforcée",
              subtitle:
                  "Double validation : automatique + mannuelle pour eviter les fraudes",
              icon: Icons.security,
            ),
            const SizedBox(height: 16),
            CustomInfoTile(
              title: "Multi-opérateurs",
              subtitle:
                  "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
              icon: Icons.public,
            ),
            const SizedBox(height: 16),
            CustomInfoTile(
              title: "Intégration simple",
              subtitle:
                  "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
              icon: Icons.credit_card,
            ),
            const SizedBox(height: 32),
            const Text(
              "Comment ca fonctionne ?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// Widget pour le titre principal
class TitleText extends StatelessWidget {
  const TitleText({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Sikapay',
      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
    );
  }
}

// Widget pour le sous-titre
class SubtitleText extends StatelessWidget {
  const SubtitleText({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'La solution efficace pour vos paiements mobiles sans obstacles techniques',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFF696769)),
    );
  }
}

// Widget pour l'information de paiement
class PaymentInfoText extends StatelessWidget {
  const PaymentInfoText({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Text(
          'Automatisez vos\npaiements avec Sikapay',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        // SizedBox(height: 8),
        Text(
          'M-Pesa, Orange Money, Airtel Money, Afri-Money',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            color: Color(0xFF696769),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Widget pour les informations additionnelles
class AdditionalInfoText extends StatelessWidget {
  const AdditionalInfoText({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Recevez les SMS de confirmation, déclenchez des webhooks automatiques et validez vos transactions en toute sécurité',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFF696769)),
    );
  }
}
