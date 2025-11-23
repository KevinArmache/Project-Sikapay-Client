import 'package:flutter/material.dart';

class SettingsList extends StatelessWidget {
  const SettingsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Liste d'items
          SettingItem(
            icon: Icons.phone_android_outlined,
            title: "Configuration des opérateurs",
            subtitle: "Règles de reconnaissance des messages",
            onTap: () {
              Navigator.of(context).pushNamed('/settings');
            },
          ),
          const SizedBox(height: 8),
          SettingItem(
            icon: Icons.account_balance_wallet_outlined,
            title: "Mes paiements",
            subtitle: "Gérer vos moyens de paiement",
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Bientôt disponible")),
              );
            },
          ),
          const SizedBox(height: 8),
          SettingItem(
            icon: Icons.shield_outlined,
            title: "Sécurité",
            subtitle: "Authentification et protection",
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Bientôt disponible")),
              );
            },
          ),
          const SizedBox(height: 8),
          SettingItem(
            icon: Icons.notifications_none_outlined,
            title: "Notifications",
            subtitle: "Préférences d'alerte",
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Bientôt disponible")),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Widget pour un seul élément de paramètre
class SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const SettingItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icône circulaire grise
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.black87, size: 22),
            ),
            const SizedBox(width: 12),

            // Texte titre + sous-titre
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ),

            // Flèche à droite
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    );
  }
}
