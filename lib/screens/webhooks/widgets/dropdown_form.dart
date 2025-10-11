import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';

class DropdownForm extends StatefulWidget {
  final List<dynamic> operators; // ✅ Liste dynamique (vient de l’API)
  final String? selectedOperator;

  const DropdownForm(this.operators, this.selectedOperator, {super.key});

  @override
  State<DropdownForm> createState() => _DropdownFormState();
}

class _DropdownFormState extends State<DropdownForm> {
  bool _isExpanded = false;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  String? _selectedOperator;

  @override
  void initState() {
    super.initState();
    _urlController.text = 'https://votre-api.com/webhook';
    _selectedOperator = widget.selectedOperator;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _cancelForm() {
    setState(() {
      _isExpanded = false;
      _nomController.clear();
      _selectedOperator = null;
    });
  }

  void _saveForm() {
    // 🔒 Tu peux ici envoyer les données au backend
    print("Nom webhook: ${_nomController.text}");
    print("Opérateur: $_selectedOperator");
    print("URL: ${_urlController.text}");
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
      child: _isExpanded ? _buildExpandedForm() : _buildCollapsedState(),
    );
  }

  Widget _buildCollapsedState() {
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
                'Ajouter un webhook',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
            onPressed: _toggleExpansion,
            child: const Text(
              'Nouveau',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Header ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.add, color: Colors.black),
                  SizedBox(width: 8.0),
                  Text(
                    'Ajouter un webhook',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
                onPressed: _cancelForm,
                child: const Text(
                  'Annuler',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ],
          ),
          AppSpacing.large,

          // --- Nom du webhook ---
          const Text(
            'Nom *',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nomController,
            decoration: const InputDecoration(
              hintText: 'Ex : mon site de vente de chaussures',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          AppSpacing.medium,

          // --- Opérateur ---
          const Text(
            'Opérateur *',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          AppSpacing.small,
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: DropdownButton<String>(
                value: _selectedOperator,
                hint: const Text('Choisir...'),
                isExpanded: true,
                underline: const SizedBox(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedOperator = newValue;
                  });
                },
                // ✅ Mapping dynamique des opérateurs reçus
                items: widget.operators.map<DropdownMenuItem<String>>((op) {
                  final name = op is Map ? op["name"] : op.toString();
                  return DropdownMenuItem<String>(
                    value: name,
                    child: Text(name),
                  );
                }).toList(),
              ),
            ),
          ),
          AppSpacing.medium,

          // --- URL ---
          const Text(
            'URL Endpoint *',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          AppSpacing.small,
          TextField(
            controller: _urlController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          const SizedBox(height: 20),

          // --- Bouton Enregistrer ---
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
              onPressed: _saveForm,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save_alt_outlined, color: Colors.white),
                  SizedBox(width: 4.0),
                  Text(
                    'Enregistrer',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
