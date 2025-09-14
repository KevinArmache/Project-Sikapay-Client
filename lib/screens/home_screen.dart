import 'package:flutter/material.dart';
import "../widgets/logo_widget.dart";

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0; // 📌 Compteur d'appui sur le bouton

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sikapay'), elevation: 18.0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            // mainAxisSize:
            //     MainAxisSize.min, // 📌 Évite de prendre tout l'espace vertical
            children: [
              LogoWidget(radius: 50),
              const SizedBox(height: 16),
              _buildTitle(),
              const SizedBox(height: 8),
              _buildSubtitle(),
              const SizedBox(height: 16),
              const Text(
                'Automatisez vos paiements avec Sikapay',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25, // ← taille du texte
                  fontWeight: FontWeight.bold, // ← gras (optionnel)
                  color: Colors.black, // couleur hexadécimale
                ),
              ),
              const Text(
                'M-pesa, Orange Money, Airtel Money, Afri-Money',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25, // ← taille du texte
                  fontWeight: FontWeight.bold, // ← gras (optionnel)
                  color: Color(0xFF696769), // couleur hexadécimale
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  // 📌 Widget pour le titre
  Widget _buildTitle() {
    return const Text(
      'Sikapay',
      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
    );
  }

  // 📌 Widget pour le sous-titre
  Widget _buildSubtitle() {
    return const Text(
      "La solution efficace pour vos paiements mobiles sans obstacles techniques",
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Color(0xFF696769), // couleur hexadécimale
      ),
    );
  }
}
