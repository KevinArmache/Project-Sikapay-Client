import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/dashboard/dashboard_screen.dart';
import 'package:myapp/widgets/main_app_screen.dart';
import 'package:myapp/screens/content/settings_config_operator_screen.dart';
import 'package:myapp/utils/sms_listener.dart'; // ✅ Contient SmsListenerService
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  const storage = FlutterSecureStorage();
  final token = await storage.read(key: "auth_token");

  final bool isLoggedIn = token != null;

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
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: MainWrapper(isLoggedIn: isLoggedIn),
      routes: {
        '/dashboard': (context) => const MyDashboardPage(),
        '/settings': (context) => const SettingsConfigOperatorScreen(),
      },
    );
  }
}

class MainWrapper extends StatefulWidget {
  final bool isLoggedIn;
  const MainWrapper({super.key, required this.isLoggedIn});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  final SmsListenerService smsService = SmsListenerService(); // ✅ Corrigé

  @override
  void initState() {
    super.initState();
    initSmsService();
  }

  Future<void> initSmsService() async {
    try {
      await smsService.initialize(); // ✅ Appel correct à la méthode
      debugPrint("✅ Service SMS initialisé avec succès");
    } catch (e) {
      debugPrint("⚠️ Erreur d’initialisation du service SMS : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.isLoggedIn ? const MainAppScreen() : const MyHomePage();
  }
}
