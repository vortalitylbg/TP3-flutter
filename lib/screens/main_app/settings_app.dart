import 'package:flutter/material.dart';
import 'package:flutter_tp2/models/usr.dart';
import 'package:flutter_tp2/screens/main_app/modification_info_user.dart';
import 'package:flutter_tp2/services/api/gestionToken/gestion_token.dart';
import 'package:flutter_tp2/services/api/gestionUsr/usr_api.dart';
import 'package:flutter_tp2/utils/theme_controller.dart';
import 'package:flutter_tp2/widgets/user_infocard.dart';

class SettingsApp extends StatefulWidget {
  const SettingsApp({super.key});

  @override
  State<SettingsApp> createState() => _SettingsAppState();
}

class _SettingsAppState extends State<SettingsApp> {
  Usr? userInfo;
  bool isLoading = true;
  bool isLog = false;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final token = await GestionToken.getToken();

    if (!mounted) return;

    if (token == null || token.isEmpty) {
      setState(() {
        userInfo = null;
        isLoading = false;
        isLog = false;
      });
      return;
    }

    final info = await UsrApi.rechercheInfoUsr();

    if (!mounted) return;

    setState(() {
      userInfo = info;
      isLoading = false;
      isLog = info != null;
    });
  }

  Future<void> _editUserInfo() async {
    final user = userInfo;
    if (user == null) return;

    final updatedUser = await Navigator.push<Usr>(
      context,
      MaterialPageRoute(builder: (_) => ModificationInfoUser(user: user)),
    );

    if (!mounted || updatedUser == null) return;
    setState(() => userInfo = updatedUser);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, themeMode, _) {
        final isDarkMode = themeMode == ThemeMode.dark;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.brightness_6_outlined),
              title: Text(
                isDarkMode ? 'Passer en mode clair' : 'Passer en mode sombre',
              ),
              value: isDarkMode,
              onChanged: (isEnabled) {
                themeController.toggleTheme();
              },
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (userInfo != null)
              UserInfoCard(user: userInfo!, onEdit: _editUserInfo)
            else
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aucun utilisateur connecté.'),
                ),
              ),
          ],
        );
      },
    );
  }
}
