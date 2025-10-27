import 'package:flutter/material.dart';

/// ✅ Fonction globale pour afficher un SnackBar
void showSnackBar(
  BuildContext context,
  String message, {
  bool persistent = false, // 👈 option pour laisser le snackbar ouvert
  Color backgroundColor = Colors.black87,
  Color textColor = Colors.white,
}) {
  final snackBar = SnackBar(
    content: Text(message, style: TextStyle(color: textColor)),
    backgroundColor: backgroundColor,
    duration: persistent
        ? const Duration(days: 1) // 👈 garde le snackbar affiché "indéfiniment"
        : const Duration(seconds: 3), // durée normale sinon
    action: persistent
        ? SnackBarAction(
            label: 'FERMER',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          )
        : null,
  );

  // Ferme le précédent snackbar si un autre est déjà affiché
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}
