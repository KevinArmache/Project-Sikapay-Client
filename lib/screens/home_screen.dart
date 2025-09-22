import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import "../widgets/custom_info_tile.dart";
import '../widgets/how_it_works.dart';
import "../screens/auth/sign_up_screen.dart";
import '../utils/app_colors.dart';
import '../utils/app_spacing.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sikapay'),
        elevation: 18.0,
        backgroundColor: AppColors.background,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              const LogoWidget(radius: 50),
              AppSpacing.medium,
              const TitleText(),
              AppSpacing.small,
              const SubtitleText(),
              AppSpacing.large,
              const PaymentInfoText(),
              AppSpacing.small,
              const AdditionalInfoText(),
              AppSpacing.large,
              const SectionTitle(title: "Pourquoi choisir Sikapay ?"),
              AppSpacing.large,
              const CustomInfoTile(
                title: "Automatisation complète",
                subtitle:
                    "Réception automatique des SMS et envoi des webhooks en temps réel",
                icon: Icons.electric_bolt,
              ),
              AppSpacing.medium,
              const CustomInfoTile(
                title: "Sécurité renforcée",
                subtitle:
                    "Double validation : automatique + manuelle pour éviter les fraudes",
                icon: Icons.security,
              ),
              AppSpacing.medium,
              const CustomInfoTile(
                title: "Multi-opérateurs",
                subtitle:
                    "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
                icon: Icons.public,
              ),
              AppSpacing.medium,
              const CustomInfoTile(
                title: "Intégration simple",
                subtitle:
                    "Compatible avec M-Pesa, Orange Money, Airtel Money, Afri-Money et plus...",
                icon: Icons.credit_card,
              ),
              AppSpacing.large,
              const SectionTitle(title: "Comment ça fonctionne ?"),
              AppSpacing.medium,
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
              AppSpacing.large,
              _StatsContainer(),
              AppSpacing.large,
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MySignUpPage(),
                    ),
                  );
                },
                label: const Text(
                  'Commencer avec Sikapay',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                icon: const Icon(
                  Icons.arrow_forward,
                  color: AppColors.textcolor,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              AppSpacing.medium,
              OutlinedButton(
                onPressed: () {
                  // Action du bouton "J'ai déjà un compte"
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "J'ai déjà un compte",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              AppSpacing.large,
              const Center(
                child: Text(
                  '© 2024 Sikapay. Tous droits réservés.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsContainer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: const [
          _StatsBlock(
            icon: Icons.phone_android,
            value: '3+',
            label: 'Opérateurs',
          ),
          _StatsBlock(icon: Icons.groups, value: '500+', label: 'Entreprises'),
          _StatsBlock(icon: Icons.verified, value: '99.9%', label: 'Fiabilité'),
        ],
      ),
    );
  }
}

class _StatsBlock extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatsBlock({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary),
        AppSpacing.small,
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        AppSpacing.small,
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

/// Widgets existants :
class TitleText extends StatelessWidget {
  const TitleText({super.key});
  @override
  Widget build(BuildContext context) {
    return const Text(
      'Sikapay',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
    );
  }
}

class SubtitleText extends StatelessWidget {
  const SubtitleText({super.key});
  @override
  Widget build(BuildContext context) {
    return const Text(
      'La solution efficace pour vos paiements mobiles sans obstacles techniques',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.secondaryText),
    );
  }
}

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
        AppSpacing.small,
        Text(
          'M-Pesa, Orange Money, Airtel Money, Afri-Money',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            color: AppColors.secondaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class AdditionalInfoText extends StatelessWidget {
  const AdditionalInfoText({super.key});
  @override
  Widget build(BuildContext context) {
    return const Text(
      'Recevez les SMS de confirmation, déclenchez des webhooks automatiques et validez vos transactions en toute sécurité',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.secondaryText),
    );
  }
}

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
