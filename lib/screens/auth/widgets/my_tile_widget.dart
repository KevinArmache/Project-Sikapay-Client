import 'package:flutter/material.dart';

class MyTileWidget extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final double borderWidth;
  final Color borderColor;
  final double spacing; // espace entre icône et texte
  final double
  verticalPadding; // optionnel pour l'espacement vertical entre tiles

  const MyTileWidget({
    super.key,
    required this.text,
    this.icon = Icons.check,
    this.iconColor = Colors.green,
    this.iconSize = 10,
    this.borderWidth = 2,
    this.borderColor = Colors.green,
    this.spacing = 8,
    this.verticalPadding = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(2), // padding intérieur icône
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Icon(icon, color: iconColor, size: iconSize),
          ),
          SizedBox(width: spacing), // espace icône → texte
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
