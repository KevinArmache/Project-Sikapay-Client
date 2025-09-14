import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

class CustomInfoTile extends StatelessWidget {
  final IconData icon; // Icône personnalisable
  final String title; // Titre
  final String subtitle; // Sous-titre
  final Color borderColor; // Couleur de la bordure
  final Color iconColor; // Couleur de l’icône

  const CustomInfoTile({
    super.key, // 👈 plus besoin de Key? key et super(key)
    required this.icon,
    required this.title,
    required this.subtitle,
    this.borderColor = const Color(0xFF696769), // valeur par défaut
    this.iconColor = Colors.black, // valeur par défaut
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 2.0),
      ),
      child: GFListTile(
        avatar: Container(
          padding: const EdgeInsets.all(2), // espace pour voir la bordure
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2.0),
          ),
          child: GFAvatar(
            backgroundColor: Colors.white,
            child: Icon(icon, color: iconColor),
          ),
        ),
        titleText: title,
        subTitleText: subtitle,
      ),
    );
  }
}
