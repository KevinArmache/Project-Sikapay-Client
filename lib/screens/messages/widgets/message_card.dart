import 'package:flutter/material.dart';

class PaymentCard extends StatefulWidget {
  final String operateur;
  final double montant;
  final String devise;
  final String expediteur;
  final String reference;
  final String date;
  final String message;
  final bool isCredit;

  const PaymentCard({
    super.key,
    required this.operateur,
    required this.montant,
    required this.devise,
    required this.expediteur,
    required this.reference,
    required this.date,
    required this.message,
    required this.isCredit,
  });

  @override
  State<PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends State<PaymentCard> {
  bool _isExpanded = false;

  String _formatAmount(double amount) {
    final rounded = amount.toStringAsFixed(0);
    String formatted = '';
    for (int i = 0; i < rounded.length; i++) {
      if (i > 0 && (rounded.length - i) % 3 == 0) {
        formatted += ' ';
      }
      formatted += rounded[i];
    }
    return formatted;
  }

  String _formatRelativeDate(String dateString) {
    try {
      DateTime date;
      if (dateString.contains('T')) {
        date = DateTime.parse(dateString);
      } else {
        date = DateTime.tryParse(dateString) ?? DateTime.now();
      }
      
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        if (difference.inDays == 1) return 'Hier';
        if (difference.inDays < 7) return 'Il y a ${difference.inDays} jours';
        if (difference.inDays < 30) {
          final weeks = (difference.inDays / 7).floor();
          return 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
        }
        final months = (difference.inDays / 30).floor();
        return 'Il y a $months mois';
      } else if (difference.inHours > 0) {
        return 'Il y a ${difference.inHours}h';
      } else if (difference.inMinutes > 0) {
        return 'Il y a ${difference.inMinutes}min';
      }
      return 'À l\'instant';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isCredit ? Colors.green : Colors.red;
    final icon = widget.isCredit ? Icons.arrow_downward : Icons.arrow_upward;
    final typeLabel = widget.isCredit ? 'Reçu' : 'Envoyé';

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(12.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ligne principale
                Row(
                  children: [
                    // Icône circulaire
                    CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.1),
                      radius: 24,
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 12),
                    
                    // Infos principales
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            typeLabel,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.operateur,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Montant et date
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${widget.isCredit ? '+' : '-'}${_formatAmount(widget.montant)} ${widget.devise}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatRelativeDate(widget.date),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                // Détails expandables
                if (_isExpanded) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  
                  _buildDetailRow('Expéditeur', widget.expediteur),
                  const SizedBox(height: 8),
                  _buildDetailRow('Référence', widget.reference),
                  const SizedBox(height: 12),
                  
                  Text(
                    'Message complet',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.message,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade800,
                      height: 1.4,
                    ),
                  ),
                ],
                
                // Indicateur d'expansion
                if (!_isExpanded) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Icon(
                      Icons.keyboard_arrow_up,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
