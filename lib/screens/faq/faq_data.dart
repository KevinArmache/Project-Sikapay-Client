import 'package:flutter/material.dart';

class FaqItem {
  final String question;
  final String answer;

  FaqItem({
    required this.question,
    required this.answer,
  });
}

class FaqCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<FaqItem> items;

  FaqCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });
}

class FaqData {
  static final List<FaqCategory> categories = [
    // 📱 Général
    FaqCategory(
      title: 'Général',
      icon: Icons.info_outline,
      color: Colors.blue,
      items: [
        FaqItem(
          question: 'Qu\'est-ce que Sikapay ?',
          answer: 'Sikapay est une application mobile de gestion de paiements qui analyse automatiquement vos SMS de transactions (M-PESA, Airtel Money, etc.) pour calculer votre volume de transactions et vous permettre de configurer des webhooks pour automatiser vos processus métier.',
        ),
        FaqItem(
          question: 'Sur quelles plateformes Sikapay est-il disponible ?',
          answer: 'Actuellement, Sikapay est disponible sur Android. Une version iOS est prévue prochainement.',
        ),
        FaqItem(
          question: 'L\'application est-elle gratuite ?',
          answer: 'Oui, Sikapay est entièrement gratuit. Aucun frais d\'abonnement ou de transaction n\'est appliqué.',
        ),
      ],
    ),

    // 🔐 Compte et Connexion
    FaqCategory(
      title: 'Compte et Connexion',
      icon: Icons.account_circle_outlined,
      color: Colors.purple,
      items: [
        FaqItem(
          question: 'Comment créer un compte ?',
          answer: '1. Ouvrez l\'application\n2. Appuyez sur "S\'inscrire"\n3. Remplissez vos informations (nom, email, téléphone, mot de passe)\n4. Validez votre compte via l\'email de confirmation\n5. Connectez-vous avec vos identifiants',
        ),
        FaqItem(
          question: 'J\'ai oublié mon mot de passe, que faire ?',
          answer: '1. Sur l\'écran de connexion, cliquez sur "Mot de passe oublié"\n2. Entrez votre adresse email\n3. Vous recevrez un lien de réinitialisation par email\n4. Suivez les instructions pour créer un nouveau mot de passe',
        ),
        FaqItem(
          question: 'Comment me déconnecter ?',
          answer: '1. Allez dans l\'onglet Profil (icône utilisateur en bas)\n2. Faites défiler vers le bas\n3. Appuyez sur le bouton "Déconnexion"',
        ),
      ],
    ),

    // 💰 Volume Total
    FaqCategory(
      title: 'Volume Total',
      icon: Icons.account_balance_wallet_outlined,
      color: Colors.green,
      items: [
        FaqItem(
          question: 'Qu\'est-ce que le "Volume total" ?',
          answer: 'Le volume total représente la somme de toutes vos transactions (entrées + sorties), et non votre solde disponible.\n\nExemple :\n• Vous recevez 100 USD\n• Vous envoyez 50 USD\n• Volume total : 150 USD (100 + 50)\n• Solde réel : 50 USD (100 - 50)',
        ),
        FaqItem(
          question: 'Comment est calculé le volume total ?',
          answer: 'Le volume est calculé automatiquement à partir de tous les SMS de paiement reçus sur votre téléphone. L\'application analyse les SMS de M-PESA, Airtel Money, Orange Money, etc.',
        ),
        FaqItem(
          question: 'Le volume s\'affiche en quelle devise ?',
          answer: 'Le volume s\'affiche en CDF (Francs Congolais) par défaut, avec une conversion en USD si vous avez des transactions en dollars. Le taux de change est récupéré automatiquement depuis des APIs en ligne.',
        ),
        FaqItem(
          question: 'Puis-je masquer le montant du volume ?',
          answer: 'Oui ! Sur le dashboard, appuyez sur l\'icône œil à côté du volume pour le masquer/afficher.',
        ),
      ],
    ),

    // 📨 Messages SMS
    FaqCategory(
      title: 'Messages SMS',
      icon: Icons.sms_outlined,
      color: Colors.orange,
      items: [
        FaqItem(
          question: 'Comment l\'application accède-t-elle à mes SMS ?',
          answer: 'Lors de la première utilisation, l\'application vous demande la permission de lire vos SMS. Elle analyse uniquement les SMS de paiement provenant d\'opérateurs connus (M-PESA, Airtel Money, etc.). Vos SMS personnels ne sont jamais lus ni stockés.',
        ),
        FaqItem(
          question: 'Quels opérateurs sont supportés ?',
          answer: 'Actuellement, Sikapay supporte :\n• M-PESA\n• Airtel Money\n• Orange Money\n• Vodacom M-Pesa\n\nD\'autres opérateurs seront ajoutés prochainement.',
        ),
        FaqItem(
          question: 'Puis-je voir tous mes messages de paiement ?',
          answer: 'Oui ! Allez dans l\'onglet Messages pour voir la liste complète de tous vos SMS de paiement analysés.',
        ),
        FaqItem(
          question: 'Comment filtrer mes messages ?',
          answer: 'Sur la page Messages, utilisez les filtres en haut :\n• Tous : Affiche tous les messages\n• Entrées : Uniquement les paiements reçus (vert)\n• Sorties : Uniquement les paiements envoyés (rouge)',
        ),
      ],
    ),

    // 🔗 Webhooks
    FaqCategory(
      title: 'Webhooks',
      icon: Icons.webhook,
      color: Colors.deepPurple,
      items: [
        FaqItem(
          question: 'Qu\'est-ce qu\'un webhook ?',
          answer: 'Un webhook est une URL qui reçoit automatiquement une notification HTTP lorsqu\'une transaction est détectée. C\'est utile pour automatiser des processus (mise à jour de base de données, envoi d\'email, etc.).',
        ),
        FaqItem(
          question: 'Comment créer un webhook ?',
          answer: '1. Allez dans l\'onglet Webhooks\n2. Sélectionnez un opérateur (M-PESA, Airtel, etc.)\n3. Donnez un nom à votre webhook\n4. Entrez l\'URL de destination\n5. Cliquez sur "Créer"',
        ),
        FaqItem(
          question: 'Quel format de données est envoyé au webhook ?',
          answer: 'Les données sont envoyées en JSON via une requête POST avec les informations : sender, amount, currency, reference, transaction_type, received_at, et content (message complet).',
        ),
        FaqItem(
          question: 'Puis-je avoir plusieurs webhooks ?',
          answer: 'Oui ! Vous pouvez créer autant de webhooks que nécessaire, pour différents opérateurs ou différentes destinations.',
        ),
      ],
    ),

    // 🔒 Sécurité
    FaqCategory(
      title: 'Sécurité',
      icon: Icons.security,
      color: Colors.red,
      items: [
        FaqItem(
          question: 'Mes données sont-elles sécurisées ?',
          answer: 'Oui ! Sikapay utilise plusieurs niveaux de sécurité :\n• Chiffrement des données\n• Authentification JWT\n• Stockage sécurisé (Flutter Secure Storage)\n• HTTPS pour toutes les communications',
        ),
        FaqItem(
          question: 'Qui peut voir mes transactions ?',
          answer: 'Seul vous avez accès à vos transactions. Aucun autre utilisateur ne peut voir vos données.',
        ),
        FaqItem(
          question: 'Puis-je supprimer mon compte ?',
          answer: 'Oui, contactez le support à l\'adresse support@sikapay.com pour demander la suppression de votre compte et de toutes vos données.',
        ),
      ],
    ),

    // ⚙️ Paramètres
    FaqCategory(
      title: 'Paramètres',
      icon: Icons.settings_outlined,
      color: Colors.grey,
      items: [
        FaqItem(
          question: 'Comment modifier mes informations personnelles ?',
          answer: '1. Allez dans l\'onglet Profil\n2. Appuyez sur "Modifier le profil"\n3. Modifiez vos informations (nom, email, téléphone)\n4. Enregistrez les modifications',
        ),
        FaqItem(
          question: 'Puis-je changer mon mot de passe ?',
          answer: 'Oui ! Dans l\'onglet Profil :\n1. Appuyez sur "Changer le mot de passe"\n2. Entrez votre mot de passe actuel\n3. Entrez votre nouveau mot de passe\n4. Confirmez le nouveau mot de passe',
        ),
      ],
    ),

    // 🐛 Dépannage
    FaqCategory(
      title: 'Dépannage',
      icon: Icons.bug_report_outlined,
      color: Colors.amber,
      items: [
        FaqItem(
          question: 'Le volume total ne s\'affiche pas correctement',
          answer: '1. Vérifiez que vous avez donné la permission de lire les SMS\n2. Tirez vers le bas sur le dashboard pour rafraîchir\n3. Vérifiez votre connexion internet\n4. Si le problème persiste, déconnectez-vous et reconnectez-vous',
        ),
        FaqItem(
          question: 'L\'application ne détecte pas mes SMS',
          answer: '1. Vérifiez que vous avez accordé la permission SMS\n2. Allez dans Paramètres > Applications > Sikapay > Permissions\n3. Activez la permission "SMS"\n4. Redémarrez l\'application',
        ),
        FaqItem(
          question: 'Le taux de change USD/CDF n\'est pas disponible',
          answer: 'Le taux de change est récupéré depuis des APIs externes. Si le message "Taux de change indisponible" s\'affiche :\n1. Vérifiez votre connexion internet\n2. Attendez quelques minutes et rafraîchissez\n3. Le taux est mis en cache pendant 1 heure',
        ),
      ],
    ),
  ];
}
