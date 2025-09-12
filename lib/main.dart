import "package:flutter/material.dart";
import "package:myapp/screens/home_screen.dart";

void main() {
  runApp(const MyApp()); // ✅ corrigé : une seule parenthèse fermante
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'appli mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
    );
  }
}
