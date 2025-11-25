import 'package:flutter/foundation.dart';
import '../utils/balance_service.dart';

class DashboardProvider with ChangeNotifier {
  final BalanceService _balanceService = BalanceService();
  
  VolumeResult? _volume;
  bool _isLoading = true;
  bool _isBalanceVisible = true;

  VolumeResult? get volume => _volume;
  bool get isLoading => _isLoading;
  bool get isBalanceVisible => _isBalanceVisible;

  /// Initialise les données
  Future<void> loadVolume() async {
    _isLoading = true;
    notifyListeners();

    try {
      final volume = await _balanceService.calculateBalance();
      _volume = volume;
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement du volume: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Bascule la visibilité du solde
  void toggleBalanceVisibility() {
    _isBalanceVisible = !_isBalanceVisible;
    notifyListeners();
  }

  /// Rafraîchit les données
  Future<void> refresh() async {
    await loadVolume();
  }
}
