import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
// import 'package:getwidget/getwidget.dart';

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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            // mainAxisSize: MainAxisSize.min, // Prend juste l'espace nécessaire
            children: const [
              LogoWidget(radius: 50),
              SizedBox(height: 16),
              TitleText(),
              SizedBox(height: 8),
              SubtitleText(),
              SizedBox(height: 16),
              PaymentInfoText(),
              SizedBox(height: 8),
              AdditionalInfoText(),
              SizedBox(height: 16),
              Text(
                "Pourquoi choisir Sikapay ?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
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
    return const Text(
      'Automatisez vos\npaiements avec Sikapay\nM-pesa, Orange Money, Airtel Money, Afri-Money',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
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
