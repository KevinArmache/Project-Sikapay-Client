import 'package:flutter/material.dart';

class MyProfilPage extends StatelessWidget {
  const MyProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return const Center(
      child: Text(
        'Bienvenue sur la page MyProfilPage',
        style: TextStyle(fontSize: 18),
      ),
    );
  }
}
