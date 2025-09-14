import "package:flutter/material.dart";

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0; // ✅ déplacé en haut pour plus de clarté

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
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16.0), // 👈 ici tu mets ton margin
              child: CircleAvatar(
                backgroundImage: AssetImage(
                  'assets/images/logo_sikapay_black.png',
                ),
              ),
            ),
            const Text('You have pushed the button this many times:'),
            Text('$_counter'),
            const Text('You have pushed the button this many times:'),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
