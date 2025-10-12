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
  String? _token;
  List<Map<String, dynamic>> _operators = [];
  Map<String, dynamic>? _selectedOperator;
  String? _label;
  String? _endpoint;
  Map<String, dynamic>? _userinfo;

  @override
  void initState() {
    super.initState();
    _initData();
    _loadUserData();
  }

  // charger les infos user de secure storage
  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    setState(() => _userinfo = user);
  }

  /// 🔐 Charge le token puis récupère les opérateurs
  Future<void> _initData() async {
    await _loadToken();
    await getOperators(); // ✅ Appel seulement après le chargement du token
  }

  /// 🔐 Récupère le token depuis le SecureStorage
  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    setState(() => _token = token);
    print("🔑 Token chargé : $_token");
  }

  /// 📡 Appel API pour récupérer les opérateurs
  Future<void> getOperators() async {
    if (_token == null) {
      print("⚠️ Token non disponible, impossible d’appeler l’API.");
      return;
    }

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: 'http://10.0.2.2:3000/api',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
        ),
      );

      final response = await dio.get(
        '/operators',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      print("✅ Réponse opérateurs : ${response.data}");
      setState(() {
        if (response.data is List) {
          _operators = List<Map<String, dynamic>>.from(response.data);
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

  /// 🧩 Crée un webhook
  Future<void> createWebhook() async {
    if (_token == null) {
      print("⚠️ Token non disponible, impossible d’appeler l’API.");
      return;
    }
    print("user : $_userinfo");

    if (_selectedOperator == null || _label == null || _endpoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Remplissez tous les champs avant de créer un webhook.",
          ),
        ),
      );
      return;
    }

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: 'http://10.0.2.2:3000/api',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Authorization': 'Bearer $_token'},
        ),
      );
      print(
        "🧩 Création du webhook avec : label=$_label, operator=${_selectedOperator?['id']}, endpoint=$_endpoint",
      );
      final response = await dio.post(
        '/webhooks/create',
        data: {
          "label": _label,
          "operator": _selectedOperator?['id'], // ✅ on envoie seulement l’ID
          "endpoint": _endpoint,
          "user":
              _userinfo?['id'], // Envoyer les infos utilisateur si nécessaire
        },
      );

      print("✅ Webhook créé avec succès : ${response.data}");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Webhook créé avec succès ✅"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on DioException catch (e) {
      print("❌ Erreur Dio : ${e.response?.data ?? e.message}");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur : ${e.response?.data ?? e.message}"),
            backgroundColor: Colors.red,
          ),
        );
      }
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

            // ----------------- Statistiques -----------------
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

            // ----------------- Formulaire -----------------
            DropdownForm(
              operators: _operators,
              selectedOperator: _selectedOperator,
              onLabelChanged: (value) => setState(() => _label = value),
              onOperatorChanged: (value) =>
                  setState(() => _selectedOperator = value),
              onEndpointChanged: (value) => setState(() => _endpoint = value),
              onSubmit: createWebhook,
            ),
            AppSpacing.large,

            // ----------------- Webhooks Configurés -----------------
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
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
                      updateAt: "2025-10-10",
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
