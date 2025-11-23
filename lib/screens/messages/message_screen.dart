import 'package:flutter/material.dart';
import './widgets/message_card.dart';
import './widgets/message_stats_widget.dart';
import './widgets/message_filter_bar.dart';
import 'package:dio/dio.dart';
import '../../utils/secure_storage_service.dart';
import '../../utils/app_spacing.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MyMessagePage extends StatefulWidget {
  const MyMessagePage({super.key});

  @override
  State<MyMessagePage> createState() => _MyMessagePageState();
}

class _MyMessagePageState extends State<MyMessagePage> {
  List<Map<String, dynamic>> messages = [];
  String? _token;
  Map<String, dynamic>? _userInfo;
  bool isLoading = true;
  final dio = Dio();
  MessageFilter _currentFilter = MessageFilter.all;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  /// 🔧 Fonction d'initialisation asynchrone
  Future<void> _initialize() async {
    await _loadToken();
    await _loadUserData();
    await fetchMessages();
  }

  /// 🔑 Charge le token depuis le SecureStorage
  Future<void> _loadToken() async {
    final token = await SecureStorageService.getToken();
    if (token == null) {
      debugPrint("⚠️ Aucun token trouvé");
      return;
    }
    setState(() => _token = token);
    debugPrint("🔑 Token chargé : $token");
  }

  /// 👤 Charge les infos utilisateur
  Future<void> _loadUserData() async {
    final user = await SecureStorageService.getUserData();
    if (user != null) {
      setState(() => _userInfo = user);
    }
  }

  Future<void> fetchMessages() async {
    try {
      final response = await dio.get(
        '${dotenv.get('API_URL')}/api/messages/${_userInfo?['id']}',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      
      print("📨 Messages reçus du backend : ${response.data}");
      if (response.statusCode == 200) {
        final fetchedMessages = List<Map<String, dynamic>>.from(response.data);
        
        // Trier par date (plus récent en premier)
        fetchedMessages.sort((a, b) {
          final dateA = _parseDate(a['receued_at'] ?? a['received_at'] ?? '');
          final dateB = _parseDate(b['receued_at'] ?? b['received_at'] ?? '');
          return dateB.compareTo(dateA);
        });
        
        setState(() {
          messages = fetchedMessages;
          isLoading = false;
        });
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur lors du chargement des messages: $e');
      setState(() => isLoading = false);
    }
  }

  DateTime _parseDate(String dateString) {
    try {
      if (dateString.isEmpty) return DateTime(1970);
      if (dateString.contains('T') || dateString.contains('Z')) {
        return DateTime.parse(dateString);
      }
      return DateTime.tryParse(dateString) ?? DateTime(1970);
    } catch (e) {
      return DateTime(1970);
    }
  }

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

  List<Map<String, dynamic>> get _filteredMessages {
    switch (_currentFilter) {
      case MessageFilter.incoming:
        return messages.where((msg) => _isCreditTransaction(msg)).toList();
      case MessageFilter.outgoing:
        return messages.where((msg) => !_isCreditTransaction(msg)).toList();
      case MessageFilter.all:
      default:
        return messages;
    }
  }

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await fetchMessages();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Calculer les statistiques
    final totalMessages = messages.length;
    final incomingCount = messages.where((msg) => _isCreditTransaction(msg)).length;
    final outgoingCount = totalMessages - incomingCount;
    
    double totalVolumeCDF = 0.0;
    double totalVolumeUSD = 0.0;
    
    for (var msg in messages) {
      final amount = (msg['amount'] is num)
          ? msg['amount'].toDouble()
          : double.tryParse(msg['amount'].toString()) ?? 0.0;
      final currency = msg['currency']?.toString().toUpperCase() ?? '';
      
      if (currency.contains('CDF') || currency == 'FC') {
        totalVolumeCDF += amount;
      } else if (currency.contains('USD')) {
        totalVolumeUSD += amount;
      }
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Titre
              const Text(
                'Messages',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              AppSpacing.medium,
              
              // Statistiques
              MessageStatsWidget(
                totalMessages: totalMessages,
                totalVolumeCDF: totalVolumeCDF,
                totalVolumeUSD: totalVolumeUSD,
                incomingCount: incomingCount,
                outgoingCount: outgoingCount,
              ),
              
              AppSpacing.large,
              
              // Filtres
              MessageFilterBar(
                currentFilter: _currentFilter,
                onFilterChanged: (filter) {
                  setState(() => _currentFilter = filter);
                },
              ),
              
              AppSpacing.large,
              
              // Liste des messages
              if (_filteredMessages.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'Aucun message trouvé 📭',
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                  ),
                )
              else
                ..._filteredMessages.map((msg) {
                  final isCredit = _isCreditTransaction(msg);
                  return PaymentCard(
                    operateur: msg['sender'] ?? 'Inconnu',
                    montant: (msg['amount'] is num)
                        ? msg['amount'].toDouble()
                        : double.tryParse(msg['amount'].toString()) ?? 0.0,
                    devise: msg['currency'] ?? '',
                    expediteur: msg['sender'] ?? '',
                    reference: msg['reference'] ?? '',
                    date: msg['receued_at'] ?? msg['received_at'] ?? '',
                    message: msg['content'] ?? '',
                    isCredit: isCredit,
                  );
                }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
