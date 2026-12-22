
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:phonevalue_ai/app.dart';
import 'package:phonevalue_ai/providers/history_provider.dart';
import 'package:phonevalue_ai/providers/settings_provider.dart';
import 'package:phonevalue_ai/repositories/history_repository.dart';
import 'history_provider_test.dart' show FakeDb;

Future<Widget> _app({bool onboarded = false, String lang = 'fr'}) async {
  SharedPreferences.setMockInitialValues({
    'onboardingDone': onboarded,
    'lang': lang,
  });

  final s = SettingsProvider();
  await s.load();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: s),
      ChangeNotifierProvider(
        create: (_) => HistoryProvider(HistoryRepository(FakeDb()))..load(),
      ),
    ],
    child: const PhoneValueApp(),
  );
}

void main() {
  testWidgets('splash -> onboarding -> home navigation', (t) async {
    await t.pumpWidget(await _app());

    expect(find.text('PhoneValue AI'), findsOneWidget);

    await t.pump(const Duration(milliseconds: 2400));
    await t.pumpAndSettle();

    expect(find.text('Estimez le prix'), findsOneWidget);

    await t.tap(find.text('Passer'));
    await t.pumpAndSettle();

    expect(find.text('Estimer mon téléphone'), findsOneWidget);
  });

  testWidgets('home shows empty-history state', (t) async {
    await t.binding.setSurfaceSize(const Size(1200, 2000));

    await t.pumpWidget(await _app(onboarded: true, lang: 'en'));

    await t.pump(const Duration(milliseconds: 2400));
    await t.pumpAndSettle();

    expect(find.text('No estimates yet.'), findsOneWidget);

    await t.binding.setSurfaceSize(null);
  });

  testWidgets('form shows error state (no fake prediction) when backend is unreachable', (t) async {
    await t.pumpWidget(await _app(onboarded: true, lang: 'en'));

    await t.pump(const Duration(milliseconds: 2400));
    await t.pumpAndSettle();

    await t.tap(find.text('Estimate my phone'));
    await t.pumpAndSettle(const Duration(seconds: 20));

    expect(find.text('Retry'), findsOneWidget);
  });
}
