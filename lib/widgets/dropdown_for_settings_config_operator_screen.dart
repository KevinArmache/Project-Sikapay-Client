import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';

/// Formulaire pour ajouter ou modifier un opérateur
class OperatorConfigForm extends StatefulWidget {
  const OperatorConfigForm({super.key});

  @override
  State<OperatorConfigForm> createState() => _OperatorConfigFormState();
}

class _OperatorConfigFormState extends State<OperatorConfigForm> {
  bool _isExpanded = false;

  final TextEditingController _operatorNameController = TextEditingController();
  final TextEditingController _countryCodeController = TextEditingController();
  final TextEditingController _senderPatternController =
      TextEditingController();
  final TextEditingController _contentPatternController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _countryCodeController.text = '+243'; // Par défaut : Congo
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

  void _saveForm() {
    // TODO: Envoyer les données à ton backend ou à ta logique métier
    debugPrint('Opérateur : ${_operatorNameController.text}');
    debugPrint('Indicatif : ${_countryCodeController.text}');
    debugPrint('Expéditeur pattern : ${_senderPatternController.text}');
    debugPrint('Contenu pattern : ${_contentPatternController.text}');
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
              onPressed: _saveForm,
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
