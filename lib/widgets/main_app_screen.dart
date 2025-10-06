import 'package:flutter/material.dart';
import 'package:myapp/widgets/bottom_navigation_bar.dart';
import 'app_bar.dart';
import '../screens/historic/historic_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/webhooks/webhook_screen.dart';
import '../screens/messages/message_screen.dart';
import "../screens/profil/profil_screen.dart";

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _currentIndex = 0;

  // Liste de toutes vos pages principales
  List<Widget> get _pages => [
    MyDashboardPage(onTabChanged: _onTabTapped), // Page 0 - Dashboard
    const MyHistoricPage(), // Page 1 - Historique
    const MyWebhookPage(), // Page 2 - Webhooks
    const MyMessagePage(), // Page 3 - Messages
    const MyProfilPage(), // Page 4 - Profil
  ];

  void _onTabTapped(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _currentIndex = index;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppBar(onTabChanged: _onTabTapped),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ), // Le contenu change selon l'onglet
      bottomNavigationBar: GFBottomNavBar(
        currentIndex: _currentIndex,
        onTabChanged: _onTabTapped,
      ),
    );
  }
}
