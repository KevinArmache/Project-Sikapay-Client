import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../utils/secure_storage_service.dart';

class MyHistoricPage extends StatefulWidget {
  const MyHistoricPage({super.key});

  @override
  State<MyHistoricPage> createState() => _MyHistoricPageState();
}

class _MyHistoricPageState extends State<MyHistoricPage> {
  final Dio _dio = Dio();
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;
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
    await _loadTransactions();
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
    }
  }

  /// Charge les transactions depuis l'API
  Future<void> _loadTransactions() async {
    try {
      if (_token == null || _userInfo == null || _userInfo!['id'] == null) {
        setState(() => _isLoading = false);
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

        if (mounted) {
          setState(() {
            _transactions = messages;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement des transactions: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Parse une date depuis une string
  DateTime _parseDate(String dateString) {
    try {
      if (dateString.isEmpty) return DateTime(1970);
      if (dateString.contains('T')) {
        return DateTime.parse(dateString);
      }
      if (dateString.contains('Z')) {
        return DateTime.parse(dateString);
      }
      return DateTime.tryParse(dateString) ?? DateTime(1970);
    } catch (e) {
      return DateTime(1970);
    }
  }

  /// Formate une date de manière lisible
  String _formatDate(String dateString) {
    try {
      final date = _parseDate(dateString);
      return '${date.day} ${_getMonthName(date.month)} ${date.year} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  /// Retourne le nom du mois en français
  String _getMonthName(int month) {
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];
    return months[month - 1];
  }

  /// Détermine si c'est une transaction de crédit (réception)
  bool _isCreditTransaction(Map<String, dynamic> transaction) {
    try {
      if (transaction['transaction_type'] != null) {
        final type = transaction['transaction_type'].toString().toLowerCase();
        return type.contains('credit') || 
               type.contains('reçu') || 
               type.contains('received') ||
               type.contains('depot') ||
               type.contains('deposit');
      }
      
      final content = transaction['content']?.toString().toLowerCase() ?? '';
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

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await _loadTransactions();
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
              'Historique des transactions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_transactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(
                    'Aucune transaction trouvée 📭',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              )
            else
              ..._transactions.map((transaction) {
                final amount = (transaction['amount'] is num)
                    ? transaction['amount'].toDouble()
                    : double.tryParse(transaction['amount'].toString()) ?? 0.0;
                final currency = transaction['currency'] ?? 'FC';
                final isCredit = _isCreditTransaction(transaction);
                final dateString = transaction['receued_at'] ?? 
                                  transaction['received_at'] ?? 
                                  '';
                final formattedDate = _formatDate(dateString);
                final reference = transaction['reference'] ?? 'N/A';
                final sender = transaction['sender'] ?? 'Inconnu';
                
                return Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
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
                      title: Text(
                        isCredit ? 'Paiement reçu' : 'Paiement envoyé',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(formattedDate),
                          if (reference != 'N/A')
                            Text('Réf: $reference', style: TextStyle(fontSize: 12)),
                          Text('De: $sender', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      trailing: Text(
                        '${isCredit ? '+' : '-'}${_formatAmount(amount)} $currency',
                        style: TextStyle(
                          color: isCredit ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Divider(),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
