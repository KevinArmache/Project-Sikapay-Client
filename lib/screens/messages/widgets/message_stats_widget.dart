import 'package:flutter/material.dart';
import '../../../utils/app_spacing.dart';

class MessageStatsWidget extends StatelessWidget {
  final int totalMessages;
  final double totalVolumeCDF;
  final double totalVolumeUSD;
  final int incomingCount;
  final int outgoingCount;
  final double? exchangeRate;

  const MessageStatsWidget({
    super.key,
    required this.totalMessages,
    required this.totalVolumeCDF,
    required this.totalVolumeUSD,
    required this.incomingCount,
    required this.outgoingCount,
    this.exchangeRate,
  });

  String _formatNumber(double number) {
    final rounded = number.toStringAsFixed(2);
    final parts = rounded.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '00';
    
    String formatted = '';
    for (int i = 0; i < integerPart.length; i++) {
      if (i > 0 && (integerPart.length - i) % 3 == 0) {
        formatted += ' ';
      }
      formatted += integerPart[i];
    }
    
    if (decimalPart != '00' && double.parse(decimalPart) > 0) {
      return '$formatted,$decimalPart';
    }
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statistiques',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        AppSpacing.medium,
        
        // Grille de statistiques
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.receipt_long,
                label: 'Total',
                value: totalMessages.toString(),
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.arrow_downward,
                label: 'Entrées',
                value: incomingCount.toString(),
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.arrow_upward,
                label: 'Sorties',
                value: outgoingCount.toString(),
                color: Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
