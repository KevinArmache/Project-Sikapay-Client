import 'package:flutter/material.dart';

class MyMessagePage extends StatelessWidget {
  const MyMessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return const Center(
      child: Text(
        'Bienvenue sur la page MyMessagePage',
        style: TextStyle(fontSize: 18),
      ),
    );
  }
}
