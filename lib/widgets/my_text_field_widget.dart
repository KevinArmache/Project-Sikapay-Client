import 'package:flutter/material.dart';

class MyTextFieldWidget extends StatelessWidget {
  /// Texte du label
  final String labelText;

  /// Texte d'indication (hint)
  final String hintText;

  /// Icône au début du champ
  final IconData? prefixIcon;

  /// Type de clavier (email, text, number, etc.)
  final TextInputType keyboardType;

  /// Callback quand le texte change
  final ValueChanged<String>? onChanged;

  /// Contrôleur optionnel
  final TextEditingController? controller;

  /// Bordure du champ
  final OutlineInputBorder? border;

  /// Champ masqué (mot de passe)
  final bool obscureText;

  const MyTextFieldWidget({
    super.key,
    required this.labelText,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.controller,
    this.border,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        border:
            border ??
            OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      ),
      onChanged: onChanged,
    );
  }
}
