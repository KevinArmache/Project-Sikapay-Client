import 'package:flutter/material.dart';

class MyWebhookPage extends StatelessWidget {
  const MyWebhookPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return const Center(
      child: Text(
        'Bienvenue sur la page MyWebhookPage',
        style: TextStyle(fontSize: 18),
      ),
    );
  }
}
