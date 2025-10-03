import 'package:flutter/material.dart';
import 'package:myapp/widgets/bottom_navigation_bar.dart';
import '../widgets/app_bar.dart';
import 'content/historic_screen.dart';
import 'content/dashboard_screen.dart';
import 'content/webhook_screen.dart';
import 'content/message_screen.dart';

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _currentIndex = 0;

  // Liste de toutes vos pages principales
  final List<Widget> _pages = [
    const MyDashboardPage(), // Page 0 - Dashboard
    const MyHistoricPage(), // Page 1 - Historique
    const MyWebhookPage(), // Page 2 - Webhooks
    const MyMessagePage(), // Page 3 - Messages
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    // Plus besoin de Navigator puisque tout est dans le même écran
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(),
      body: _pages[_currentIndex], // Le contenu change selon l'onglet
      bottomNavigationBar: GFBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: _onTabTapped,
      ),
    );
  }
}
