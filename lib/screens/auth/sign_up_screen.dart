import 'package:flutter/material.dart';
import '../../widgets/logo_widget.dart';
import '../../utils/app_spacing.dart';
import '../../widgets/logo_text.dart';
import '../../utils/app_colors.dart';
import '../../widgets/my_text_field_widget.dart';

class MySignUpPage extends StatefulWidget {
  const MySignUpPage({super.key});

  @override
  State<MySignUpPage> createState() => _MySignUpPageState();
}

class _MySignUpPageState extends State<MySignUpPage> {
  bool isChecked = false; // ✅ l’état est ici, pas dans le widget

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
              const SubtitleText(),
              AppSpacing.large,
              const Text(
                'Créer un compte',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              AppSpacing.small,
              const Text(
                'Inscrivez-vous pour recevoir les alertes de paiement des opérateurs compatibles.',
                style: TextStyle(color: AppColors.secondaryText),
              ),
              AppSpacing.large,
              // Premier champ
              MyTextFieldWidget(
                labelText: 'Nom complet',
                hintText: 'Entrez votre nom complet',
                prefixIcon: Icons.person,
                keyboardType: TextInputType.name,
                onChanged: (value) {
                  print('Nom complet: $value');
                },
              ),
              AppSpacing.small,
              MyTextFieldWidget(
                labelText: 'Adresse e-mail',
                hintText: 'Entrez votre adresse e-mail',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) {
                  print('Email: $value');
                },
              ),
              AppSpacing.small,
              // Deuxième champ (par exemple mot de passe)
              MyTextFieldWidget(
                labelText: 'Mot de passe',
                hintText: 'Entrez votre mot de passe',
                prefixIcon: Icons.lock,
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                onChanged: (value) {
                  print('Mot de passe: $value');
                },
              ),
              AppSpacing.small,
              MyTextFieldWidget(
                labelText: 'Confirmer votre mot de passe',
                hintText: 'Entrez votre mot de passe',
                prefixIcon: Icons.lock,
                keyboardType: TextInputType.visiblePassword,
                obscureText: true,
                onChanged: (value) {
                  print('Mot de passe: $value');
                },
              ),
              AppSpacing.small,
              MyTextFieldWidget(
                labelText: 'Numéro de téléphone',
                hintText: 'Entrez votre numéro de téléphone',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                onChanged: (value) {
                  print('Numéro de téléphone: $value');
                },
              ),
              AppSpacing.small,
              // Checkbox avec texte
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                    ), // style par défaut
                    children: [
                      const TextSpan(text: 'J’accepte les '), // texte normal
                      const TextSpan(
                        text: 'conditions d’utilisation',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ), // 🔹 en gras
                      ),
                      const TextSpan(text: ' et la '),
                      const TextSpan(
                        text: 'politique de confidentialité',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ), // 🔹 en gras
                      ),
                      const TextSpan(text: '.'), // texte normal
                    ],
                  ),
                ),

                value: isChecked,
                activeColor: Colors.black,
                onChanged: (bool? value) {
                  setState(() {
                    isChecked = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                // met la checkbox à gauche du texte
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widgets existants :
class SubtitleText extends StatelessWidget {
  const SubtitleText({super.key});
  @override
  Widget build(BuildContext context) {
    return const Text(
      'Rejoignez Sikapay et simplifiez vos paiements mobiles',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.secondaryText),
    );
  }
}
