import 'package:flutter/material.dart';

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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _urlController.text = "https://votre-api.com/webhook";
    _initSelectedOperator();
  }

  void _initSelectedOperator() {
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

    setState(() => _isLoading = true);

    widget.onLabelChanged(label);
    widget.onOperatorChanged(operator);
    widget.onEndpointChanged(endpoint);

    await widget.onSubmit();
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        _isExpanded = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: _isExpanded ? _buildExpandedForm() : _buildCollapsedState(),
    );
  }

  Widget _buildCollapsedState() {
    return InkWell(
      onTap: _toggleExpansion,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ajouter un webhook',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Configurez une nouvelle URL de callback',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedForm() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Nouveau Webhook',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: _cancelForm,
                icon: const Icon(Icons.close),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- Nom du webhook ---
          _buildTextField(
            controller: _nomController,
            label: "Nom du webhook",
            hint: "Ex : Mon site e-commerce",
            icon: Icons.label_outline,
          ),
          const SizedBox(height: 16),

          // --- Opérateur ---
          _buildLabel("Opérateur"),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedOperator?['id'],
                hint: const Text('Choisir un opérateur...'),
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down),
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
          ),

          const SizedBox(height: 16),

          // --- URL Endpoint ---
          _buildTextField(
            controller: _urlController,
            label: "URL de callback",
            hint: "https://...",
            icon: Icons.link,
          ),
          const SizedBox(height: 24),

          // --- Boutons ---
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _cancelForm,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Annuler',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Enregistrer',
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade600),
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.black),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: Colors.black87,
      ),
    ),
  );
}
