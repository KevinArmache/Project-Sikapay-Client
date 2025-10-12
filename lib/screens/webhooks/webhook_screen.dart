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
  Map<String, dynamic>? _userInfo;

  late final Dio _dio;

  @override
  void initState() {
    super.initState();
    _setupDio();
    _initializeData();
  }

  /// 🧱 Configure Dio avec options par défaut
  void _setupDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'http://10.0.2.2:3000/api',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
  }

  /// 🧩 Charge le token + infos utilisateur + opérateurs
  Future<void> _initializeData() async {
    await _loadToken();
    await _loadUserData();
    await _fetchOperators();
  }

  /// 🔑 Charge le token depuis le SecureStorage
  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    if (token == null) {
      debugPrint("⚠️ Aucun token trouvé");
      return;
    }
    setState(() => _token = token);
    debugPrint("🔑 Token chargé : $token");
  }

  /// 👤 Charge les infos utilisateur
  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    if (user != null) {
      setState(() => _userInfo = user);
    }
  }

  /// 📡 Récupère la liste des opérateurs
  Future<void> _fetchOperators() async {
    if (_token == null) {
      debugPrint("⚠️ Token non disponible, impossible d’appeler l’API.");
      return;
    }

    try {
      final response = await _dio.get(
        '/operators/',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      debugPrint("✅ Réponse opérateurs : ${response.data}");

      if (response.data is List) {
        setState(() {
          _operators = List<Map<String, dynamic>>.from(response.data);
        });
      } else {
        setState(() => _operators = []);
      }
    } on DioException catch (e) {
      debugPrint("❌ Erreur Dio opérateurs : ${e.response?.data ?? e.message}");
    } catch (e) {
      debugPrint("⚠️ Erreur inattendue opérateurs : $e");
    }
  }

  /// 🧩 Crée un webhook via l’API
  Future<void> _createWebhook() async {
    if (_token == null) {
      _showSnack("Token manquant. Veuillez vous reconnecter.", isError: true);
      return;
    }

    if (_selectedOperator == null ||
        (_label?.isEmpty ?? true) ||
        (_endpoint?.isEmpty ?? true)) {
      _showSnack(
        "Veuillez remplir tous les champs avant de créer un webhook.",
        isError: true,
      );
      return;
    }

    try {
      debugPrint(
        "🧩 Création du webhook : label=$_label, operator=${_selectedOperator?['id']}, endpoint=$_endpoint, user=${_userInfo?['id']}",
      );

      final response = await _dio.post(
        '/webhooks', // ✅ Simplifié (corrigé)
        data: {
          "label": _label,
          "operatorId": _selectedOperator?['id'],
          "endpoint": _endpoint,
          "userId": _userInfo?['id'],
        },
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      debugPrint("✅ Webhook créé : ${response.data}");
      _showSnack("Webhook créé avec succès ✅");
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? e.response?.data['message'] ?? e.message
          : e.message;
      _showSnack("Erreur API : $message", isError: true);
      debugPrint("❌ Erreur Dio webhook : ${e.response?.data ?? e.message}");
    } catch (e) {
      _showSnack("Erreur inattendue : $e", isError: true);
      debugPrint("⚠️ Erreur inattendue webhook : $e");
    }
  }

  /// 🧃 Snackbar utilitaire
  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  // ------------------ UI ------------------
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

            // 🔹 Statistiques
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

            // 🔹 Formulaire
            DropdownForm(
              operators: _operators,
              selectedOperator: _selectedOperator,
              onLabelChanged: (v) => setState(() => _label = v),
              onOperatorChanged: (v) => setState(() => _selectedOperator = v),
              onEndpointChanged: (v) => setState(() => _endpoint = v),
              onSubmit: _createWebhook,
            ),
            AppSpacing.large,

            // 🔹 Liste des webhooks configurés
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
