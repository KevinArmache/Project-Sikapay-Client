import 'package:flutter/material.dart';
import "../../../utils/app_spacing.dart";

class WebhookCard extends StatelessWidget {
  final int number;
  final String label;
  final Color bgColor;
  final Color textColor;
  final VoidCallback? onTap;

  const WebhookCard({
    super.key,
    required this.number,
    required this.label,
    required this.bgColor,
    required this.textColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap:
            onTap ??
            () {
              debugPrint('Webhook $number cliqué');
            },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.transparent.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$number',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: label == 'Actifs'
                      ? Colors.green
                      : textColor, // ✅ condition
                ),
              ),
              AppSpacing.small,
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.normal,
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
