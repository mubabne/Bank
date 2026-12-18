import 'package:bank_app/bank_transaction.dart';
import 'package:bank_app/server/app_strings.dart';
import 'package:bank_app/login_page.dart';
import 'package:bank_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget loginApp() =>
      MaterialApp(theme: AppTheme.light, home: const LoginPage());

  testWidgets('shows the production login screen', (tester) async {
    await tester.pumpWidget(loginApp());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.byKey(const Key('gmailButton')), findsNothing);
  });

  testWidgets('switches to sign up mode', (tester) async {
    await tester.pumpWidget(loginApp());

    await tester.ensureVisible(find.byKey(const Key('toggleAuthModeButton')));
    await tester.tap(find.byKey(const Key('toggleAuthModeButton')));
    await tester.pump();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byKey(const Key('displayNameField')), findsOneWidget);
    expect(find.text('Already have an account?'), findsOneWidget);
  });

  testWidgets('shows the login screen in Mongolian', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('mn'),
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const LoginPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Тавтай морил'), findsOneWidget);
    expect(find.text('Нэвтрэх'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
  });

  test('translates category names', () {
    const english = Locale('en');
    const mongolian = Locale('mn');
    expect(
      AppStrings.forLocale(english).categoryName('Groceries'),
      'Groceries',
    );
    expect(AppStrings.forLocale(mongolian).categoryName('Groceries'), 'Хүнс');
    expect(AppStrings.forLocale(mongolian).categoryName('Unknown'), 'Unknown');
    expect(
      AppStrings.forLocale(mongolian).savingsNote('Deposit', deposit: true),
      'Хуримтлалд нэмсэн',
    );
  });

  test('formats Mongolian tugriks with the tugrik symbol', () {
    expect(formatMoney(125000, currency: 'MNT'), '₮125,000');
    expect(formatMoney(48500, currency: 'MNT', sign: '-'), '-₮48,500');
  });
}
