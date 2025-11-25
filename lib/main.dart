import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:myapp/providers/dashboard_provider.dart';
import 'package:myapp/providers/profile_provider.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/dashboard/dashboard_screen.dart';
import 'package:myapp/widgets/main_app_screen.dart';
import 'package:myapp/screens/content/settings_config_operator_screen.dart';
import 'package:myapp/utils/sms_listener.dart';
import 'package:myapp/utils/credentials_sync.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:flutter/foundation.dart'; // ✅ pour kReleaseMode
import 'dart:io'; // ✅ pour détecter si on est sur un émulateur

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  debugPrint("✅ .env chargé !");
  debugPrint("🌍 API_URL = ${dotenv.env['API_URL']}");

  const storage = FlutterSecureStorage();
  final token = await storage.read(key: "auth_token");

  bool isLoggedIn = false;

  if (token != null) {
    // Vérifie si le token est expiré
    bool hasExpired = JwtDecoder.isExpired(token);
    if (!hasExpired) {
      isLoggedIn = true;
    } else {
      // Supprime le token expiré
      await storage.delete(key: "auth_token");
    }
  }

  // 🟢 Lance l’application avec le bon état de connexion
  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: MaterialApp(
        title: 'Sikapay',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.white,
        ),
        // 🟢 Redirection vers la bonne page selon le token
        home: MainWrapper(isLoggedIn: isLoggedIn),
        routes: {
          '/dashboard': (context) => const MyDashboardPage(),
          '/settings': (context) => const SettingsConfigOperatorScreen(),
        },
      ),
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
  final SmsListenerService smsService = SmsListenerService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// =============================
  /// 🚀 Initialisation complète de l'application
  /// =============================
  Future<void> _initializeApp() async {
    try {
      // 🔥 CRITIQUE : Synchroniser les credentials AVANT tout le reste
      // si l'utilisateur est déjà connecté
      if (widget.isLoggedIn) {
        debugPrint("🔄 Utilisateur déjà connecté - Synchronisation des credentials...");
        await CredentialsSyncService.syncCredentialsToNative();
      }

      // Initialiser le service SMS
      await initSmsService();
    } catch (e) {
      debugPrint("⚠️ Erreur d'initialisation de l'application : $e");
    }
  }

  /// =============================
  /// 🚀 Initialisation du service SMS
  /// =============================
  Future<void> initSmsService() async {
    try {
      await smsService.initialize();
      debugPrint("✅ Service SMS initialisé avec succès");

      // 🧪 Simulation automatique sur l'émulateur Android (mode debug)
      if (!kReleaseMode && Platform.isAndroid) {
        await Future.delayed(const Duration(seconds: 2)); // petit délai
        smsService.simulateSms(
          "M-PESA",
          "Le depot effectue par 5135091 - TSHIYEMBE BEYA Felly5135091 a reussi Montant:30,00 USD Solde disponible:30,00 USD Reference de la transaction:CJ295380UY9 le 02-10-2025 a 13:49:10.",
        );
      }
    } catch (e) {
      debugPrint("⚠️ Erreur d'initialisation du service SMS : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🟢 Si connecté → dashboard / sinon → login
    return widget.isLoggedIn ? const MainAppScreen() : const MyHomePage();
  }
}
