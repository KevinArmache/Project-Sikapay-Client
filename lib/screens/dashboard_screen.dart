import 'package:flutter/material.dart';

class MyDashboardPage extends StatelessWidget {
  const MyDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
        leading: null, // 🔥 force la suppression
      ),

      body: const Center(child: Text('Welcome to the Dashboard!')),
    );
  }
}
