import 'package:flutter/material.dart';
import '../../widgets/logo_widget.dart';
import '../../utils/app_spacing.dart';
import '../../widgets/logo_text.dart';

class MySignUpPage extends StatefulWidget {
  const MySignUpPage({super.key});

  @override
  State<MySignUpPage> createState() => _MySignUpPageState();
}

class _MySignUpPageState extends State<MySignUpPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: AppSpacing.paddingScreens,
            children: [
              const LogoWidget(radius: 50),
              AppSpacing.medium,
              const LogoText(),
              AppSpacing.small,
            ],
          ),
        ),
      ),
    );
  }
}
