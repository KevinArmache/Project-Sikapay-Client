import 'package:flutter/material.dart';
import 'package:myapp/screens/dashboard/four_boutons_grid.dart';
import '../../utils/app_spacing.dart';
import '../../utils/balance_service.dart';
import '../../utils/secure_storage_service.dart';
import '../../widgets/usage_guide_widget.dart';

class MyDashboardPage extends StatefulWidget {
  final Function(int)? onTabChanged;

  const MyDashboardPage({super.key, this.onTabChanged});

  @override
  State<MyDashboardPage> createState() => _MyDashboardPageState();
}

class _MyDashboardPageState extends State<MyDashboardPage> {
  final BalanceService _balanceService = BalanceService();
  VolumeResult? _volume;
  bool _isLoading = true;
  bool _isBalanceVisible = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  /// Initialise les données
  Future<void> _initialize() async {
    await _loadVolume();
  }

  /// Charge le volume depuis les messages
  Future<void> _loadVolume() async {
    setState(() => _isLoading = true);
    try {
      final volume = await _balanceService.calculateBalance();
      if (mounted) {
        setState(() {
          _volume = volume;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Erreur lors du chargement du volume: $e');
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

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await _loadVolume();
  }

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600),
        child: RefreshIndicator(
          onRefresh: _onRefresh,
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
                        'Volume total',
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
                              ? '${_volume?.formatCDF() ?? 'N/A'} FC'
                              : '•••••••• FC',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  if (_volume != null && _volume!.totalUSD > 0) ...[
                    AppSpacing.small,
                    Text(
                      '≈ ${_volume!.formatUSD()} USD',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  if (_volume != null && _volume!.exchangeRate == null) ...[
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
                          _volume != null && _volume!.messageCount > 0
                              ? 'Volume total de ${_volume!.messageCount} transaction${_volume!.messageCount > 1 ? 's' : ''}'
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
            if (!_isLoading)
              FourButtonsGrid(
                onTabChanged: widget.onTabChanged,
              ),
            AppSpacing.large,
            const UsageGuideWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
