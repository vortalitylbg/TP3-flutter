import 'package:flutter/material.dart';
import 'package:flutter_tp2/screens/affichage_plog.dart';
import 'package:flutter_tp2/screens/main_app/login_app.dart';
import 'package:flutter_tp2/services/config.dart';
import 'package:flutter_tp2/utils/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Flutter Demo',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.orange,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.orange.shade50,
              indicatorColor: Colors.orange,
              iconTheme: const WidgetStatePropertyAll<IconThemeData?>(
                IconThemeData(color: Colors.black),
              ),
              labelTextStyle: const WidgetStatePropertyAll<TextStyle?>(
                TextStyle(color: Colors.black),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.orange,
              brightness: Brightness.dark,
            ),
          ),
          home: const PageLogP(),
          routes: {'/login_app': (context) => const LoginApp()},
        );
      },
    );
  }
}
