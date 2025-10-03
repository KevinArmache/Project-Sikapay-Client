import 'package:flutter/material.dart';

/// ✅ Fonction globale pour afficher un SnackBar
void showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
