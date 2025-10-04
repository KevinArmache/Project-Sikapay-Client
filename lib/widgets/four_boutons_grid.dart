import 'package:flutter/material.dart';
import '../screens/content/historic_screen.dart'; // adapte le chemin si nécessaire
import '../utils/app_spacing.dart';

class FourButtonsGrid extends StatelessWidget {
  const FourButtonsGrid({super.key});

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
          Icons.add,
          "Validation",
          Colors.black,
          Colors.white,
          const MyHistoricPage(),
        ),
        _buildButton(
          context,
          Icons.history,
          "Historique",
          Colors.transparent,
          Colors.black,
          const MyHistoricPage(),
        ),
        _buildButton(
          context,
          Icons.credit_card,
          "Transactions",
          Colors.transparent,
          Colors.black,
          const MyHistoricPage(),
        ),
        _buildButton(
          context,
          Icons.chat_bubble_outline,
          "Messagerie",
          Colors.transparent,
          Colors.black,
          const MyHistoricPage(),
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context,
    IconData icon,
    String label,
    Color bgColor,
    Color textColor,
    Widget page,
  ) {
    return Material(
      color:
          bgColor, // Material fournit le fond pour que l'InkWell fonctionne correctement
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // navigation vers la page fournie
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        },
        child: Container(
          // la couleur de fond est sur Material, ici on gère seulement la bordure et le padding
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(14),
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
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
