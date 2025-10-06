import 'package:flutter/material.dart';
import '../screens/auth/widgets/logo_widget.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Function(int)? onTabChanged;
  const MyAppBar({super.key, this.onTabChanged});

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white, // Fond blanc
      elevation: 0, // Supprime l'ombre/contour
      surfaceTintColor: Colors.transparent, // Supprime l'effet de teinte
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: LogoWidget(radius: 20),
      ),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Sikapay',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2), // Espace entre le titre et le sous-titre
              Text(
                'Bienvenue sur la platefomre', // Exemple de sous-titre
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.black,
                ),
                onPressed: () {
                  // Action à effectuer lors du clic sur l'icône de notification
                },
              ),
              IconButton(
                icon: Icon(Icons.dark_mode_outlined, color: Colors.black),
                onPressed: () {
                  // Action à effectuer lors du clic sur l'icône de notification
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
