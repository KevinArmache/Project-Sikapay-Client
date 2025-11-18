import 'package:flutter/material.dart'; // adapte le chemin si nécessaire
import '../../../utils/app_spacing.dart';

class FourButtonsGrid extends StatelessWidget {
  final Function(int)? onTabChanged;
  final int totalTransactions;
  final double totalVolume;
  final String memberSince;

  const FourButtonsGrid({
    super.key, 
    this.onTabChanged,
    this.totalTransactions = 0,
    this.totalVolume = 0.0,
    this.memberSince = 'N/A',
  });

  /// Formate un montant avec séparateurs de milliers
  String _formatAmount(double amount) {
    final rounded = amount.toStringAsFixed(0);
    String formatted = '';
    for (int i = 0; i < rounded.length; i++) {
      if (i > 0 && (rounded.length - i) % 3 == 0) {
        formatted += '.';
      }
      formatted += rounded[i];
    }
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2, // 2 colonnes → 2 en haut, 2 en bas
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2, // carré (largeur = hauteur)
      // padding: const EdgeInsets.all(12),
      children: [
        _buildButton(
          context,
          Icons.query_stats_outlined,
          "Transactions totales",
          totalTransactions.toString(),
          Colors.black,
          Colors.white,
          1, // Index pour Historique
        ),
        _buildButton(
          context,
          Icons.security_outlined,
          "Taux de succès",
          totalTransactions > 0 ? "100%" : "0%",
          Colors.transparent,
          Colors.black,
          1, // Index pour Historique
        ),
        _buildButton(
          context,
          Icons.credit_card,
          "Volume total",
          "${_formatAmount(totalVolume)} FC",
          Colors.transparent,
          Colors.black,
          1, // Index pour Historique (ou créer une nouvelle page)
        ),
        _buildButton(
          context,
          Icons.person_2_outlined,
          "Membre depuis",
          memberSince,
          Colors.transparent,
          Colors.black,
          3, // Index pour Messages
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context,
    IconData icon,
    String label,
    String subLabel,
    Color bgColor,
    Color textColor,
    int targetIndex,
  ) {
    return Material(
      color:
          bgColor, // Material fournit le fond pour que l'InkWell fonctionne correctement
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        // onTap: () {
        //   // Changer l'index de la bottom navigation
        //   if (onTabChanged != null) {
        //     onTabChanged!(targetIndex);
        //   }
        // },
        child: Container(
          // la couleur de fond est sur Material, ici on gère seulement la bordure et le padding
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor, size: 20),
              AppSpacing.small,
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.normal,
                  fontSize: 15,
                ),
              ),
              Text(
                subLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
