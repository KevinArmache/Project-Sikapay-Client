import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/dashboard/dashboard_screen.dart';
import 'package:myapp/widgets/main_app_screen.dart';
import 'package:myapp/screens/content/settings_config_operator_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const storage = FlutterSecureStorage();
  final token = await storage.read(key: "auth_token");

  // ✅ Garantir que c'est bien un bool
  final bool isLoggedIn = token != null ? true : false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sikapay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: isLoggedIn ? const MainAppScreen() : const MyHomePage(),
      routes: {
        '/dashboard': (context) => const MyDashboardPage(),
        '/settings': (context) => const SettingsConfigOperatorScreen(),
      },
    );
  }
}
