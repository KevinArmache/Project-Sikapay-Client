import 'package:flutter/material.dart';

class MyHistoricPage extends StatelessWidget {
  const MyHistoricPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ❌ SUPPRIMEZ Scaffold et AppBar
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            const Text(
              'Historique des transactions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            // Exemple d'élément d'historique avec status, reference de paiement
            ListTile(
              leading: Icon(Icons.payment),
              title: Text('Paiement reçu'),
              subtitle: Text('12 juin 2024 - 14:30'),
              trailing: Text(
                '+150 000 FC',
                style: TextStyle(color: Colors.green),
              ),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.payment),
              title: Text('Paiement envoyé'),
              subtitle: Text('11 juin 2024 - 10:15'),
              trailing: Text('-75 000 FC', style: TextStyle(color: Colors.red)),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.payment),
              title: Text('Paiement reçu'),
              subtitle: Text('10 juin 2024 - 09:00'),
              trailing: Text(
                '+200 000 FC',
                style: TextStyle(color: Colors.green),
              ),
            ),
            // Ajoutez plus d'éléments selon vos besoins
          ],
        ),
      ),
    );
  }
}
