import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import "../widgets/custom_info_tile.dart";
import 'package:getwidget/getwidget.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sikapay'), elevation: 18.0),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            LogoWidget(radius: 50),
            SizedBox(height: 16),
            TitleText(),
            SizedBox(height: 8),
            SubtitleText(),
            SizedBox(height: 32),
            PaymentInfoText(),
            SizedBox(height: 8),
            AdditionalInfoText(),
            SizedBox(height: 32),
            SectionTitle(title: "Pourquoi choisir Sikapay ?"),
            SizedBox(height: 32),
            CustomInfoTile(
              title: "Automatisation complète",
              subtitle:
                  "Réception automatique des SMS et envoi des webhooks en temps réel",
              icon: Icons.electric_bolt,
            ),
            SizedBox(height: 16),
            CustomInfoTile(
              title: "Sécurité renforcée",
              subtitle:
                  "Double validation : automatique + manuelle pour éviter les fraudes",
              icon: Icons.security,
            ),
            SizedBox(height: 16),
            CustomInfoTile(
              title: "Multi-opérateurs",
              subtitle:
                  "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
              icon: Icons.public,
            ),
            SizedBox(height: 16),
            CustomInfoTile(
              title: "Intégration simple",
              subtitle:
                  "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
              icon: Icons.credit_card,
            ),
            SizedBox(height: 32),
            SectionTitle(title: "Comment ça fonctionne ?"),
            SizedBox(height: 32),
            HowItWorks(title: "title", subtitle: "subtitle", number: "12"),
          ],
        ),
      ),
    );
  }
}

/// Widget titre principal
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

/// Widget sous-titre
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

/// Widget info paiement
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
        SizedBox(height: 8),
        Text(
          'M-Pesa, Orange Money, Airtel Money, Afri-Money',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            color: Color(0xFF696769),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Widget info additionnelle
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

/// Widget titre de section
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }
}

/// Widget titre de section
class HowItWorks extends StatelessWidget {
  final String title;
  final String subtitle;
  final String number;
  const HowItWorks({
    super.key,
    required this.title,
    required this.subtitle,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GFListTile(
          avatar: Container(
            padding: const EdgeInsets.all(2), // espace pour voir la bordure
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Color(0xFF696769), width: 2.0),
            ),
            child: GFAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.favorite, color: Colors.black),
            ),
          ),
          titleText: title,
          subTitleText: subtitle,
          icon: Icon(Icons.favorite),
        ),
      ],
    );
  }
}
