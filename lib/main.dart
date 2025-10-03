import "package:flutter/material.dart";
import "package:myapp/screens/home_screen.dart";
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:myapp/screens/content/historic_screen.dart';
import 'package:myapp/screens/content/dashboard_screen.dart';
import 'package:myapp/screens/main_app_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp(isLoggedIn: false));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required bool isLoggedIn});

  Future<bool> _checkLogin() async {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: "auth_token");
    return token != null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sikapay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      // Route initiale qui gère la redirection
      initialRoute: '/',
      routes: {
        '/': (context) => FutureBuilder<bool>(
          future: _checkLogin(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                  ),
                ),
              );
            }
            if (snapshot.hasData && snapshot.data == true) {
              return const MainAppScreen();
            }
            return const MyHomePage();
          },
        ),

        '/dashboard': (context) => const MyDashboardPage(),
        '/historic': (context) => const MyHistoricPage(),
      },
    );
  }
}
