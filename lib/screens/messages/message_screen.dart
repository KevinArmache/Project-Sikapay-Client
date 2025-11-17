import 'package:flutter/material.dart';
import './widgets/message_card.dart';
import 'package:dio/dio.dart';
import '../../utils/secure_storage_service.dart';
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

  @override
  void initState() {
    super.initState();
    _initialize(); // Appel sans await
  }

  /// 🔧 Fonction d'initialisation asynchrone
  Future<void> _initialize() async {
    await _loadToken();
    await _loadUserData();
    await fetchMessages(); // place-la ici pour être sûre que _userInfo est chargé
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
      // ⚙️ Ton backend doit renvoyer une liste JSON du type :
      // [
      //   {
      //     "operateur": "M-Pesa",
      //     "montant": 25000,
      //     "devise": "KSH",
      //     "expediteur": "254712345678",
      //     "reference": "QK123456789",
      //     "date": "25/09/2024 14:45",
      //     "message": "Vous avez reçu 25000 KSH de ..."
      //   },
      //   ...
      // ]
      print("📨 Messages reçus du backend : ${response.data}");
      if (response.statusCode == 200) {
        setState(() {
          messages = List<Map<String, dynamic>>.from(response.data);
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

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await fetchMessages();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 600),
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: messages.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    SizedBox(height: 200),
                    Center(
                      child: Text(
                        'Aucun message trouvé 📭',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return PaymentCard(
                      operateur: msg['sender'] ?? 'Inconnu',
                      montant: (msg['amount'] is num)
                          ? msg['amount'].toDouble()
                          : double.tryParse(msg['amount'].toString()) ?? 0.0,
                      devise: msg['currency'] ?? '',
                      expediteur: msg['sender'] ?? '',
                      reference: msg['reference'] ?? '',
                      date: msg['receued_at'] ?? '',
                      message: msg['content'] ?? '',
                    );
                  },
                ),
        ),
      ),
    );
  }
}
