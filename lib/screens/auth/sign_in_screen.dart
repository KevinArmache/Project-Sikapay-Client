import 'package:flutter/material.dart';
import 'package:myapp/screens/auth/widgets/logo_widget.dart';
import '../../utils/app_spacing.dart';
import 'widgets/logo_text.dart';
import '../../utils/app_colors.dart';
import 'widgets/my_text_field_widget.dart';
import "package:dio/dio.dart";
import "../../utils/show_snack_bar.dart"; // ✅ import de la fonction globale
import "../../utils/secure_storage_service.dart";
import 'package:flutter/gestures.dart';
import "../auth/sign_up_screen.dart";
import "../../widgets/main_app_screen.dart";
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MySignInPage extends StatefulWidget {
  const MySignInPage({super.key});

  @override
  State<MySignInPage> createState() => _MySignInPageState();
}

class _MySignInPageState extends State<MySignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submitForm() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // ✅ Vérification des champs
    if (email.isEmpty || password.isEmpty) {
      if (!mounted) return;
      showSnackBar(context, "Veuillez remplir tous les champs");
      return;
    }

    final dio = Dio();
    showSnackBar(context, "Connexion en cours..."); // avant await

    try {
      final response = await dio.post(
        '${dotenv.env['API_URL']}/api/users/signin',
        data: {"email": email, "password": password},
      );

      if (!mounted) return;

      if (response.statusCode == 200 && response.data["token"] != null) {
        final token = response.data["token"];
        final user = response.data["user"];

        await SecureStorageService.saveToken(token);
        if (user != null) {
          await SecureStorageService.saveUserData({
            "id": user["id"],
            "name": user["name"],
            "email": user["email"],
            "role": user["role"] ?? "user",
            "createdAt": user["createdAt"],
          });
        }

        if (!mounted) return;
        showSnackBar(context, "Connexion réussie ✅");
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainAppScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        if (!mounted) return;
        showSnackBar(context, "Identifiants incorrects ❌");
        debugPrint('Erreur connexion: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (!mounted) return;

      // ✅ Affiche aussi dans la console VSCode
      debugPrint("❌ DioException: ${e.toString()}");
      if (e.response != null) {
        debugPrint("🔹 Response data: ${e.response?.data}");
        debugPrint("🔹 Status code: ${e.response?.statusCode}");
      }

      showSnackBar(
        context,
        "Erreur serveur : ${e.response?.data ?? e.message}",
      );
    } catch (e, stacktrace) {
      // ✅ Pour capturer toute autre erreur inattendue
      debugPrint("⚠️ Erreur inattendue: $e");
      debugPrint("🧩 Stacktrace: $stacktrace");

      if (!mounted) return;
      showSnackBar(context, "Une erreur est survenue : $e ");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connectez-vous')),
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
                'Connectez-vous ',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              AppSpacing.small,
              const Text(
                "Bienvenue de retour ! Veuillez vous connecter pour continuer.",
                style: TextStyle(color: AppColors.secondaryText),
              ),
              AppSpacing.large,
              // Premier champ
              MyTextFieldWidget(
                labelText: 'Adresse e-mail',
                hintText: 'Entrez votre adresse e-mail',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
              ),
              AppSpacing.medium,
              // Deuxième champ (par exemple mot de passe)
              MyTextFieldWidget(
                labelText: 'Mot de passe',
                hintText: 'Entrez votre mot de passe',
                prefixIcon: Icons.lock,
                keyboardType: TextInputType.text,
                obscureText: true,
                controller: _passwordController,
              ),
              AppSpacing.medium,
              ElevatedButton.icon(
                onPressed: _submitForm, // 🔹 ici on appelle la méthode
                label: const Text(
                  'Connectez-vous',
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
              Center(
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    children: [
                      const TextSpan(text: 'Pas de compte ? '),
                      TextSpan(
                        text: "S'inscrire",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            // Navigation vers la page login
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MySignUpPage(),
                              ),
                              (route) =>
                                  false, // supprime toutes les pages précédentes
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
