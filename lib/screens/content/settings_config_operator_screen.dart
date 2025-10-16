import 'package:flutter/material.dart';
import '../../widgets/info_card.dart';
import '../../utils/app_spacing.dart';
import '../../widgets/dropdown_for_settings_config_operator_screen.dart';
import '../../widgets/operator_card.dart';
import 'package:dio/dio.dart';
import '../../utils/secure_storage_service.dart';

class SettingsConfigOperatorScreen extends StatefulWidget {
  static const routeName = '/settings';

  const SettingsConfigOperatorScreen({super.key});

  @override
  State<SettingsConfigOperatorScreen> createState() =>
      _SettingsConfigOperatorScreenState();
}

class _SettingsConfigOperatorScreenState
    extends State<SettingsConfigOperatorScreen> {
  String? _token;
  Map<String, dynamic>? _userInfo;
  List<Map<String, dynamic>> _operators = [];
  late Dio _dio;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadToken();
    await _loadUserData();
    _setupDio();
    await _fetchOperators();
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
          _loading = false;
        });
      } else {
        setState(() {
          _operators = [];
          _loading = false;
        });
      }
    } on DioException catch (e) {
      debugPrint("❌ Erreur Dio opérateurs : ${e.response?.data ?? e.message}");
      setState(() => _loading = false);
    } catch (e) {
      debugPrint("⚠️ Erreur inattendue opérateurs : $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuration des opérateurs')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _fetchOperators,
                  child: ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      InfoCard(
                        text:
                            "Configurez ici les règles de reconnaissance pour chaque opérateur mobile money. Ces règles permettent d'identifier automatiquement les SMS de paiement reçus.",
                      ),
                      AppSpacing.large,
                      OperatorConfigForm(),
                      AppSpacing.large,
                      const Text(
                        'Configuration des opérateurs',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppSpacing.medium,

                      // 🟢 MAP DES OPÉRATEURS DYNAMIQUES
                      ..._operators.map((op) {
                        final isActive = op['active'] == true;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: OperatorCard(
                            name: op['name'] ?? 'Inconnu',
                            isActive: isActive,
                            description:
                                op['description'] ??
                                "Aucune description fournie",
                            prefix: op['prefix'] ?? '',
                            senderPattern: op['sender_pattern'] ?? '',
                            contentPattern: op['content_pattern'] ?? '',
                            onEdit: () {
                              debugPrint("✏️ Modifier ${op['name']}");
                            },
                            onDelete: () {
                              debugPrint("🗑️ Supprimer ${op['name']}");
                            },
                            onToggle: (value) {
                              debugPrint(
                                "🔁 ${op['name']} => ${value ? 'Activé' : 'Désactivé'}",
                              );
                              // TODO: requête PUT vers ton API pour changer l'état
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
