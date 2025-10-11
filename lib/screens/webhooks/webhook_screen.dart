import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:myapp/utils/app_spacing.dart';
import '../../utils/secure_storage_service.dart';
import 'widgets/webhook_stat_card.dart';
import './widgets/dropdown_form.dart';
import 'widgets/webhook_card.dart';
import 'widgets/webhook_json.dart';

class MyWebhookPage extends StatefulWidget {
  const MyWebhookPage({super.key});

  @override
  State<MyWebhookPage> createState() => _MyWebhookPageState();
}

class _MyWebhookPageState extends State<MyWebhookPage> {
  String? _token; // ✅ Déplace ici (dans le State)
  List<String> _operators =
      []; // ✅ Liste pour stocker les opérateurs sous forme de chaînes
  String? _selectedOperator; // ✅ opérateur sélectionné
  @override
  void initState() {
    super.initState();
    _initData();
  }

  /// Charge le token puis récupère les opérateurs
  Future<void> _initData() async {
    await _loadToken();
    await getOperators(); // ✅ Appel seulement après le chargement du token
  }

  /// Récupère le token depuis le SecureStorage
  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    setState(() {
      _token = token;
    });
    print("🔑 Token chargé : $_token");
  }

  /// Appel API pour récupérer les opérateurs
  Future<void> getOperators() async {
    if (_token == null) {
      print("⚠️ Token non disponible, impossible d’appeler l’API.");
      return;
    }

    try {
      final response = await Dio().get(
        'http://10.0.2.2:3000/api/operators/', // ✅ Corrigé
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      // print("✅ Réponse opérateurs : ${response.data}");
      // // ✅ Stocke dynamiquement la liste dans _operators en tant que List<String>
      setState(() {
        if (response.data is List) {
          _operators = List<String>.from(
            (response.data as List).map((item) {
              // Si chaque opérateur est un Map avec une clé 'name', on l'utilise,
              // sinon on prend la représentation en chaîne.
              if (item is Map && item.containsKey('name')) {
                return item['name']?.toString() ?? '';
              }
              return item?.toString() ?? '';
            }),
          );
        } else {
          _operators = [];
        }
      });
    } on DioException catch (e) {
      print("❌ Erreur Dio : ${e.response?.data ?? e.message}");
    } catch (e) {
      print("⚠️ Erreur inattendue : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Configuration des Webhooks',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,

            // ----------------- GridView -----------------
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
              children: const [
                WebhookCard(
                  number: 1,
                  label: 'Total',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
                WebhookCard(
                  number: 2,
                  label: 'Actifs',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
                WebhookCard(
                  number: 3,
                  label: 'Inactifs',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
              ],
            ),
            AppSpacing.large,

            DropdownForm(_operators, _selectedOperator),
            AppSpacing.large,

            // -------------- Les webhooks --------------
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: const [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(Icons.settings_outlined, color: Colors.black),
                        SizedBox(width: 8.0),
                        Text(
                          'Webhooks configurés',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.medium,
                    MyWebhookCard(
                      label: 'Webhook Label',
                      status: true,
                      endpoint: 'https://example.com/webhook',
                      operator: 'John Doe',
                      updateAt: "ldldmklmkl",
                    ),
                    AppSpacing.medium,
                    MyWebhookCard(
                      label: 'Webhook Label',
                      status: true,
                      endpoint: 'https://example.com/webhook',
                      operator: 'John Doe',
                      updateAt: "ldldmklmkl",
                    ),
                    AppSpacing.medium,
                    MyWebhookCard(
                      label: 'Webhook Label',
                      status: true,
                      endpoint: 'https://example.com/webhook',
                      operator: 'John Doe',
                      updateAt: "ldldmklmkl",
                    ),
                  ],
                ),
              ),
            ),

            AppSpacing.large,
            const JsonDataFormat(),
          ],
        ),
      ),
    );
  }
}
