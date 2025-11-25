import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../screens/auth/widgets/logo_widget.dart';

class MyAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Function(int)? onTabChanged;
  const MyAppBar({super.key, this.onTabChanged});

  @override
  State<MyAppBar> createState() => _MyAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _MyAppBarState extends State<MyAppBar> {
  static const platform = MethodChannel('sikapay/stats');
  int _sentCount = 0;
  int _totalCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initSmsCounter();
  }

  /// Initialise l'écoute du compteur SMS
  Future<void> _initSmsCounter() async {
    try {
      // Écouter les mises à jour du compteur depuis Android
      platform.setMethodCallHandler((call) async {
        if (call.method == "onSmsCounterUpdate") {
          final args = Map<String, dynamic>.from(call.arguments);
          final newSentCount = args['sentCount'] as int? ?? 0;
          final newTotalCount = args['totalCount'] as int? ?? 0;

          debugPrint(
            "📊 Notification reçue depuis Android: sentCount=$newSentCount, totalCount=$newTotalCount",
          );

          if (mounted) {
            setState(() {
              _sentCount = newSentCount;
              _totalCount = newTotalCount;
              _isLoading = false;
            });
            final hasMessages =
                newTotalCount > 0 && newSentCount < newTotalCount;
            debugPrint(
              "📊 AppBar mise à jour - sentCount: $_sentCount, totalCount: $_totalCount, hasMessages: $hasMessages",
            );
          } else {
            debugPrint("⚠️ AppBar non montée, mise à jour ignorée");
          }
        }
      });

      // Récupérer les stats initiales
      try {
        final result = await platform.invokeMethod('getSmsStats');
        if (result != null && mounted) {
          final stats = Map<String, dynamic>.from(result);
          setState(() {
            _sentCount = stats['sentCount'] as int? ?? 0;
            _totalCount = stats['totalCount'] as int? ?? 0;
            _isLoading = false;
          });
          debugPrint("📊 Stats initiales chargées: $_sentCount/$_totalCount");
        }
      } catch (e) {
        debugPrint("⚠️ Erreur récupération stats initiales: $e");
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }

      // Rafraîchir périodiquement le compteur (toutes les 1 seconde pour un affichage en temps réel)
      Future.delayed(const Duration(seconds: 1), () {
        _refreshCounter();
      });
    } catch (e) {
      debugPrint("❌ Erreur initialisation compteur SMS: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Rafraîchit le compteur en interrogeant Android
  Future<void> _refreshCounter() async {
    if (!mounted) return;

    try {
      final result = await platform.invokeMethod('getSmsStats');
      if (result != null && mounted) {
        final stats = Map<String, dynamic>.from(result);
        final newSentCount = stats['sentCount'] as int? ?? 0;
        final newTotalCount = stats['totalCount'] as int? ?? 0;

        // Toujours mettre à jour pour s'assurer que l'affichage est à jour
        // (même si les valeurs sont identiques, cela force un rebuild pour afficher le bon texte)
        if (mounted) {
          setState(() {
            _sentCount = newSentCount;
            _totalCount = newTotalCount;
            _isLoading = false;
          });
          final hasMessages = newTotalCount > 0 && newSentCount < newTotalCount;
          debugPrint(
            "📊 Compteur rafraîchi: $_sentCount/$_totalCount, hasMessages: $hasMessages",
          );
        }
      }
    } catch (e) {
      debugPrint("⚠️ Erreur rafraîchissement compteur: $e");
    }

    // Programmer le prochain rafraîchissement (toutes les 5 secondes)
    if (mounted) {
      Future.delayed(const Duration(seconds: 5), () {
        _refreshCounter();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Déterminer le texte à afficher selon la logique ternaire
    final hasMessagesToSend = _totalCount > 0 && _sentCount < _totalCount;
    final subtitleText = hasMessagesToSend
        ? 'Envoi en cours ${_sentCount}/${_totalCount} messages'
        : 'Bienvenue sur la plateforme';

    // Debug: afficher les valeurs dans la console
    debugPrint(
      "🎨 AppBar build - sentCount: $_sentCount, totalCount: $_totalCount, hasMessagesToSend: $hasMessagesToSend, text: $subtitleText",
    );

    return AppBar(
      backgroundColor: Colors.white, // Fond blanc
      elevation: 0, // Supprime l'ombre/contour
      surfaceTintColor: Colors.transparent, // Supprime l'effet de teinte
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0),
        child: LogoWidget(radius: 20),
      ),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Sikapay',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2), // Espace entre le titre et le sous-titre
              if (!_isLoading)
                Text(
                  subtitleText,
                  style: TextStyle(
                    color: hasMessagesToSend
                        ? Colors.blue[600]
                        : Colors.grey[600],
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                )
              else
                Text(
                  'Chargement...',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.black,
                ),
                onPressed: () {
                  // Action à effectuer lors du clic sur l'icône de notification
                },
              ),
              IconButton(
                icon: Icon(Icons.dark_mode_outlined, color: Colors.black),
                onPressed: () {
                  // Action à effectuer lors du clic sur l'icône de notification
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
