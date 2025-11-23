import 'package:flutter/material.dart';
import '../utils/app_spacing.dart';

class UsageGuideWidget extends StatelessWidget {
  const UsageGuideWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Guide d\'utilisation',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        AppSpacing.medium,
        _buildGuideCard(
          icon: Icons.account_balance_wallet,
          iconColor: Colors.blue,
          title: 'Votre solde en temps réel',
          description:
              'Votre solde est calculé automatiquement à partir des SMS de paiement reçus. Appuyez sur l\'icône œil pour masquer/afficher le montant.',
        ),
        AppSpacing.medium,
        _buildGuideCard(
          icon: Icons.flash_on,
          iconColor: Colors.orange,
          title: 'Actions rapides',
          description:
              'Accédez rapidement à l\'historique, aux webhooks, aux messages et à votre profil depuis les boutons ci-dessus.',
        ),
        AppSpacing.medium,
        _buildGuideCard(
          icon: Icons.sms,
          iconColor: Colors.green,
          title: 'Analyse automatique des SMS',
          description:
              'L\'application écoute automatiquement vos SMS de paiement (M-PESA, etc.) et les analyse pour calculer votre solde.',
        ),
        AppSpacing.medium,
        _buildGuideCard(
          icon: Icons.webhook,
          iconColor: Colors.purple,
          title: 'Notifications automatiques',
          description:
              'Configurez des webhooks pour recevoir des notifications en temps réel de vos transactions sur vos services externes.',
        ),
        AppSpacing.medium,
        _buildGuideCard(
          icon: Icons.security,
          iconColor: Colors.red,
          title: 'Vos données sont sécurisées',
          description:
              'Toutes vos informations sont stockées de manière sécurisée sur votre appareil et protégées par authentification.',
        ),
      ],
    );
  }

  Widget _buildGuideCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withValues(alpha: 0.1),
            radius: 24,
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
