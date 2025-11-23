import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:myapp/utils/app_spacing.dart';
import '../../utils/secure_storage_service.dart';
import 'widgets/webhook_stat_card.dart';
import './widgets/dropdown_form.dart';
import 'widgets/webhook_list_item.dart';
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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _setupDio();
    _initializeData();
  }

  void _setupDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: '${dotenv.get('API_URL')}/api',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
  }

  Future<void> _initializeData() async {
    setState(() => _isLoading = true);
    await _loadToken();
    await _loadUserData();
    await Future.wait([
      _fetchOperators(),
      _fetchWebhooks(),
    ]);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    if (token == null) return;
    setState(() => _token = token);
  }

  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    if (user != null) {
      setState(() => _userInfo = user);
    }
  }

  Future<void> _fetchOperators() async {
    if (_token == null || _userInfo == null) return;

    try {
      final response = await _dio.get(
        '/operators/${_userInfo!['id']}',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      if (response.data is List) {
        setState(() {
          _operators = List<Map<String, dynamic>>.from(response.data);
        });
      }
    } catch (e) {
      debugPrint("⚠️ Erreur opérateurs : $e");
    }
  }

  Future<void> _fetchWebhooks() async {
    if (_token == null || _userInfo == null) return;

    try {
      final response = await _dio.get(
        '/webhooks/${_userInfo!['id']}',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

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
    } catch (e) {
      debugPrint("⚠️ Erreur webhooks : $e");
    }
  }

  Future<void> _createWebhook() async {
    if (_token == null) {
      _showSnack("Token manquant. Veuillez vous reconnecter.", isError: true);
      return;
    }

    try {
      await _dio.post(
        '/webhooks/create',
        data: {
          "label": _label,
          "operator_id": _selectedOperator?['id'],
          "endpoint": _endpoint,
          "user_id": _userInfo?['id'],
        },
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      _showSnack("Webhook créé avec succès ✅");
      await _fetchWebhooks();
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? e.response?.data['message'] ?? e.message
          : e.message;
      _showSnack("Erreur API : $message", isError: true);
    } catch (e) {
      _showSnack("Erreur inattendue : $e", isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      _fetchOperators(),
      _fetchWebhooks(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.black));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: Colors.black,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const Text(
                        'Configuration des Webhooks',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gérez vos URLs de callback pour recevoir les notifications de paiement en temps réel.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      AppSpacing.large,

                      // 🔹 Statistiques
                      Row(
                        children: [
                          Expanded(
                            child: WebhookStatCard(
                              number: _totalWebhooks,
                              label: 'Total',
                              textColor: Colors.blue.shade900,
                              bgColor: Colors.blue.shade50,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: WebhookStatCard(
                              number: _activeWebhooks,
                              label: 'Actifs',
                              textColor: Colors.green.shade900,
                              bgColor: Colors.green.shade50,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: WebhookStatCard(
                              number: _inactiveWebhooks,
                              label: 'Inactifs',
                              textColor: Colors.red.shade900,
                              bgColor: Colors.red.shade50,
                            ),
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

                      // 🔹 Liste des webhooks
                      const Row(
                        children: [
                          Icon(Icons.list_alt, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Vos Webhooks',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),

                // 🔹 Liste dynamique
                if (_webhooks.isEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Icon(Icons.cloud_off, size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              "Aucun webhook configuré",
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final wh = _webhooks[index];
                          return WebhookListItem(
                            label: wh['label'] ?? 'Sans nom',
                            status: wh['isActive'] ?? false,
                            endpoint: wh['endpoint'] ?? '—',
                            operator: wh['operator'] != null ? wh['operator']['name'] : '—',
                            updateAt: wh['updated_at'] ?? '',
                          );
                        },
                        childCount: _webhooks.length,
                      ),
                    ),
                  ),

                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverToBoxAdapter(
                    child: const JsonDataFormat(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
