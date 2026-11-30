// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tp2/main.dart';
import 'package:flutter_tp2/models/usr.dart';
import 'package:flutter_tp2/widgets/user_infocard.dart';

void main() {
  testWidgets('displays the user profile fields and initials', (
    WidgetTester tester,
  ) async {
    const user = Usr(
      id: 7,
      email: 'jeanne@example.com',
      nom: 'Durand',
      prenom: 'Jeanne',
      role: 'Administratrice',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: UserInfoCard(user: user)),
      ),
    );

    expect(find.text('JD'), findsOneWidget);
    expect(find.text('Jeanne'), findsOneWidget);
    expect(find.text('Durand'), findsOneWidget);
    expect(find.text('jeanne@example.com'), findsOneWidget);
    expect(find.text('Administratrice'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('opens login when the profile button is tapped', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();

    expect(find.text('Login Screen'), findsOneWidget);
  });

  testWidgets('opens settings when the settings destination is selected', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Passer en mode sombre'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });
}
