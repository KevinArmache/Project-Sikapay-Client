// import "package:flutter/material.dart";
// import "package:myapp/screens/home_screen.dart";

// void main() {
//   runApp(const MyApp()); // ✅ corrigé : une seule parenthèse fermante
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Sikapay',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: const MyHomePage(),
//     );
//   }
// }

// // --- IGNORE ---

import "package:flutter/material.dart";
import "package:myapp/screens/home_screen.dart";
import "package:myapp/screens/dashboard_screen.dart";
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      home: FutureBuilder<bool>(
        future: _checkLogin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.black,
                  ), // 🔹 spinner noir
                ),
              ),
            );
          }
          if (snapshot.hasData && snapshot.data == true) {
            return const MyDashboardPage();
          }
          return const MyHomePage();
        },
      ),
    );
  }
}
