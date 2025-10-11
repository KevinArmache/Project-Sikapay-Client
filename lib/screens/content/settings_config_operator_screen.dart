import 'package:flutter/material.dart';
import '../../widgets/info_card.dart';
import '../../utils/app_spacing.dart';
import '../../widgets/dropdown_for_settings_config_operator_screen.dart';

class SettingsConfigOperatorScreen extends StatefulWidget {
  static const routeName = '/settings';

  const SettingsConfigOperatorScreen({Key? key}) : super(key: key);

  @override
  State<SettingsConfigOperatorScreen> createState() =>
      _SettingsConfigOperatorScreenState();
}

class _SettingsConfigOperatorScreenState
    extends State<SettingsConfigOperatorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuration des opérateurs')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              InfoCard(
                text:
                    "Configurez ici les règles de reconnaissance pour chaque opérateur mobile money. Ces règles permettent d'identifier automatiquement les SMS de paiement reçus.",
              ),
              AppSpacing.large,
              OperatorConfigForm(),
              AppSpacing.large,
              const Text(
                'Configuration des opérateurs',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              AppSpacing.medium,
            ],
          ),
        ),
      ),
    );
  }
}
