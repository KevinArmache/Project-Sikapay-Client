import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class AccountInfoCard extends StatelessWidget {
  final Map<String, dynamic>? userInfo;
  final String memberSince;

  const AccountInfoCard({
    super.key,
    this.userInfo,
    this.memberSince = 'N/A',
  });

  /// Formate une date de manière lisible
  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays == 0) {
        return 'Aujourd\'hui, ${DateFormat('HH:mm').format(date)}';
      } else if (difference.inDays == 1) {
        return 'Hier, ${DateFormat('HH:mm').format(date)}';
      } else {
        return DateFormat('dd MMMM yyyy, HH:mm', 'fr_FR').format(date);
      }
    } catch (e) {
      return dateString;
    }
  }

  /// Récupère le nom de l'appareil
  String _getDeviceName() {
    try {
      if (Platform.isAndroid) return 'Android';
      if (Platform.isIOS) return 'iOS';
      if (Platform.isWindows) return 'Windows';
      if (Platform.isMacOS) return 'macOS';
      if (Platform.isLinux) return 'Linux';
      return 'Web/Autre';
    } catch (e) {
      return 'Mobile';
    }
  }

  /// Récupère la localisation (peut être récupérée depuis l'API ou les données utilisateur)
  String _getLocation() {
    if (userInfo?['location'] != null) {
      return userInfo!['location'].toString();
    }
    if (userInfo?['city'] != null && userInfo?['country'] != null) {
      return '${userInfo!['city']}, ${userInfo!['country']}';
    }
    return 'Non spécifiée';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Titre
          const Text(
            'Informations du compte',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 24),

          // Informations du compte
          Column(
            children: [
              _buildInfoItem('Membre depuis', memberSince),
              _buildInfoItem('Dernière connexion', _formatDate(userInfo?['lastLogin'] ?? userInfo?['updatedAt'])),
              _buildInfoItem('Appareil', _getDeviceName()),
              _buildInfoItem('Localisation', _getLocation()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label en gras
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 4),

          // Valeur
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
