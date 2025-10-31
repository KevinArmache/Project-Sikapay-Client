import 'package:flutter/material.dart';

class PaymentCard extends StatelessWidget {
  final String operateur;
  final double montant;
  final String devise;
  final String expediteur;
  final String reference;
  final String date;
  final String message; // ✅ Ajout du message complet

  const PaymentCard({
    super.key,
    required this.operateur,
    required this.montant,
    required this.devise,
    required this.expediteur,
    required this.reference,
    required this.date,
    required this.message, // ✅
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne 1: Opérateur + Montant
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  operateur,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '$montant $devise',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Ligne 2: Expéditeur
            Text('De: $expediteur'),

            const SizedBox(height: 8),

            // Ligne 3: Référence
            Text('Réf: $reference'),

            const SizedBox(height: 8),

            // Ligne 4: Date
            Text(
              date,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 12),

            // ✅ Ligne 5: Message complet
            const Divider(),
            Text(
              message,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
