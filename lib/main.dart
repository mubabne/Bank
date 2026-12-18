import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_page.dart';
import 'server/app_strings.dart';
import 'server/language_controller.dart';
import 'login_page.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://edjhxbjcagkedxnvxdev.supabase.co',
    ),
    publishableKey: const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: 'sb_publishable_rUHHevvZQthQKCZmrtp8rA_jZVZfpNt',
    ),
  );

  final auth = Supabase.instance.client.auth;
  LanguageController.instance.applyUserPreference(auth.currentUser);
  auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.signedIn) {
      LanguageController.instance.applyUserPreference(data.session?.user);
    }
  });

  runApp(const BankMailApp());
}

class BankMailApp extends StatelessWidget {
  const BankMailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LanguageController.instance,
      builder: (context, language, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mailance',
        theme: AppTheme.light,
        locale: language.locale,
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const _AuthGate(),
        routes: {
          LoginPage.routeName: (context) => const LoginPage(),
          DashboardPage.routeName: (context) => const DashboardPage(),
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        return auth.currentSession == null
            ? const LoginPage()
            : const DashboardPage();
      },
    );
  }
}

class MyApp extends BankMailApp {
  const MyApp({super.key});
}
