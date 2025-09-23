import 'package:flutter/material.dart';

class MySignInPage extends StatelessWidget {
  const MySignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // TODO: Implement sign in logic
          },
          child: const Text('Sign In'),
        ),
      ),
    );
  }
}
