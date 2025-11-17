import 'package:flutter/material.dart';
import 'package:myapp/screens/dashboard/four_boutons_grid.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../utils/app_spacing.dart';
import '../../utils/balance_service.dart';
import '../../utils/secure_storage_service.dart';

class MyDashboardPage extends StatefulWidget {
  final Function(int)? onTabChanged;

  const MyDashboardPage({super.key, this.onTabChanged});

  @override
  State<MyDashboardPage> createState() => _MyDashboardPageState();
}

class _MyDashboardPageState extends State<MyDashboardPage> {
  final BalanceService _balanceService = BalanceService();
  final Dio _dio = Dio();
  BalanceService.BalanceResult? _balance;
  List<Map<String, dynamic>> _recentTransactions = [];
  bool _isLoading = true;
  bool _isBalanceVisible = true;
  String? _token;
  Map<String, dynamic>? _userInfo;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  /// Initialise les données
  Future<void> _initialize() async {
    await _loadToken();
    await _loadUserData();
    await Future.wait([
      _loadBalance(),
      _loadRecentTransactions(),
    ]);
  }

  /// Charge le token depuis le SecureStorage
  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    if (token != null) {
      setState(() => _token = token);
    }
  }

  /// Charge les infos utilisateur
  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    if (user != null) {
      setState(() => _userInfo = user);
    }
  }

  /// Charge le solde depuis les messages
  Future<void> _loadBalance() async {
    setState(() => _isLoading = true);
    try {
      final balance = await _balanceService.calculateBalance();
      if (mounted) {
        setState(() {
          _balance = balance;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Erreur lors du chargement du solde: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Charge les 5 dernières transactions
  Future<void> _loadRecentTransactions() async {
    try {
      if (_token == null || _userInfo == null || _userInfo!['id'] == null) {
        return;
      }

      final response = await _dio.get(
        '${dotenv.get('API_URL')}/api/messages/${_userInfo!['id']}',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );

      if (response.statusCode == 200) {
        final messages = List<Map<String, dynamic>>.from(response.data);
        
        // Trier par date (les plus récents en premier)
        messages.sort((a, b) {
          final dateA = _parseDate(a['receued_at'] ?? a['received_at'] ?? '');
          final dateB = _parseDate(b['receued_at'] ?? b['received_at'] ?? '');
          return dateB.compareTo(dateA); // Ordre décroissant
        });

        // Prendre les 5 premiers
        if (mounted) {
          setState(() {
            _recentTransactions = messages.take(5).toList();
          });
        }
      }
    } catch (e) {
      print('❌ Erreur lors du chargement des transactions récentes: $e');
    }
  }

  /// Parse une date depuis une string
  DateTime _parseDate(String dateString) {
    try {
      // Essayer différents formats de date
      if (dateString.isEmpty) return DateTime(1970);
      
      // Format ISO 8601
      if (dateString.contains('T')) {
        return DateTime.parse(dateString);
      }
      
      // Format avec timezone
      if (dateString.contains('Z')) {
        return DateTime.parse(dateString);
      }
      
      // Autres formats
      return DateTime.tryParse(dateString) ?? DateTime(1970);
    } catch (e) {
      return DateTime(1970);
    }
  }

  /// Formate une date de manière relative (ex: "Il y a 2 heures")
  String _formatRelativeDate(String dateString) {
    try {
      final date = _parseDate(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        if (difference.inDays == 1) {
          return 'Il y a 1 jour';
        } else if (difference.inDays < 7) {
          return 'Il y a ${difference.inDays} jours';
        } else if (difference.inDays < 30) {
          final weeks = (difference.inDays / 7).floor();
          return weeks == 1 ? 'Il y a 1 semaine' : 'Il y a $weeks semaines';
        } else if (difference.inDays < 365) {
          final months = (difference.inDays / 30).floor();
          return months == 1 ? 'Il y a 1 mois' : 'Il y a $months mois';
        } else {
          final years = (difference.inDays / 365).floor();
          return years == 1 ? 'Il y a 1 an' : 'Il y a $years ans';
        }
      } else if (difference.inHours > 0) {
        return difference.inHours == 1 
            ? 'Il y a 1 heure' 
            : 'Il y a ${difference.inHours} heures';
      } else if (difference.inMinutes > 0) {
        return difference.inMinutes == 1 
            ? 'Il y a 1 minute' 
            : 'Il y a ${difference.inMinutes} minutes';
      } else {
        return 'À l\'instant';
      }
    } catch (e) {
      return dateString;
    }
  }

  /// Détermine si c'est une transaction de crédit (réception)
  bool _isCreditTransaction(Map<String, dynamic> message) {
    try {
      if (message['transaction_type'] != null) {
        final type = message['transaction_type'].toString().toLowerCase();
        return type.contains('credit') || 
               type.contains('reçu') || 
               type.contains('received') ||
               type.contains('depot') ||
               type.contains('deposit');
      }
      
      final content = message['content']?.toString().toLowerCase() ?? '';
      return content.contains('reçu') || 
             content.contains('received') ||
             content.contains('depot') ||
             content.contains('deposit') ||
             content.contains('crédit') ||
             content.contains('credit');
    } catch (e) {
      return true;
    }
  }

  /// Formate un montant avec séparateurs de milliers
  String _formatAmount(double amount) {
    final rounded = amount.toStringAsFixed(0);
    String formatted = '';
    for (int i = 0; i < rounded.length; i++) {
      if (i > 0 && (rounded.length - i) % 3 == 0) {
        formatted += ' ';
      }
      formatted += rounded[i];
    }
    return formatted;
  }

  /// Formate la date de création du membre
  String _formatMemberSince(String? createdAt) {
    if (createdAt == null || createdAt.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(createdAt);
      final months = [
        'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
        'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
      ];
      return '${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  /// Bascule la visibilité du solde
  void _toggleBalanceVisibility() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await Future.wait([
      _loadBalance(),
      _loadRecentTransactions(),
    ]);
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
              'Tableau de bord',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            Container(
              padding: EdgeInsets.all(28.0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Solde disponible',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      IconButton(
                        icon: Icon(
                          _isBalanceVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: _toggleBalanceVisibility,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      if (_isLoading)
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else
                        Text(
                          _isBalanceVisible
                              ? '${_balance?.formatCDF() ?? 'N/A'} FC'
                              : '•••••••• FC',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  if (_balance != null && _balance!.totalUSD > 0) ...[
                    AppSpacing.small,
                    Text(
                      '≈ ${_balance!.formatUSD()} USD',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  if (_balance != null && _balance!.exchangeRate == null) ...[
                    AppSpacing.small,
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange[300]),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Taux de change indisponible',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[300],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  AppSpacing.small,
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.white70),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _balance != null && _balance!.messageCount > 0
                              ? 'Basé sur ${_balance!.messageCount} transaction${_balance!.messageCount > 1 ? 's' : ''}'
                              : 'Aucune transaction',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.large,
            const Text(
              'Actions rapides',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            if (!_isLoading)
              FourButtonsGrid(
                onTabChanged: widget.onTabChanged,
                totalTransactions: _balance?.messageCount ?? 0,
                totalVolume: _balance?.getTotalInCDF() ?? 0.0,
                memberSince: _userInfo?['createdAt'] != null 
                    ? _formatMemberSince(_userInfo!['createdAt'])
                    : 'N/A',
              ),
            AppSpacing.large,
            const Text(
              'Transactions récentes',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            // Liste des 5 dernières transactions réelles
            if (_recentTransactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(
                    'Aucune transaction récente',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              )
            else
              ..._recentTransactions.map((transaction) {
                final amount = (transaction['amount'] is num)
                    ? transaction['amount'].toDouble()
                    : double.tryParse(transaction['amount'].toString()) ?? 0.0;
                final currency = transaction['currency'] ?? 'FC';
                final isCredit = _isCreditTransaction(transaction);
                final dateString = transaction['receued_at'] ?? 
                                  transaction['received_at'] ?? 
                                  '';
                final operator = transaction['sender'] ?? 'Inconnu';
                final relativeDate = _formatRelativeDate(dateString);
                
                return Container(
                  margin: EdgeInsets.only(bottom: 12.0),
                  padding: EdgeInsets.all(18.0),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isCredit
                                ? Colors.green[100]
                                : Colors.red[100],
                            child: Icon(
                              isCredit
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: isCredit ? Colors.green : Colors.red,
                            ),
                          ),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCredit ? 'Paiement reçu' : 'Paiement envoyé',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                operator,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${isCredit ? '+' : '-'}${_formatAmount(amount)} $currency',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isCredit ? Colors.green : Colors.red,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            relativeDate,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
