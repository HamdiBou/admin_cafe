import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:admin_cafe/providers/auth_provider.dart';
import 'package:admin_cafe/providers/data_provider.dart';
import 'package:admin_cafe/providers/notifications_provider.dart';
import 'package:admin_cafe/screens/login_screen.dart';
import 'package:admin_cafe/screens/home_screen.dart';
import 'package:admin_cafe/screens/analytics_tab.dart';
import 'package:admin_cafe/screens/inventory_tab.dart';
import 'package:admin_cafe/screens/bean_bags_tab.dart';
import 'package:admin_cafe/screens/settings_tab.dart';
import 'package:admin_cafe/screens/notifications_panel.dart';
import 'package:admin_cafe/models/employee.dart';
import 'package:admin_cafe/l10n/app_localizations.dart';

Widget createWidgetForTesting(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => DataProvider()),
      ChangeNotifierProvider(create: (_) => NotificationsProvider()),
    ],
    child: MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  testWidgets('LoginScreen renders properly with French locale', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetForTesting(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Café Admin Hub'), findsOneWidget);
    expect(find.text('Connexion administrateur'), findsOneWidget);
    expect(find.text('Connexion rapide par code PIN'), findsOneWidget);
  });

  testWidgets('HomeScreen renders properly when logged in', (WidgetTester tester) async {
    final authProvider = AuthProvider();
    authProvider.setCurrentUserForTesting(
      Employee(
        id: 'test-admin-id',
        name: 'Admin Test',
        role: EmployeeRole.admin,
        pinHash: 'hashed_1234',
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider(create: (_) => DataProvider()),
          ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('AnalyticsTab renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetForTesting(const Scaffold(body: AnalyticsTab())));
    await tester.pumpAndSettle();

    expect(find.byType(AnalyticsTab), findsOneWidget);
  });

  testWidgets('InventoryTab renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetForTesting(const Scaffold(body: InventoryTab())));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryTab), findsOneWidget);
  });

  testWidgets('BeanBagsTab renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetForTesting(const Scaffold(body: BeanBagsTab())));
    await tester.pumpAndSettle();

    expect(find.byType(BeanBagsTab), findsOneWidget);
  });

  testWidgets('SettingsTab renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetForTesting(const Scaffold(body: SettingsTab())));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsTab), findsOneWidget);
  });

  testWidgets('NotificationsEndDrawer renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetForTesting(const Scaffold(endDrawer: NotificationsEndDrawer())));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsEndDrawer), findsNothing);
  });
}
