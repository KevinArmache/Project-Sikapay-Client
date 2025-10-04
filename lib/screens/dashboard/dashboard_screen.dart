import 'dart:math';

import 'package:flutter/material.dart';
import 'package:myapp/screens/dashboard/four_boutons_grid.dart';
import '../../utils/app_spacing.dart';

class MyDashboardPage extends StatelessWidget {
  final Function(int)? onTabChanged;

  const MyDashboardPage({super.key, this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            const Text(
              'Tableau de bord',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            Container(
              padding: EdgeInsets.all(28.0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Solde disponible',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '32 687 500 FC',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.visibility_off_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                    ],
                  ),

                  AppSpacing.small,
                  Row(
                    children: [
                      Icon(Icons.trending_up, size: 16, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        '+2,45% depuis ce mois',
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.large,
            const Text(
              'Actions rapides',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            FourButtonsGrid(onTabChanged: onTabChanged),
            AppSpacing.large,
            const Text(
              'Transactions récentes',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            // Liste des transactions récentes (exemple statique) avec bordure par transaction status mode de paiement et heure avec entree et sortie
            ...List.generate(5, (index) {
              final isCredit = Random().nextBool();
              return Container(
                margin: EdgeInsets.only(bottom: 12.0),
                padding: EdgeInsets.all(18.0),
                decoration: BoxDecoration(
                  // ajoute une bordure grise claire autour de chaque transaction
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
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isCredit
                              ? Colors.green[100]
                              : Colors.red[100],
                          child: Icon(
                            isCredit
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: isCredit ? Colors.green : Colors.red,
                          ),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isCredit ? 'Paiement reçu' : 'Paiement envoyé',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Par carte de crédit',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${isCredit ? '+' : '-'}150 000 FC',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isCredit ? Colors.green : Colors.red,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Il y a 2 heures',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
