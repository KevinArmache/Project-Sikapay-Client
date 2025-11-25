import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/screens/profil/widgets/account_info_card.dart';
import 'package:myapp/screens/profil/widgets/four_boutons_grid.dart';
import 'package:myapp/screens/profil/widgets/logout_button.dart';
import '../../utils/app_spacing.dart';
import '../../providers/profile_provider.dart';
import 'widgets/profil_card.dart';
import 'widgets/settings_list.dart';
import "widgets/notifications_card.dart";

class MyProfilPage extends StatefulWidget {
  const MyProfilPage({super.key});

  @override
  State<MyProfilPage> createState() => _MyProfilPageState();
}

class _MyProfilPageState extends State<MyProfilPage> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileProvider>(context, listen: false).loadProfile();
    });
  }

  /// Fonction de rafraîchissement
  Future<void> _onRefresh() async {
    await Provider.of<ProfileProvider>(context, listen: false).refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        final userInfo = provider.userInfo;
        final isLoading = provider.isLoading;
        final totalTransactions = provider.totalTransactions;
        final volumeResult = provider.volumeResult;
        final memberSince = provider.memberSince;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  const Text(
                    'Mon profil',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  AppSpacing.medium,
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    ProfileCard(
                      name: userInfo?['name'] ?? 'Utilisateur',
                      email: userInfo?['email'] ?? 'N/A',
                      phone: userInfo?['phone'] ?? 'N/A',
                      verified: userInfo?['verified'] ?? false,
                      isPro: userInfo?['role'] == 'pro' || userInfo?['isPro'] == true,
                    ),
                  AppSpacing.medium,
                  if (!isLoading)
                    FourButtonsGrid(
                      totalTransactions: totalTransactions,
                      volumeText: volumeResult != null 
                          ? '${volumeResult.formatCDF()} FC' 
                          : '0 FC',
                      memberSince: memberSince,
                    ),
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
                  const SettingsList(),
                  AppSpacing.medium,
                  NotificationsCard(),
                  AppSpacing.medium,
                  if (!isLoading)
                    AccountInfoCard(
                      userInfo: userInfo,
                      memberSince: memberSince,
                    ),
                  AppSpacing.medium,
                  LogoutButton(),
                  AppSpacing.medium,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
