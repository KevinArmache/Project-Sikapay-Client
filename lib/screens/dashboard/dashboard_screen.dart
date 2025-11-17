import 'dart:math';

import 'package:flutter/material.dart';
import 'package:myapp/screens/dashboard/four_boutons_grid.dart';
import '../../utils/app_spacing.dart';
import '../../utils/balance_service.dart';

class MyDashboardPage extends StatefulWidget {
  final Function(int)? onTabChanged;

  const MyDashboardPage({super.key, this.onTabChanged});

  @override
  State<MyDashboardPage> createState() => _MyDashboardPageState();
}

class _MyDashboardPageState extends State<MyDashboardPage> {
  final BalanceService _balanceService = BalanceService();
  BalanceService.BalanceResult? _balance;
  bool _isLoading = true;
  bool _isBalanceVisible = true;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  /// Charge le solde depuis les messages
  Future<void> _loadBalance() async {
    setState(() => _isLoading = true);
    try {
      final balance = await _balanceService.calculateBalance();
      if (mounted) {
        setState(() {
          _balance = balance;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Erreur lors du chargement du solde: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Bascule la visibilité du solde
  void _toggleBalanceVisibility() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Solde disponible',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      IconButton(
                        icon: Icon(
                          _isBalanceVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: _toggleBalanceVisibility,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      if (_isLoading)
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else
                        Text(
                          _isBalanceVisible
                              ? '${_balance?.formatCDF() ?? 'N/A'} FC'
                              : '•••••••• FC',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  if (_balance != null && _balance!.totalUSD > 0) ...[
                    AppSpacing.small,
                    Text(
                      '≈ ${_balance!.formatUSD()} USD',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  if (_balance != null && _balance!.exchangeRate == null) ...[
                    AppSpacing.small,
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange[300]),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Taux de change indisponible',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[300],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  AppSpacing.small,
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.white70),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _balance != null && _balance!.messageCount > 0
                              ? 'Basé sur ${_balance!.messageCount} transaction${_balance!.messageCount > 1 ? 's' : ''}'
                              : 'Aucune transaction',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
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
            // Bouton pour rafraîchir le solde
            AppSpacing.medium,
            Center(
              child: OutlinedButton.icon(
                onPressed: _loadBalance,
                icon: Icon(Icons.refresh),
                label: Text('Rafraîchir le solde'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
