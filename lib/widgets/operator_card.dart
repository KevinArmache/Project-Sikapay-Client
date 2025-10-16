import 'package:flutter/material.dart';

class OperatorCard extends StatelessWidget {
  final String id;
  final String name;
  final bool isActive;
  final String country_code;
  final String description;
  final String prefix;
  final String senderPattern;
  final String contentPattern;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;
  final String webhook;

  const OperatorCard({
    super.key,
    required this.id,
    required this.name,
    required this.isActive,
    required this.country_code,
    required this.description,
    required this.prefix,
    required this.senderPattern,
    required this.contentPattern,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
    required this.webhook,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Titre + Switch ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: isActive ? Colors.green : Colors.grey,
                            size: 10,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isActive ? "Actif" : "Inactif",
                            style: TextStyle(
                              color: isActive ? Colors.green : Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(value: isActive, onChanged: onToggle),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.phone_outlined, color: Colors.black, size: 16),
                const SizedBox(width: 4),
                Text(
                  "Indicatif: $country_code",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            // --- Pattern Expéditeur ---
            Text(
              "PATTERN EXPÉDITEUR",
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            _buildPatternBox(senderPattern),

            const SizedBox(height: 10),

            // --- Pattern Contenu ---
            Text(
              "PATTERN CONTENU",
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            _buildPatternBox(contentPattern, maxLines: 3),
            // --- Webhook ---
            const SizedBox(height: 10),
            Text(
              "WEBHOOK",
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            _buildPatternBox(webhook),

            const SizedBox(height: 16),
            // --- Boutons ---
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text("Modifier"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  tooltip: "Supprimer",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatternBox(String text, {int maxLines = 1}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontFamily: "monospace", fontSize: 13),
      ),
    );
  }
}
