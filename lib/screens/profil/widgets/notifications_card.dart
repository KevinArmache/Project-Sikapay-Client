import 'package:flutter/material.dart';

class NotificationsCard extends StatelessWidget {
  const NotificationsCard({super.key});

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
            'Notifications rapides',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 16),

          // Liste des options de notification
          Column(
            children: [
              _buildNotificationOption(Icons.sms, 'SMS'),
              _buildNotificationOption(Icons.email, 'Email'),
              _buildNotificationOption(Icons.notifications, 'Push'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationOption(IconData icon, String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          // Icône
          Icon(icon, color: Colors.blue, size: 20),

          const SizedBox(width: 12),

          // Texte
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.black),
            ),
          ),

          // Toggle switch
          Switch(
            value: true, // Vous pouvez gérer l'état avec un booléen
            onChanged: (bool value) {
              // Gérer le changement d'état ici
            },
            activeThumbColor: Colors.blue,
          ),
        ],
      ),
    );
  }
}
