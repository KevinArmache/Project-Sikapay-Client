import 'package:flutter/material.dart';
import '../../widgets/info_card.dart';
import '../../utils/app_spacing.dart';
import '../../widgets/dropdown_for_settings_config_operator_screen.dart';
import '../../widgets/operator_card.dart';
import 'package:dio/dio.dart';
import '../../utils/secure_storage_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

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
        baseUrl: '${dotenv.env['BASE_URL']}/api',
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

  /// 🗑️ Supprime un opérateur
  Future<void> _deleteOperator(String operatorId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: Text("Voulez-vous vraiment supprimer l'opérateur '$name' ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _dio.delete(
        '/operators/delete/$operatorId',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      debugPrint("✅ Opérateur supprimé : $operatorId");

      setState(() {
        _operators.removeWhere((op) => op['id'] == operatorId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ L’opérateur '$name' a été supprimé."),
          backgroundColor: Colors.green,
        ),
      );
    } on DioException catch (e) {
      debugPrint(
        "❌ Erreur suppression opérateur : ${e.response?.data ?? e.message}",
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Erreur : ${e.response?.data.toString() ?? 'Échec de la suppression.'}",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      debugPrint("⚠️ Erreur inattendue : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Erreur inattendue lors de la suppression."),
          backgroundColor: Colors.redAccent,
        ),
      );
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
                            id: op['id'] ?? '',
                            name: op['name'] ?? 'Inconnu',
                            isActive: isActive,
                            country_code: op['country_code'] ?? 'N/A',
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
                              _deleteOperator(op['id'], op['name']);
                            },
                            onToggle: (value) {
                              debugPrint(
                                "🔁 ${op['name']} => ${value ? 'Activé' : 'Désactivé'}",
                              );
                            },
                            webhook: op['webhook']?['label'] ?? 'Aucun webhook',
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
