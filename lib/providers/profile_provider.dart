import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../utils/secure_storage_service.dart';
import '../utils/balance_service.dart';

class ProfileProvider with ChangeNotifier {
  final BalanceService _balanceService = BalanceService();
  
  Map<String, dynamic>? _userInfo;
  String? _token;
  bool _isLoading = true;
  
  // Statistiques
  int _totalTransactions = 0;
  VolumeResult? _volumeResult;
  String _memberSince = 'N/A';

  Map<String, dynamic>? get userInfo => _userInfo;
  bool get isLoading => _isLoading;
  int get totalTransactions => _totalTransactions;
  VolumeResult? get volumeResult => _volumeResult;
  String get memberSince => _memberSince;

  /// Initialise les données
  Future<void> loadProfile() async {
    // Si déjà chargé, ne pas recharger (sauf si forcé)
    if (_userInfo != null && !_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _loadUserData();
      await _loadStatistics();
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement du profil: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Rafraîchit les données
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _loadUserData();
      await _loadStatistics();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    if (user != null) {
      _userInfo = user;
      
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
      } else {
        _memberSince = 'N/A';
      }
    }
  }

  Future<void> _loadStatistics() async {
    try {
      // Utiliser BalanceService pour avoir exactement la même logique que le Dashboard
      final volumeResult = await _balanceService.calculateBalance();
      _volumeResult = volumeResult;
      _totalTransactions = volumeResult.messageCount;
      
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement des statistiques: $e');
    }
  }
}
