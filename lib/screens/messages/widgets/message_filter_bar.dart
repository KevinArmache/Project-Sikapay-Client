import 'package:flutter/material.dart';

enum MessageFilter {
  all,
  incoming,
  outgoing,
}

class MessageFilterBar extends StatelessWidget {
  final MessageFilter currentFilter;
  final Function(MessageFilter) onFilterChanged;

  const MessageFilterBar({
    super.key,
    required this.currentFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildFilterButton(
            label: 'Tous',
            filter: MessageFilter.all,
            icon: Icons.all_inbox,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterButton(
            label: 'Entrées',
            filter: MessageFilter.incoming,
            icon: Icons.arrow_downward,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterButton(
            label: 'Sorties',
            filter: MessageFilter.outgoing,
            icon: Icons.arrow_upward,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterButton({
    required String label,
    required MessageFilter filter,
    required IconData icon,
  }) {
    final isSelected = currentFilter == filter;
    
    Color getColor() {
      if (!isSelected) return Colors.grey.shade300;
      switch (filter) {
        case MessageFilter.all:
          return Colors.blue;
        case MessageFilter.incoming:
          return Colors.green;
        case MessageFilter.outgoing:
          return Colors.red;
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onFilterChanged(filter),
        borderRadius: BorderRadius.circular(8.0),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
          decoration: BoxDecoration(
            color: isSelected ? getColor().withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: getColor(),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? getColor() : Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? getColor() : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
