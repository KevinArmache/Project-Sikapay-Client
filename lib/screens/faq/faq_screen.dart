import 'package:flutter/material.dart';
import 'faq_data.dart';
import 'widgets/faq_category_widget.dart';
import '../../utils/app_spacing.dart';

class MyFaqPage extends StatefulWidget {
  const MyFaqPage({super.key});

  @override
  State<MyFaqPage> createState() => _MyFaqPageState();
}

class _MyFaqPageState extends State<MyFaqPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Titre
            const Text(
              'Foire Aux Questions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,

            // Barre de recherche
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Rechercher une question...',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey.shade600),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),

            AppSpacing.large,

            // Résultats de recherche
            if (_searchQuery.isNotEmpty) ...[
              Text(
                'Résultats de recherche pour "${_searchQuery}"',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
              AppSpacing.medium,
            ],

            // Liste des catégories
            ...FaqData.categories.map((category) {
              return FaqCategoryWidget(
                category: category,
                searchQuery: _searchQuery,
              );
            }).toList(),

            // Message si aucun résultat
            if (_searchQuery.isNotEmpty &&
                !FaqData.categories.any((category) =>
                    category.items.any((item) =>
                        item.question.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                        item.answer.toLowerCase().contains(_searchQuery.toLowerCase())))) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun résultat trouvé',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Essayez avec d\'autres mots-clés',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
