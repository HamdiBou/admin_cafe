import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:admin_cafe/main.dart';
import 'package:admin_cafe/screens/login_screen.dart';
import 'package:admin_cafe/screens/home_screen.dart';
import 'package:admin_cafe/providers/auth_provider.dart';
import 'package:admin_cafe/providers/data_provider.dart';

void main() {
  testWidgets('App starts on LoginScreen with Admin mode enabled by default', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is 'Café Admin Hub'.
    expect(find.text('Café Admin Hub'), findsOneWidget);

    // Verify that we are in 'Connexion administrateur' by default.
    expect(find.text('Email administrateur'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);

    // Verify PIN field is not visible initially.
    expect(find.text("Entrer le code PIN de l'employé"), findsNothing);
  });

  testWidgets('Can toggle between Admin Login and PIN Quick Login', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Tap on the 'Connexion rapide par code PIN' choice chip
    await tester.tap(find.text('Connexion rapide par code PIN'));
    await tester.pumpAndSettle();

    // Verify PIN input field is now visible.
    expect(find.text("Entrer le code PIN de l'employé"), findsOneWidget);

    // Verify Admin fields are not visible.
    expect(find.text('Email administrateur'), findsNothing);
  });
}
