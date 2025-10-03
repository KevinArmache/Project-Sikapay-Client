import 'package:flutter/material.dart';

class MyDashboardPage extends StatelessWidget {
  const MyDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return const Center(
      child: Text(
        'Bienvenue sur la page MyDashboardPage',
        style: TextStyle(fontSize: 18),
      ),
    );
  }
}
