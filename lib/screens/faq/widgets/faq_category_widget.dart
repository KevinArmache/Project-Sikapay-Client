import 'package:flutter/material.dart';
import '../faq_data.dart';
import 'faq_item_widget.dart';

class FaqCategoryWidget extends StatelessWidget {
  final FaqCategory category;
  final String searchQuery;

  const FaqCategoryWidget({
    super.key,
    required this.category,
    this.searchQuery = '',
  });

  @override
  Widget build(BuildContext context) {
    // Filtrer les items selon la recherche
    final filteredItems = searchQuery.isEmpty
        ? category.items
        : category.items.where((item) {
            final lowerQuery = searchQuery.toLowerCase();
            return item.question.toLowerCase().contains(lowerQuery) ||
                item.answer.toLowerCase().contains(lowerQuery);
          }).toList();

    if (filteredItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête de catégorie
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          decoration: BoxDecoration(
            color: category.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            children: [
              Icon(
                category.icon,
                color: category.color,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                category.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: category.color,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${filteredItems.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Liste des questions
        ...filteredItems.map((item) => FaqItemWidget(
          item: item,
          categoryColor: category.color,
          searchQuery: searchQuery,
        )).toList(),
        
        const SizedBox(height: 24),
      ],
    );
  }
}
