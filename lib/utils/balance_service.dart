import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'secure_storage_service.dart';

/// Service pour calculer le solde disponible à partir des messages reçus
class BalanceService {
  final Dio _dio = Dio();
  double? _cachedExchangeRate;
  DateTime? _cacheTimestamp;
  static const Duration _cacheDuration = Duration(hours: 1); // Cache le taux pendant 1 heure
  
  /// Structure pour stocker les soldes par devise
  class BalanceResult {
    final double totalCDF;
    final double totalUSD;
    final int messageCount;
    final double? exchangeRate;
    
    BalanceResult({
      required this.totalCDF,
      required this.totalUSD,
      required this.messageCount,
      this.exchangeRate,
    });
    
    /// Retourne le solde total en CDF (avec conversion USD si nécessaire)
    /// Nécessite un taux de change valide
    double? getTotalInCDF() {
      if (exchangeRate == null || exchangeRate! <= 0) {
        return null; // Impossible de calculer sans taux de change
      }
      return totalCDF + (totalUSD * exchangeRate!);
    }
    
    /// Formate le solde en CDF avec séparateurs de milliers
    String formatCDF() {
      final total = getTotalInCDF();
      if (total == null) {
        return 'N/A';
      }
      return _formatNumber(total);
    }
    
    /// Formate le solde en USD avec séparateurs de milliers
    String formatUSD() {
      return _formatNumber(totalUSD);
    }
    
    /// Formate un nombre avec séparateurs de milliers
    String _formatNumber(double number) {
      // Arrondir à 2 décimales
      final rounded = number.toStringAsFixed(2);
      // Séparer la partie entière et décimale
      final parts = rounded.split('.');
      final integerPart = parts[0];
      final decimalPart = parts.length > 1 ? parts[1] : '00';
      
      // Ajouter des espaces comme séparateurs de milliers
      String formatted = '';
      for (int i = 0; i < integerPart.length; i++) {
        if (i > 0 && (integerPart.length - i) % 3 == 0) {
          formatted += ' ';
        }
        formatted += integerPart[i];
      }
      
      // Retourner avec les décimales si nécessaire
      if (decimalPart != '00' && double.parse(decimalPart) > 0) {
        return '$formatted,$decimalPart';
      }
      return formatted;
    }
  }
  
  /// Récupère le taux de change USD/CDF depuis une API en ligne
  Future<double?> fetchExchangeRate() async {
    try {
      // Vérifier le cache
      if (_cachedExchangeRate != null && 
          _cacheTimestamp != null && 
          DateTime.now().difference(_cacheTimestamp!) < _cacheDuration) {
        print('✅ Taux de change récupéré depuis le cache: $_cachedExchangeRate');
        return _cachedExchangeRate;
      }
      
      // Essayer plusieurs APIs de taux de change gratuites
      // API 1: exchangerate-api.com (gratuite, pas besoin d'API key)
      try {
        final response = await _dio.get(
          'https://api.exchangerate-api.com/v4/latest/USD',
          options: Options(
            receiveTimeout: const Duration(seconds: 5),
            sendTimeout: const Duration(seconds: 5),
          ),
        );
        
        if (response.statusCode == 200 && response.data != null) {
          final rates = response.data['rates'];
          if (rates != null && rates['CDF'] != null) {
            final rate = (rates['CDF'] as num).toDouble();
            _cachedExchangeRate = rate;
            _cacheTimestamp = DateTime.now();
            print('✅ Taux de change USD/CDF récupéré: $rate');
            return rate;
          }
        }
      } catch (e) {
        print('⚠️ Erreur avec exchangerate-api.com: $e');
      }
      
      // API 2: fixer.io (alternative, nécessite parfois une clé API mais fonctionne parfois sans)
      try {
        final response = await _dio.get(
          'https://api.fixer.io/latest?base=USD&symbols=CDF',
          options: Options(
            receiveTimeout: const Duration(seconds: 5),
            sendTimeout: const Duration(seconds: 5),
          ),
        );
        
        if (response.statusCode == 200 && response.data != null) {
          final rates = response.data['rates'];
          if (rates != null && rates['CDF'] != null) {
            final rate = (rates['CDF'] as num).toDouble();
            _cachedExchangeRate = rate;
            _cacheTimestamp = DateTime.now();
            print('✅ Taux de change USD/CDF récupéré (fixer.io): $rate');
            return rate;
          }
        }
      } catch (e) {
        print('⚠️ Erreur avec fixer.io: $e');
      }
      
      // API 3: exchangerate.host (alternative gratuite)
      try {
        final response = await _dio.get(
          'https://api.exchangerate.host/latest?base=USD&symbols=CDF',
          options: Options(
            receiveTimeout: const Duration(seconds: 5),
            sendTimeout: const Duration(seconds: 5),
          ),
        );
        
        if (response.statusCode == 200 && response.data != null) {
          final rates = response.data['rates'];
          if (rates != null && rates['CDF'] != null) {
            final rate = (rates['CDF'] as num).toDouble();
            _cachedExchangeRate = rate;
            _cacheTimestamp = DateTime.now();
            print('✅ Taux de change USD/CDF récupéré (exchangerate.host): $rate');
            return rate;
          }
        }
      } catch (e) {
        print('⚠️ Erreur avec exchangerate.host: $e');
      }
      
      print('❌ Impossible de récupérer le taux de change depuis toutes les APIs');
      return null;
    } catch (e) {
      print('❌ Erreur lors de la récupération du taux de change: $e');
      return null;
    }
  }
  
  /// Récupère les messages depuis le backend et calcule le solde total
  Future<BalanceResult> calculateBalance() async {
    try {
      // Récupérer le taux de change en premier
      final exchangeRate = await fetchExchangeRate();
      
      // Charger le token et les infos utilisateur
      final token = await SecureStorageService.getToken();
      final userInfo = await SecureStorageService.getUserData();
      
      if (token == null || userInfo == null || userInfo['id'] == null) {
        return BalanceResult(
          totalCDF: 0.0, 
          totalUSD: 0.0, 
          messageCount: 0,
          exchangeRate: exchangeRate,
        );
      }
      
      // Récupérer les messages depuis le backend
      final response = await _dio.get(
        '${dotenv.get('API_URL')}/api/messages/${userInfo['id']}',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      
      if (response.statusCode != 200) {
        return BalanceResult(
          totalCDF: 0.0, 
          totalUSD: 0.0, 
          messageCount: 0,
          exchangeRate: exchangeRate,
        );
      }
      
      final messages = List<Map<String, dynamic>>.from(response.data);
      
      // Calculer le solde total
      double totalCDF = 0.0;
      double totalUSD = 0.0;
      
      for (var message in messages) {
        // Récupérer le montant et la devise
        final amount = _extractAmount(message);
        final currency = _extractCurrency(message);
        
        if (amount > 0) {
          // Filtrer uniquement les transactions de réception (crédit)
          final isCredit = _isCreditTransaction(message);
          
          if (isCredit) {
            // Ajouter au solde selon la devise
            if (_isCDF(currency)) {
              totalCDF += amount;
            } else if (_isUSD(currency)) {
              totalUSD += amount;
            }
          }
        }
      }
      
      return BalanceResult(
        totalCDF: totalCDF,
        totalUSD: totalUSD,
        messageCount: messages.length,
        exchangeRate: exchangeRate,
      );
    } catch (e) {
      print('❌ Erreur lors du calcul du solde: $e');
      return BalanceResult(
        totalCDF: 0.0, 
        totalUSD: 0.0, 
        messageCount: 0,
        exchangeRate: null,
      );
    }
  }
  
  /// Extrait le montant d'un message
  double _extractAmount(Map<String, dynamic> message) {
    try {
      if (message['amount'] != null) {
        if (message['amount'] is num) {
          return message['amount'].toDouble();
        }
        return double.tryParse(message['amount'].toString()) ?? 0.0;
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }
  
  /// Extrait la devise d'un message
  String _extractCurrency(Map<String, dynamic> message) {
    try {
      final currency = message['currency']?.toString().toUpperCase() ?? '';
      // Vérifier aussi dans le contenu du message si la devise n'est pas dans currency
      if (currency.isEmpty) {
        final content = message['content']?.toString().toUpperCase() ?? '';
        if (content.contains('USD') || content.contains('\$')) {
          return 'USD';
        }
        if (content.contains('CDF') || 
            content.contains('FC') || 
            content.contains('FRANC CONGOLAIS') ||
            content.contains('FRANCS CONGOLAIS')) {
          return 'CDF';
        }
      }
      return currency;
    } catch (e) {
      return '';
    }
  }
  
  /// Détermine si c'est une transaction de crédit (réception d'argent)
  bool _isCreditTransaction(Map<String, dynamic> message) {
    try {
      // Vérifier le type de transaction si disponible
      if (message['transaction_type'] != null) {
        final type = message['transaction_type'].toString().toLowerCase();
        return type.contains('credit') || 
               type.contains('reçu') || 
               type.contains('received') ||
               type.contains('depot') ||
               type.contains('deposit');
      }
      
      // Vérifier dans le contenu du message
      final content = message['content']?.toString().toLowerCase() ?? '';
      return content.contains('reçu') || 
             content.contains('received') ||
             content.contains('depot') ||
             content.contains('deposit') ||
             content.contains('crédit') ||
             content.contains('credit');
    } catch (e) {
      // Par défaut, considérer comme crédit si on ne peut pas déterminer
      return true;
    }
  }
  
  /// Vérifie si la devise est en CDF (Francs Congolais)
  bool _isCDF(String currency) {
    final upperCurrency = currency.toUpperCase();
    return upperCurrency.contains('CDF') || 
           upperCurrency == 'FC' ||
           upperCurrency.contains('FRANC CONGOLAIS') ||
           upperCurrency.contains('FRANCS CONGOLAIS');
  }
  
  /// Vérifie si la devise est en USD
  bool _isUSD(String currency) {
    final upperCurrency = currency.toUpperCase();
    return upperCurrency.contains('USD') || 
           upperCurrency.contains('\$') ||
           upperCurrency == 'US';
  }
}

