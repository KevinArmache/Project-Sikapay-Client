import 'package:flutter/material.dart';

class MyHistoricPage extends StatelessWidget {
  const MyHistoricPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return const Center(
      child: Text(
        'Bienvenue sur la page MyHistoricPage',
        style: TextStyle(fontSize: 18),
      ),
    );
  }
}
