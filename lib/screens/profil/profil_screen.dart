import 'package:flutter/material.dart';
import 'package:myapp/screens/profil/widgets/account_info_card.dart';
import 'package:myapp/screens/profil/widgets/four_boutons_grid.dart';
import 'package:myapp/screens/profil/widgets/logout_button.dart';
import '../../utils/app_spacing.dart';
import 'widgets/profil_card.dart';
import 'widgets/settings_list.dart';
import "widgets/notifications_card.dart";

class MyProfilPage extends StatelessWidget {
  const MyProfilPage({super.key});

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
              'Mon profil',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            AppSpacing.medium,
            ProfileCard(
              name: 'Jean Dupont',
              email: 'jean.dupont@gmail.com',
              phone: '+33 6 78 90 12 34',
              verified: true,
              isPro: true,
            ),
            AppSpacing.medium,
            FourButtonsGrid(),
            AppSpacing.medium,
            const Text(
              "Paramètres",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            AppSpacing.medium,
            SettingsList(),
            AppSpacing.medium,
            NotificationsCard(),
            AppSpacing.medium,
            AccountInfoCard(),
            AppSpacing.medium,
            LogoutButton(),
            AppSpacing.medium,
          ],
        ),
      ),
    );
  }
}
