import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';

class MyWebhookPage extends StatelessWidget {
  const MyWebhookPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ Pas de Scaffold ici selon ta demande
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            const Text(
              'Configuration des Webhooks',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            // ----------------- GridView -----------------
            GridView.count(
              shrinkWrap: true, // important pour ListView
              physics:
                  const NeverScrollableScrollPhysics(), // pour ne pas scroller deux fois
              crossAxisCount: 3, // 3 cartes par ligne
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1, // carré
              children: List.generate(3, (index) {
                return _buildCard(
                  number: index + 1,
                  label: 'Webhook ${index + 1}',
                  bgColor: Colors.white,
                  textColor: Colors.black,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------- Widget Carte -----------------
Widget _buildCard({
  required int number,
  required String label,
  required Color bgColor,
  required Color textColor,
}) {
  return Material(
    color: bgColor,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {},
      child: Container(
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
            Text(
              '$number', // chiffre en haut
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label, // texte en bas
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
