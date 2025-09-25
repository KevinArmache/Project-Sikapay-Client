import 'package:flutter/material.dart';
import '../../widgets/logo_widget.dart';
import '../../utils/app_spacing.dart';
import '../../widgets/logo_text.dart';
import '../../utils/app_colors.dart';
import '../../widgets/my_text_field_widget.dart';
import '../../widgets/my_tile_widget.dart';
import 'package:flutter/gestures.dart';
import '../auth/sign_in_screen.dart';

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
              AppSpacing.medium,
              MyTextFieldWidget(
                labelText: 'Adresse e-mail',
                hintText: 'Entrez votre adresse e-mail',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) {
                  print('Email: $value');
                },
              ),
              AppSpacing.medium,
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
              AppSpacing.medium,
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
              AppSpacing.medium,
              MyTextFieldWidget(
                labelText: 'Numéro de téléphone',
                hintText: 'Entrez votre numéro de téléphone',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                onChanged: (value) {
                  print('Numéro de téléphone: $value');
                },
              ),
              AppSpacing.medium,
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
              AppSpacing.medium,
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MySignInPage(),
                    ),
                  );
                },
                label: const Text(
                  'Créér mon compte ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                icon: const Icon(
                  Icons.arrow_forward,
                  color: AppColors.textcolor,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              AppSpacing.large,
              const Text(
                'Ce que vous obtenez : ',
                style: TextStyle(
                  fontSize: 16,
                  // fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.medium,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  MyTileWidget(text: 'Dashboard de gestion en temps réel'),
                  AppSpacing.small,
                  MyTileWidget(text: 'Webhhooks automatisés'),
                  AppSpacing.small,
                  MyTileWidget(text: 'Support technique dédié'),
                  AppSpacing.small,
                  MyTileWidget(text: 'Intégration simple et rapide'),
                ],
              ),
              AppSpacing.large,
              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    children: [
                      const TextSpan(text: 'Déjà un compte ? '),
                      TextSpan(
                        text: 'Se connecter',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            // Navigation vers la page login
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MySignInPage(),
                              ),
                            );
                          },
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.medium,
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
