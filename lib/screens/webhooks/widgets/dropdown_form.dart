import 'package:flutter/material.dart';
import 'package:myapp/utils/app_spacing.dart';

class DropdownForm extends StatefulWidget {
  final List<Map<String, dynamic>> operators;
  final Map<String, dynamic>? selectedOperator;

  final Function(String label) onLabelChanged;
  final Function(Map<String, dynamic>) onOperatorChanged;
  final Function(String endpoint) onEndpointChanged;
  final Future<void> Function() onSubmit;

  const DropdownForm({
    super.key,
    required this.operators,
    this.selectedOperator,
    required this.onLabelChanged,
    required this.onOperatorChanged,
    required this.onEndpointChanged,
    required this.onSubmit,
  });

  @override
  State<DropdownForm> createState() => _DropdownFormState();
}

class _DropdownFormState extends State<DropdownForm> {
  bool _isExpanded = false;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  Map<String, dynamic>? _selectedOperator;

  @override
  void initState() {
    super.initState();
    _urlController.text = "https://votre-api.com/webhook";
    _initSelectedOperator();
  }

  void _initSelectedOperator() {
    // Initialise l'opérateur sélectionné : soit celui passé en paramètre, soit le premier de la liste
    if (widget.selectedOperator != null) {
      _selectedOperator = widget.selectedOperator;
    } else if (widget.operators.isNotEmpty) {
      _selectedOperator = widget.operators[0];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onOperatorChanged(_selectedOperator!);
      });
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _toggleExpansion() => setState(() => _isExpanded = !_isExpanded);

  void _cancelForm() {
    setState(() {
      _isExpanded = false;
      _nomController.clear();
      _selectedOperator = null;
    });
  }

  Future<void> _saveForm() async {
    final label = _nomController.text.trim();
    final operator = _selectedOperator;
    final endpoint = _urlController.text.trim();

    if (label.isEmpty || operator == null || endpoint.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tous les champs sont obligatoires.")),
      );
      return;
    }

    widget.onLabelChanged(label);
    widget.onOperatorChanged(operator);
    widget.onEndpointChanged(endpoint);

    await widget.onSubmit();
    setState(() => _isExpanded = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: _isExpanded ? _buildExpandedForm() : _buildCollapsedState(),
    );
  }

  Widget _buildCollapsedState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.add, color: Colors.black),
              SizedBox(width: 8),
              Text(
                'Ajouter un webhook',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _toggleExpansion,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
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

  Widget _buildExpandedForm() {
    return Padding(
      padding: const EdgeInsets.all(16),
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
                  SizedBox(width: 8),
                  Text(
                    'Ajouter un webhook',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _cancelForm,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                child: const Text(
                  'Annuler',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          AppSpacing.large,

          // --- Nom du webhook ---
          _buildLabel("Nom *"),
          TextField(
            controller: _nomController,
            decoration: const InputDecoration(
              hintText: 'Ex : Mon site e-commerce',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          AppSpacing.medium,

          // --- Opérateur ---
          _buildLabel("Opérateur *"),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(4),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButton<String>(
              value: _selectedOperator?['id'],
              hint: const Text('Choisir un opérateur...'),
              isExpanded: true,
              underline: const SizedBox(),
              onChanged: (String? newId) {
                if (newId != null) {
                  final selected = widget.operators.firstWhere(
                    (op) => op['id'] == newId,
                  );
                  setState(() => _selectedOperator = selected);
                  widget.onOperatorChanged(selected);
                }
              },
              items: widget.operators.map((op) {
                return DropdownMenuItem<String>(
                  value: op['id'],
                  child: Text(op['name'] ?? 'Sans nom'),
                );
              }).toList(),
            ),
          ),

          AppSpacing.medium,

          // --- URL Endpoint ---
          _buildLabel("URL Endpoint *"),
          TextField(
            controller: _urlController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          AppSpacing.large,

          // --- Bouton Enregistrer ---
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
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
  );
}
