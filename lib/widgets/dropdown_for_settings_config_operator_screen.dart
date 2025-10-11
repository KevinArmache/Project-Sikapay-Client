import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';
import 'package:dio/dio.dart';
import 'package:myapp/utils/secure_storage_service.dart';
import 'package:myapp/utils/show_snack_bar.dart';

/// Formulaire pour ajouter ou modifier un opérateur
class OperatorConfigForm extends StatefulWidget {
  const OperatorConfigForm({super.key});

  @override
  State<OperatorConfigForm> createState() => _OperatorConfigFormState();
}

class _OperatorConfigFormState extends State<OperatorConfigForm> {
  bool _isExpanded = false;
  String? _token; // ✅ variable pour stocker le token

  final TextEditingController _operatorNameController = TextEditingController();
  final TextEditingController _countryCodeController = TextEditingController();
  final TextEditingController _senderPatternController =
      TextEditingController();
  final TextEditingController _contentPatternController =
      TextEditingController();

  bool _validateForm() {
    if (_operatorNameController.text.isEmpty ||
        _countryCodeController.text.isEmpty ||
        _senderPatternController.text.isEmpty ||
        _contentPatternController.text.isEmpty) {
      showSnackBar(context, "Veuillez remplir tous les champs");
      return false;
    }

    return true;
  }

  Future<void> _registerOperator() async {
    if (!_validateForm()) return;

    if (_token == null) {
      showSnackBar(context, "Token non trouvé. Veuillez vous reconnecter.");
      return;
    }

    final operatorData = {
      "name": _operatorNameController.text.trim(),
      "sender_pattern": _senderPatternController.text.trim(),
      "content_pattern": _contentPatternController.text.trim(),
      "country_code": _countryCodeController.text.trim(),
    };
    print("token : $_token");
    // await SecureStorageService.deleteToken();
    try {
      final response = await Dio().post(
        'http://10.0.2.2:3000/api/operators/create',
        data: operatorData,
        options: Options(
          headers: {'Authorization': 'Bearer $_token'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        _showSuccessAndRedirect();
      } else {
        // 👇 Capture détaillée dans la console
        debugPrint('🚫 Erreur API (${response.statusCode})');
        debugPrint('Message: ${response.statusMessage}');
        debugPrint('Données reçues: ${response.data}');
        debugPrint('Requête envoyée: $operatorData');
        debugPrint('Token utilisé: $_token');
        debugPrint('----------------------------');

        _showError(
          "Erreur ${response.statusCode}: ${response.data['message'] ?? response.statusMessage ?? 'Accès interdit'}",
        );
      }
    } on DioException catch (dioError, stackTrace) {
      // 👇 Log plus complet pour les cas "Forbidden" ou autres erreurs
      debugPrint('--- 🚨 DioError ---');
      debugPrint('Type: ${dioError.type}');
      debugPrint('Message: ${dioError.message}');
      if (dioError.response != null) {
        debugPrint('Status code: ${dioError.response?.statusCode}');
        debugPrint('Response data: ${dioError.response?.data}');
        debugPrint('Headers: ${dioError.response?.headers}');
      }
      debugPrint('Request data: ${dioError.requestOptions.data}');
      debugPrint('----------------');

      _showError(
        "Erreur réseau (${dioError.response?.statusCode ?? 'inconnue'}) : ${dioError.response?.data ?? dioError.message}",
      );

      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // Méthode pour afficher un succès et rediriger
  void _showSuccessAndRedirect() {
    showSnackBar(context, "Opérateur enregistré avec succès");
  }

  // Méthode pour afficher une erreur simple
  void _showError(String message) {
    showSnackBar(context, message);
  }

  // Gestion centralisée des exceptions
  void _handleError(Object error, StackTrace stackTrace) {
    debugPrint('Erreur lors de l’enregistrement de l’opérateur : $error');
    debugPrintStack(stackTrace: stackTrace);

    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'HTTP POST',
        context: ErrorDescription('during operator registration POST request'),
      ),
    );

    _showError("Une erreur est survenue : $error");
  }

  @override
  void initState() {
    super.initState();
    _countryCodeController.text = '+243'; // Par défaut : Congo
    _loadToken(); // ✅ récupération du token au démarrage
  }

  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    setState(() => _token = token);
  }

  @override
  void dispose() {
    _operatorNameController.dispose();
    _countryCodeController.dispose();
    _senderPatternController.dispose();
    _contentPatternController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() => _isExpanded = !_isExpanded);
  }

  void _resetForm() {
    _operatorNameController.clear();
    _countryCodeController.text = '+243';
    _senderPatternController.clear();
    _contentPatternController.clear();
  }

  void _cancelForm() {
    _resetForm();
    setState(() => _isExpanded = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 250),
        crossFadeState: _isExpanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        firstChild: _buildCollapsedHeader(),
        secondChild: _buildExpandedForm(),
      ),
    );
  }

  /// Affichage réduit (bouton "Nouveau")
  Widget _buildCollapsedHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.add, color: Colors.black),
              SizedBox(width: 8.0),
              Text(
                'Ajouter un opérateur',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _toggleExpansion,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
            child: const Text(
              'Nouveau',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  /// Formulaire complet (état déplié)
  Widget _buildExpandedForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.add, color: Colors.black),
                  SizedBox(width: 8.0),
                  Text(
                    'Ajouter un opérateur',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _cancelForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
                child: const Text(
                  'Annuler',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),

          AppSpacing.large,

          // Nom de l’opérateur
          const Text(
            'Nom de l’opérateur *',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          AppSpacing.small,
          TextField(
            controller: _operatorNameController,
            decoration: const InputDecoration(
              hintText: 'Ex : Orange Money',
              helperText:
                  'Nom de l’opérateur à identifier. Exemple : M-PESA, Airtel Money.',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),

          AppSpacing.medium,

          // Indicatif pays
          const Text(
            'Indicatif du pays *',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          AppSpacing.small,
          TextField(
            controller: _countryCodeController,
            decoration: const InputDecoration(
              hintText: 'Ex : +243',
              helperText:
                  'Préfixe téléphonique utilisé pour ce pays. Exemple : +225, +243...',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),

          AppSpacing.medium,

          // Pattern expéditeur
          const Text(
            'Pattern expéditeur *',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          AppSpacing.small,
          TextField(
            controller: _senderPatternController,
            decoration: const InputDecoration(
              hintText: 'Ex : M-PESA ou 1133',
              helperText:
                  'Permet d’identifier l’expéditeur du SMS (nom exact, numéro court ou regex).',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),

          AppSpacing.medium,

          // Pattern contenu
          const Text(
            'Pattern contenu *',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          AppSpacing.small,
          TextField(
            controller: _contentPatternController,
            decoration: const InputDecoration(
              hintText: 'Ex : Confirmed.*received.*from.*\\d+',
              helperText:
                  'Expression régulière pour reconnaître le format du SMS de paiement.',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),

          AppSpacing.large,

          // Bouton Enregistrer
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _registerOperator,
              icon: const Icon(Icons.save_alt_outlined, color: Colors.white),
              label: const Text(
                'Enregistrer',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
