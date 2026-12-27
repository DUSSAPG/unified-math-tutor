import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/tutor/tutor_screen.dart';
import 'package:unified_math_tutor/screens/upgrade/upgrade_screen.dart';
import 'package:unified_math_tutor/screens/packs/exam_packs_screen.dart';
import 'package:unified_math_tutor/screens/topics/topics_screen.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

Widget app(Widget screen, {bool dark = false, double scale = 1}) => MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: child!),
      home: Scaffold(body: screen),
    );

void main() {
  test(
      'new availability keys say shared pool, unavailable AI/Oxford and no ALI',
      () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.availabilityHomeWhatsNewBody, contains('not yet available'));
    expect(en.availabilityOnboardingTechBadge,
        'Local practice and saved progress');
    expect(en.availabilityGcseFoundationOption, contains('shared KS4 pool'));
    expect(en.availabilityGcseHigherOption, contains('same shared KS4 pool'));
    expect(
        en.availabilitySharedPoolNotice, contains('not separate tier papers'));
    for (final locale in AppLocalizations.supportedLocales) {
      expect(lookupAppLocalizations(locale).availabilityTutorTitle,
          contains('not yet available'));
    }
  });

  test('source translations and approval records are not invented', () {
    final arb =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map;
    for (final key in arb.keys.where((k) => k.startsWith('availability'))) {
      expect(
          arb['@$key']['description'], contains('pending linguistic review'));
    }
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      for (final size in [const Size(360, 640), const Size(640, 360)]) {
        testWidgets('availability layouts $size $scale dark=$dark', (t) async {
          SharedPreferences.setMockInitialValues({'tutor_credits': 7});
          final prefs = await SharedPreferences.getInstance();
          final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          for (final screen in const [
            TutorScreen(),
            UpgradeScreen(),
            ExamPacksScreen(),
            TopicsScreen()
          ]) {
            await t.pumpWidget(app(screen, dark: dark, scale: scale));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull, reason: '$screen');
            expect(find.text('PREMIUM'), findsNothing);
            expect(find.text('Powered by Adaptive Learning Intelligence'),
                findsNothing);
            expect(find.text('Recommended'), findsNothing);
            if (screen is TutorScreen) {
              expect(find.byType(TextField), findsNothing);
              expect(find.text('AI Tutor - not yet available'), findsOneWidget);
              expect(
                  {for (final k in prefs.getKeys()) k: prefs.get(k)}, before);
            }
          }
        });
      }
    }
  }
}
