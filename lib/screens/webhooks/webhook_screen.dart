import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:myapp/utils/app_spacing.dart';
import '../../utils/secure_storage_service.dart';
import 'widgets/webhook_stat_card.dart';
import './widgets/dropdown_form.dart';
import 'widgets/webhook_card.dart';
import 'widgets/webhook_json.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MyWebhookPage extends StatefulWidget {
  const MyWebhookPage({super.key});

  @override
  State<MyWebhookPage> createState() => _MyWebhookPageState();
}

class _MyWebhookPageState extends State<MyWebhookPage> {
  String? _token;
  Map<String, dynamic>? _userInfo;

  List<Map<String, dynamic>> _operators = [];
  List<Map<String, dynamic>> _webhooks = [];

  Map<String, dynamic>? _selectedOperator;
  String? _label;
  String? _endpoint;

  int _totalWebhooks = 0;
  int _activeWebhooks = 0;
  int _inactiveWebhooks = 0;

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
        baseUrl: '${dotenv.get('API_URL')}/api',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
  }

  /// 🧩 Charge le token + infos utilisateur + opérateurs + webhooks
  Future<void> _initializeData() async {
    await _loadToken();
    await _loadUserData();
    await _fetchOperators();
    await _fetchWebhooks();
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
    if (_token == null || _userInfo == null) {
      debugPrint("⚠️ Token ou userInfo manquant pour les opérateurs.");
      return;
    }

    try {
      final response = await _dio.get(
        '/operators/${_userInfo!['id']}',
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

  /// 📡 Récupère les webhooks par userId
  Future<void> _fetchWebhooks() async {
    if (_token == null || _userInfo == null) {
      debugPrint("⚠️ Token ou userInfo manquant pour les webhooks.");
      return;
    }

    try {
      final response = await _dio.get(
        '/webhooks/${_userInfo!['id']}',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      debugPrint("✅ Réponse webhooks : ${response.data}");

      if (response.data is List) {
        final webhooks = List<Map<String, dynamic>>.from(response.data);

        final total = webhooks.length;
        final actifs = webhooks.where((w) => w['isActive'] == true).length;
        final inactifs = total - actifs;

        setState(() {
          _webhooks = webhooks;
          _totalWebhooks = total;
          _activeWebhooks = actifs;
          _inactiveWebhooks = inactifs;
        });
      }
    } on DioException catch (e) {
      debugPrint("❌ Erreur Dio webhooks : ${e.response?.data ?? e.message}");
    } catch (e) {
      debugPrint("⚠️ Erreur inattendue webhooks : $e");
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
        '/webhooks/create',
        data: {
          "label": _label,
          "operator_id": _selectedOperator?['id'],
          "endpoint": _endpoint,
          "user_id": _userInfo?['id'],
        },
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      debugPrint("✅ Webhook créé : ${response.data}");
      _showSnack("Webhook créé avec succès ✅");

      // 🔁 Recharge les webhooks après création
      await _fetchWebhooks();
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

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await Future.wait([
      _fetchOperators(),
      _fetchWebhooks(),
    ]);
  }

  // ------------------ UI ------------------
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
            const Text(
              'Configuration des Webhooks',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,

            // 🔹 Statistiques dynamiques
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
              children: [
                WebhookCard(
                  number: _totalWebhooks,
                  label: 'Total',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
                WebhookCard(
                  number: _activeWebhooks,
                  label: 'Actifs',
                  bgColor: Colors.transparent,
                  textColor: Colors.black,
                ),
                WebhookCard(
                  number: _inactiveWebhooks,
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
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Row(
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
                    if (_webhooks.isEmpty)
                      const Text(
                        "Aucun webhook configuré pour le moment.",
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      Column(
                        children: _webhooks.map((wh) {
                          return MyWebhookCard(
                            label: wh['label'] ?? 'Sans nom',
                            status: wh['isActive'] ?? false,
                            endpoint: wh['endpoint'] ?? '—',
                            operator: wh['operator']['name'] ?? '—',
                            updateAt: wh['updated_at'] ?? '',
                          );
                        }).toList(),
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
      ),
    );
  }
}
