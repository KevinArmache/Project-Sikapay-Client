import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:myapp/screens/profil/widgets/account_info_card.dart';
import 'package:myapp/screens/profil/widgets/four_boutons_grid.dart';
import 'package:myapp/screens/profil/widgets/logout_button.dart';
import '../../utils/app_spacing.dart';
import '../../utils/secure_storage_service.dart';
import '../../utils/balance_service.dart';
import 'widgets/profil_card.dart';
import 'widgets/settings_list.dart';
import "widgets/notifications_card.dart";

class MyProfilPage extends StatefulWidget {
  const MyProfilPage({super.key});

  @override
  State<MyProfilPage> createState() => _MyProfilPageState();
}

class _MyProfilPageState extends State<MyProfilPage> {
  final Dio _dio = Dio();
  final BalanceService _balanceService = BalanceService();
  Map<String, dynamic>? _userInfo;
  String? _token;
  bool _isLoading = true;
  
  // Statistiques dynamiques
  int _totalTransactions = 0;
  double _totalVolume = 0.0;
  String _memberSince = '';

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  /// Initialise les données
  Future<void> _initialize() async {
    await _loadToken();
    await _loadUserData();
    await _loadStatistics();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  /// Charge le token
  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    if (token != null) {
      setState(() => _token = token);
    }
  }

  /// Charge les données utilisateur
  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    if (user != null) {
      setState(() => _userInfo = user);
      
      // Formater la date de création
      if (user['createdAt'] != null) {
        try {
          final createdAt = DateTime.parse(user['createdAt']);
          final months = [
            'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
            'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
          ];
          _memberSince = '${months[createdAt.month - 1]} ${createdAt.year}';
        } catch (e) {
          _memberSince = 'N/A';
        }
      }
    }
  }

  /// Charge les statistiques
  Future<void> _loadStatistics() async {
    try {
      if (_token == null || _userInfo == null || _userInfo!['id'] == null) {
        return;
      }

      // Récupérer les messages pour calculer les statistiques
      final response = await _dio.get(
        '${dotenv.get('API_URL')}/api/messages/${_userInfo!['id']}',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      if (response.statusCode == 200) {
        final messages = List<Map<String, dynamic>>.from(response.data);
        _totalTransactions = messages.length;
        
        // Calculer le volume total
        double totalVolume = 0.0;
        for (var message in messages) {
          final amount = (message['amount'] is num)
              ? message['amount'].toDouble()
              : double.tryParse(message['amount'].toString()) ?? 0.0;
          totalVolume += amount;
        }
        _totalVolume = totalVolume;
      }
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement des statistiques: $e');
    }
  }

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await _loadUserData();
    await _loadStatistics();
  }

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600),
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            padding: EdgeInsets.all(16.0),
            children: [
            const Text(
              'Mon profil',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ProfileCard(
                name: _userInfo?['name'] ?? 'Utilisateur',
                email: _userInfo?['email'] ?? 'N/A',
                phone: _userInfo?['phone'] ?? 'N/A',
                verified: _userInfo?['verified'] ?? false,
                isPro: _userInfo?['role'] == 'pro' || _userInfo?['isPro'] == true,
              ),
            AppSpacing.medium,
            if (!_isLoading)
              FourButtonsGrid(
                totalTransactions: _totalTransactions,
                totalVolume: _totalVolume,
                memberSince: _memberSince,
              ),
            AppSpacing.medium,
            const Text(
              "Paramètres",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            AppSpacing.medium,
            const SettingsList(),
            AppSpacing.medium,
            NotificationsCard(),
            AppSpacing.medium,
            if (!_isLoading)
              AccountInfoCard(
                userInfo: _userInfo,
                memberSince: _memberSince,
              ),
            AppSpacing.medium,
            LogoutButton(),
            AppSpacing.medium,
            ],
          ),
        ),
      ),
    );
  }
}
