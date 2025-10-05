import 'package:flutter/material.dart';
import './widgets/message_card.dart';

class MyMessagePage extends StatelessWidget {
  const MyMessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return const Center(
      child: Column(
        children: [
          // Utilisation simple
          PaymentCard(
            operateur: 'M-Pesa',
            montant: 25000,
            devise: 'KSH',
            expediteur: '254712345678',
            reference: 'QK123456789',
            date: '25/09/2024 14:45',
          ), // Utilisation simple
          PaymentCard(
            operateur: 'M-Pesa',
            montant: 25000,
            devise: 'KSH',
            expediteur: '254712345678',
            reference: 'QK123456789',
            date: '25/09/2024 14:45',
          ), // Utilisation simple
          PaymentCard(
            operateur: 'M-Pesa',
            montant: 25000,
            devise: 'KSH',
            expediteur: '254712345678',
            reference: 'QK123456789',
            date: '25/09/2024 14:45',
          ), // Utilisation simple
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
    );
  }
}
