import 'package:flutter/material.dart';
import '../../utils/app_spacing.dart';

class MyProfilPage extends StatelessWidget {
  const MyProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            const Text(
              'Profil utilisateur',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
          ],
        ),
      ),
    );
  }
}
