import 'package:flutter/material.dart';
import 'package:flutter_tp2/utils/themeController.dart';

class SettingsApp extends StatelessWidget {
  const SettingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, themeMode, _) {
        final isDarkMode = themeMode == ThemeMode.dark;

        return ListView(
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
          ],
        );
      },
    );
  }

}
