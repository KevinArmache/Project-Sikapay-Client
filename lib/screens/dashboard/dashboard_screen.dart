import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/screens/dashboard/four_boutons_grid.dart';
import '../../utils/app_spacing.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/usage_guide_widget.dart';

class MyDashboardPage extends StatefulWidget {
  final Function(int)? onTabChanged;

  const MyDashboardPage({super.key, this.onTabChanged});

  @override
  State<MyDashboardPage> createState() => _MyDashboardPageState();
}

class _MyDashboardPageState extends State<MyDashboardPage> {

  @override
  void initState() {
    super.initState();
    // Charger les données au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DashboardProvider>(context, listen: false).loadVolume();
    });
  }

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await Provider.of<DashboardProvider>(context, listen: false).refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final volume = provider.volume;
        final isLoading = provider.isLoading;
        final isBalanceVisible = provider.isBalanceVisible;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  const Text(
                    'Tableau de bord',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  AppSpacing.medium,
                  Container(
                    padding: const EdgeInsets.all(28.0),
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
                            const Text(
                              'Volume total',
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                            IconButton(
                              icon: Icon(
                                isBalanceVisible
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                              onPressed: provider.toggleBalanceVisibility,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            if (isLoading)
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            else
                              Text(
                                isBalanceVisible
                                    ? '${volume?.formatCDF() ?? 'N/A'} FC'
                                    : '•••••••• FC',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                        if (volume != null && volume.totalUSD > 0) ...[
                          AppSpacing.small,
                          Text(
                            '≈ ${volume.formatUSD()} USD',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                        if (volume != null && volume.exchangeRate == null) ...[
                          AppSpacing.small,
                          Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange[300]),
                              const SizedBox(width: 4),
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
                            const Icon(Icons.info_outline, size: 16, color: Colors.white70),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                volume != null && volume.messageCount > 0
                                    ? 'Volume total de ${volume.messageCount} transaction${volume.messageCount > 1 ? 's' : ''}'
                                    : 'Aucune transaction',
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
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
                  if (!isLoading)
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
      },
    );
  }
}
