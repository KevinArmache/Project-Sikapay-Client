import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// 🧱 Imports internes
import '../../utils/app_colors.dart';
import '../../utils/app_spacing.dart';
import '../../utils/show_snack_bar.dart';
import '../../utils/secure_storage_service.dart';
import '../../widgets/main_app_screen.dart';
import 'widgets/logo_widget.dart';
import 'widgets/logo_text.dart';
import 'widgets/my_text_field_widget.dart';
import 'sign_up_screen.dart';

class MySignInPage extends StatefulWidget {
  const MySignInPage({super.key});

  @override
  State<MySignInPage> createState() => _MySignInPageState();
}

class _MySignInPageState extends State<MySignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// 🔑 Connexion de l'utilisateur
  Future<void> _submitForm() async {
    final apiUrl = dotenv.env['API_URL'];
    debugPrint("🔍 API_URL: $apiUrl");
    debugPrint("➡️ URL finale: $apiUrl/api/users/signin");

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      if (!mounted) return;
      showSnackBar(context, "Veuillez remplir tous les champs");
      return;
    }

    showSnackBar(context, "Connexion en cours...");
    final dio = Dio();

    try {
      final response = await dio.post(
        '$apiUrl/api/users/signin',
        data: {"email": email, "password": password},
      );

      debugPrint("response.data: ${response.data}");

      // 🔍 Assurer que la réponse est bien en JSON
      dynamic responseData = response.data;
      if (responseData is String) {
        try {
          responseData = jsonDecode(responseData);
        } catch (e) {
          debugPrint("⚠️ Erreur de parsing JSON: $e");
          showSnackBar(context, "Réponse inattendue du serveur");
          return;
        }
      }

      final token = responseData["token"];
      var user = responseData["user"];

      if (token == null || user == null) {
        showSnackBar(context, "Identifiants incorrects ❌");
        return;
      }

      // 🧩 Si le user est une chaîne JSON
      if (user is String) {
        try {
          user = jsonDecode(user);
        } catch (e) {
          debugPrint("⚠️ Erreur de décodage du user: $e");
        }
      }

      await SecureStorageService.saveToken(token);
      if (user is Map) {
        await SecureStorageService.saveUserData({
          "id": user["id"],
          "name": user["name"],
          "email": user["email"],
          "role": user["role"] ?? "user",
          "createdAt": user["createdAt"],
        });
      }

      // 🔥 CRITIQUE : Synchroniser les credentials vers SharedPreferences
      // pour que le code Android natif puisse envoyer les SMS au backend
      // même si Flutter n'est pas disponible (important pour Tecno, Xiaomi, etc.)
      try {
        const configPlatform = MethodChannel('sikapay/config');
        final apiUrl = dotenv.get('API_URL');
        final userId = user is Map ? user["id"]?.toString() : null;
        
        if (apiUrl != null && token != null) {
          await configPlatform.invokeMethod('saveCredentials', {
            'apiUrl': apiUrl,
            'token': token,
            'userId': userId,
          });
          debugPrint("✅ Credentials synchronisés vers SharedPreferences");
        }
      } catch (e) {
        debugPrint("⚠️ Erreur synchronisation credentials: $e");
      }

      if (!mounted) return;
      showSnackBar(context, "Connexion réussie ✅");

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainAppScreen()),
        (_) => false,
      );
    } on DioException catch (e) {
      debugPrint("❌ DioException: ${e.toString()}");
      final message = e.response?.data is Map
          ? e.response?.data["message"]
          : e.response?.data.toString();
      showSnackBar(context, "Erreur serveur : $message");
    } catch (e, stacktrace) {
      debugPrint("⚠️ Erreur inattendue: $e");
      debugPrint("🧩 Stacktrace: $stacktrace");
      showSnackBar(context, "Une erreur est survenue : $e");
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
                'Connectez-vous',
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

              MyTextFieldWidget(
                labelText: 'Adresse e-mail',
                hintText: 'Entrez votre adresse e-mail',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
              ),
              AppSpacing.medium,

              MyTextFieldWidget(
                labelText: 'Mot de passe',
                hintText: 'Entrez votre mot de passe',
                prefixIcon: Icons.lock,
                obscureText: true,
                controller: _passwordController,
              ),
              AppSpacing.medium,

              ElevatedButton.icon(
                onPressed: _submitForm,
                icon: const Icon(
                  Icons.arrow_forward,
                  color: AppColors.textcolor,
                ),
                label: const Text(
                  'Connectez-vous',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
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
                          ..onTap = () => Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MySignUpPage(),
                            ),
                            (_) => false,
                          ),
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
