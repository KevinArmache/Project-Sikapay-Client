import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import "../widgets/custom_info_tile.dart";
import '../widgets/how_it_works.dart';
import 'package:getwidget/getwidget.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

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
            const SectionTitle(title: "Pourquoi choisir Sikapay ?"),
            const SizedBox(height: 32),
            const CustomInfoTile(
              title: "Automatisation complète",
              subtitle:
                  "Réception automatique des SMS et envoi des webhooks en temps réel",
              icon: Icons.electric_bolt,
            ),
            const SizedBox(height: 16),
            const CustomInfoTile(
              title: "Sécurité renforcée",
              subtitle:
                  "Double validation : automatique + manuelle pour éviter les fraudes",
              icon: Icons.security,
            ),
            const SizedBox(height: 16),
            const CustomInfoTile(
              title: "Multi-opérateurs",
              subtitle:
                  "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
              icon: Icons.public,
            ),
            const SizedBox(height: 16),
            const CustomInfoTile(
              title: "Intégration simple",
              subtitle:
                  "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
              icon: Icons.credit_card,
            ),
            const SizedBox(height: 32),
            const SectionTitle(title: "Comment ça fonctionne ?"),
            const SizedBox(height: 16),
            const HowItWorks(
              title: "Réception SMS",
              subtitle:
                  "Sikapay reçoit automatiquement les SMS de paiement des operateurs compatibles.",
              number: "1",
            ),
            const HowItWorks(
              title: "Webhook automatique",
              subtitle:
                  "Les données sont automatiquement envoyées à la plateforme via un webhook.",
              number: "2",
            ),
            const HowItWorks(
              title: "Validation utilisateur",
              subtitle:
                  "L'utilisateur valide sa transaction avec son code de référence unique manuellement.",
              number: "3",
            ),
            const HowItWorks(
              title: "Transaction confirmée",
              subtitle:
                  "Le paiement est validé et les jetons sont envoyés au portefeuille de l'utilisateur.",
              number: "4",
            ),
            const SizedBox(height: 32),
            Container(
              height: 150,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Bloc 1
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.phone_android, color: Colors.black),
                      SizedBox(height: 4),
                      Text(
                        '3+',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Opérateurs',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),

                  // Bloc 2
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.groups, color: Colors.black),
                      SizedBox(height: 4),
                      Text(
                        '500+',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Entreprises',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),

                  // Bloc 3
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.verified, color: Colors.black),
                      SizedBox(height: 4),
                      Text(
                        '99.9%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Fiabilité',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 32),
            InkWell(
              onTap: () {
                // ➡️ Action du bouton ici
                print('Bouton Sikapay pressé');
              },
              borderRadius: BorderRadius.circular(
                12,
              ), // pour que l'effet ripple suive les bords arrondis
              child: Container(
                height: 50,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center, // centre texte + icône
                    children: [
                      Text(
                        'Commencer avec Sikapay',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8), // espace entre texte et icône
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            InkWell(
              onTap: () {
                // ➡️ Action du bouton ici
                print('Bouton Sikapay pressé');
              },
              borderRadius: BorderRadius.circular(
                12,
              ), // pour que l'effet ripple suive les bords arrondis
              child: Container(
                height: 50,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center, // centre texte + icône
                    children: [
                      Text(
                        "j'ai déjà un compte ",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 32),
            const Center(
              child: Text(
                '© 2024 Sikapay. Tous droits réservés.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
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
