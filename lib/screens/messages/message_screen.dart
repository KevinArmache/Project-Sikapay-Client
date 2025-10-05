import 'package:flutter/material.dart';
import './widgets/message_card.dart';
import '../../utils/app_spacing.dart';

class MyMessagePage extends StatelessWidget {
  const MyMessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 600),
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            const Text(
              'Boite de reception',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            PaymentCard(
              operateur: 'M-Pesa',
              montant: 25000,
              devise: 'KSH',
              expediteur: '254712345678',
              reference: 'QK123456789',
              date: '25/09/2024 14:45',
            ),
            PaymentCard(
              operateur: 'M-Pesa',
              montant: 25000,
              devise: 'KSH',
              expediteur: '254712345678',
              reference: 'QK123456789',
              date: '25/09/2024 14:45',
            ),
            PaymentCard(
              operateur: 'M-Pesa',
              montant: 25000,
              devise: 'KSH',
              expediteur: '254712345678',
              reference: 'QK123456789',
              date: '25/09/2024 14:45',
            ),
            PaymentCard(
              operateur: 'M-Pesa',
              montant: 25000,
              devise: 'KSH',
              expediteur: '254712345678',
              reference: 'QK123456789',
              date: '25/09/2024 14:45',
            ),
          ],
        ),
      ),
    );
  }
}
