import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/fractions_of_a_set/fractions_of_a_set_session.dart';
import 'package:unified_math_tutor/models/interactive_lab_id.dart';
import 'package:unified_math_tutor/screens/labs/football_precision_lab_screen.dart';
import 'package:unified_math_tutor/screens/labs/fraction_builder_screen.dart';
import 'package:unified_math_tutor/screens/labs/fractions_of_a_set/fractions_of_a_set_screen.dart';
import 'package:unified_math_tutor/screens/settings/parent_teacher_tools_screen.dart';
import 'package:unified_math_tutor/screens/topics/topic_learning_hub_screen.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/discovery_card_catalog_service.dart';
import 'package:unified_math_tutor/services/guided_narration_service.dart';
import 'package:unified_math_tutor/services/interactive_labs_progress_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/recall_card_catalog_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-INT-01E: regression tests for the five learner-facing observations
/// recorded in MI-INT-01D (O-1 to O-5). Each group fails on 8e9caa5 and
/// passes with the fix (see docs/integration/MI_INT_01E_LEARNER_POLISH.md).
void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await OnboardingProfileService.instance.init();
    await LearnerProfilesService.instance.init();
    await InteractiveLabsProgressService.instance.init();
    for (final id in InteractiveLabId.values) {
      await InteractiveLabsProgressService.instance.markFirstUseSeen(id);
    }
    GuidedNarrationService.instance.debugReset();
  });

  Widget app(Widget home,
      {double textScale = 1,
      bool dark = false,
      double leftInset = 0,
      EdgeInsets systemInsets = EdgeInsets.zero}) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final inset = EdgeInsets.only(left: leftInset) + systemInsets;
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: mq.padding + inset,
            viewPadding: mq.viewPadding + inset,
          ),
          child: child!,
        );
      },
      home: home,
    );
  }

  void useSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Finder k(String key) => find.byKey(Key(key));

  // -------------------------------------------------------------------------
  group('O-1 Fractions of a Set: primary action brought into view', () {
    /// First seed whose first item is a "find" with tray steps.
    int traySeed() {
      for (var seed = 0; seed < 5000; seed++) {
        final it = fosDeck(seed)[0];
        if (it.hasTraySteps && it.find != null && it.find!.d >= 5) {
          return seed;
        }
      }
      return -1;
    }

    bool enabled(WidgetTester tester, String key) => switch (
            tester.widget(k(key))) {
          OutlinedButton(:final onPressed) => onPressed != null,
          FilledButton(:final onPressed) => onPressed != null,
          _ => throw StateError(key),
        };

    void expectInPanel(WidgetTester tester, String key, String label) {
      final panel = tester.getRect(k('fractionsOfASetPanelScroll'));
      final r = tester.getRect(k(key));
      expect(r.top, greaterThanOrEqualTo(panel.top - 0.5),
          reason: '$label: $key top $r in $panel');
      expect(r.bottom, lessThanOrEqualTo(panel.bottom + 0.5),
          reason: '$label: $key below the fold $r in $panel');
    }

    /// Pixel 6a landscape as measured in MI-INT-01D: status bar 24 dp on
    /// top, gesture bar 24 dp at the bottom, camera cut-out 38 dp on the
    /// left. Leaves a ~303 dp panel at 915 x 412, as on the device.
    const pixelLandscape = EdgeInsets.fromLTRB(38, 24, 0, 24);

    Finder stepperIncrease() {
      final s = k('fractionsOfASetTopNumber').evaluate().isNotEmpty
          ? 'fractionsOfASetTopNumber'
          : 'fractionsOfASetPrediction';
      return find.descendant(of: k(s), matching: k('increase'));
    }

    for (final (name, size, dark) in [
      ('915x412 light', const Size(915, 412), false),
      ('915x412 dark', const Size(915, 412), true),
      ('780x360 light', const Size(780, 360), false),
    ]) {
      testWidgets('2.0x landscape $name: Confirm, groups ready and Take',
          (tester) async {
        final seed = traySeed();
        expect(seed, isNonNegative);
        useSize(tester, size);
        await tester.pumpWidget(app(
            FractionsOfASetScreen(seedForTesting: seed),
            textScale: 2,
            dark: dark,
            systemInsets: pixelLandscape));
        await tester.pumpAndSettle();
        expect(k('fractionsOfASetLandscapeLayout'), findsOneWidget);

        // Each step reproduces the device state from MI-INT-01D: the control
        // the learner taps sits at the bottom edge of the panel and the
        // primary action is just below the fold. The fix must bring it in.
        Future<void> atBottomEdge(Finder f) async {
          await tester.runAsync(() => Scrollable.ensureVisible(
              tester.element(f),
              alignment: 1));
          await tester.pumpAndSettle();
        }

        // Answer: adjust with the stepper, Confirm comes into view.
        final inc = stepperIncrease();
        await atBottomEdge(inc);
        expect(
            tester.getRect(k('fractionsOfASetConfirm')).bottom,
            greaterThan(
                tester.getRect(k('fractionsOfASetPanelScroll')).bottom),
            reason: 'precondition: Confirm starts below the fold');
        await tester.tap(inc);
        await tester.pumpAndSettle();
        expectInPanel(tester, 'fractionsOfASetConfirm', '$name answer');
        await tester.tap(k('fractionsOfASetConfirm'));
        await tester.pumpAndSettle();

        // Group: after the last deal, "These groups are ready" is in view.
        while (enabled(tester, 'fractionsOfASetDeal')) {
          await atBottomEdge(k('fractionsOfASetDeal'));
          await tester.tap(k('fractionsOfASetDeal'));
          await tester.pumpAndSettle();
        }
        expectInPanel(tester, 'fractionsOfASetGroupsReady', '$name group');
        await tester.tap(k('fractionsOfASetGroupsReady'));
        await tester.pumpAndSettle();

        // Take: with the panel at its top (question in view) and Take below
        // the fold, choosing a tray (left column) brings Take into view.
        await tester.ensureVisible(k('fractionsOfASetTray-1'));
        await tester.pumpAndSettle();
        await tester.drag(k('fractionsOfASetPanelScroll'), const Offset(0, 2000));
        await tester.pumpAndSettle();
        // ignore: avoid_print
        print('[$name] take precondition: Take '
            '${tester.getRect(k('fractionsOfASetTakeConfirm'))} panel '
            '${tester.getRect(k('fractionsOfASetPanelScroll'))}');
        await tester.tap(k('fractionsOfASetTray-1'));
        await tester.pumpAndSettle();
        expectInPanel(tester, 'fractionsOfASetTakeConfirm', '$name take');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('2.0x portrait: choosing trays never scrolls the trays away',
        (tester) async {
      final seed = traySeed();
      useSize(tester, const Size(412, 915));
      await tester.pumpWidget(
          app(FractionsOfASetScreen(seedForTesting: seed), textScale: 2));
      await tester.pumpAndSettle();
      await tester.ensureVisible(k('fractionsOfASetConfirm'));
      await tester.pumpAndSettle();
      await tester.tap(k('fractionsOfASetConfirm'));
      await tester.pumpAndSettle();
      while (enabled(tester, 'fractionsOfASetDeal')) {
        await tester.ensureVisible(k('fractionsOfASetDeal'));
        await tester.pumpAndSettle();
        await tester.tap(k('fractionsOfASetDeal'));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(k('fractionsOfASetGroupsReady'));
      await tester.pumpAndSettle();
      await tester.tap(k('fractionsOfASetGroupsReady'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(k('fractionsOfASetTray-1'));
      await tester.pumpAndSettle();
      final before = tester.getRect(k('fractionsOfASetTray-1'));
      await tester.tap(k('fractionsOfASetTray-1'));
      await tester.pumpAndSettle();
      expect(tester.getRect(k('fractionsOfASetTray-1')), before,
          reason: 'trays share the panel in portrait: no auto-scroll');
      expect(tester.takeException(), isNull);
    });
  });

  // -------------------------------------------------------------------------
  group('O-2 Related chips show readable labels', () {
    Future<Map<String, String>> expectedLabels(
        WidgetTester tester,
        List<String> recall,
        List<String> discovery,
        List<String> topics) async {
      final out = <String, String>{};
      await tester.runAsync(() async {
        const en = Locale('en');
        for (final c in await RecallCardCatalogService.instance.all()) {
          if (recall.contains(c.id)) {
            out['labRelatedRecall-${c.id}'] = c.textFor(en).frontPrompt;
          }
        }
        for (final c in await DiscoveryCardCatalogService.instance.all()) {
          if (discovery.contains(c.id)) {
            out['labRelatedDiscovery-${c.id}'] = c.textFor(en).title;
          }
        }
        for (final t in topics) {
          out['labRelatedPractice-$t'] =
              (await TopicCatalogService.instance.byId(t, en)).title;
        }
      });
      return out;
    }

    for (final (name, screen, recall, discovery, topics) in [
      (
        'Fraction Builder',
        const FractionBuilderScreen() as Widget,
        ['ratio-bar-model-visual', 'num-fraction-to-decimal'],
        ['cooking-fraction-conversion'],
        ['fractions'],
      ),
      (
        'Football Precision',
        const FootballPrecisionLabScreen() as Widget,
        ['stats-mean-formula', 'geo-bearings-strategy'],
        ['football-goal-conversion', 'football-pass-accuracy'],
        ['statistics_probability', 'geometry_measures'],
      ),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$name at ${scale}x: no raw ids, catalog labels',
            (tester) async {
          useSize(tester, const Size(412, 915));
          final expected =
              await expectedLabels(tester, recall, discovery, topics);
          expect(expected.length,
              recall.length + discovery.length + topics.length);
          await tester.pumpWidget(app(screen, textScale: scale));
          await tester.pumpAndSettle();
          for (final MapEntry(:key, :value) in expected.entries) {
            final chip = k(key);
            await tester.scrollUntilVisible(chip, 200,
                scrollable: find.byType(Scrollable).first);
            expect(
                find.descendant(of: chip, matching: find.text(value)),
                findsOneWidget,
                reason: '$key should read "$value"');
            expect(value.contains(RegExp(r'^[a-z0-9]+([-_][a-z0-9]+)+$')),
                isFalse,
                reason: '$key label looks like an id: $value');
          }
          for (final id in [...recall, ...discovery, ...topics]) {
            expect(find.text(id), findsNothing, reason: 'raw id $id shown');
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  // -------------------------------------------------------------------------
  group('O-3 Fraction Builder narration follows the current mission', () {
    Future<void> completeMission1(WidgetTester tester) async {
      await tester.tap(k('fractionSegment0'));
      await tester.pump();
      await tester.ensureVisible(find.text('Check'));
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(GuidedNarrationService.instance.current.value?.messageId,
          startsWith('labsFractionBuilderNarrationCompletion'));
    }

    testWidgets('Next replaces the previous completion message',
        (tester) async {
      useSize(tester, const Size(412, 915));
      await tester.pumpWidget(app(const FractionBuilderScreen()));
      await tester.pumpAndSettle();
      await completeMission1(tester);
      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Fill in 1 out of 4 equal parts.'), findsOneWidget);
      expect(GuidedNarrationService.instance.current.value?.messageId,
          'labsFractionBuilderNarrationIntro');
      expect(find.textContaining("That's it!"), findsNothing);
      expect(find.text(l10n.labsFractionBuilderNarrationIntro),
          findsOneWidget);
    });

    testWidgets('Try again replaces the previous result message',
        (tester) async {
      useSize(tester, const Size(412, 915));
      await tester.pumpWidget(app(const FractionBuilderScreen()));
      await tester.pumpAndSettle();
      await completeMission1(tester);
      await tester.ensureVisible(find.text('Try again'));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(GuidedNarrationService.instance.current.value?.messageId,
          'labsFractionBuilderNarrationIntro');
      expect(find.textContaining("That's it!"), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  group('O-4 Topic hub lab card uses learner-facing copy', () {
    Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
      await tester.pump();
      for (var i = 0; i < 600 && !done(); i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
      }
    }

    // One test for both scales: the resolver caches asset futures, and a
    // future created in a previous test's fake-async zone never completes.
    testWidgets('Algebra KS3 at 1.0x and 2.0x: Algebra Balance subtitle',
        (tester) async {
      useSize(tester, const Size(412, 915));
      await CurriculumService.instance.select('ks3');
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(
            const TopicLearningHubScreen(topicId: 'algebra'),
            textScale: scale));
        final card = k('topicHubActivity-interactiveLab-algebraBalance');
        // Wait for capabilities to resolve, then scroll the (lazy) list.
        final drill = k('topicHubActivity-topicDrill-');
        await pumpUntil(tester, () => drill.evaluate().isNotEmpty);
        await tester.scrollUntilVisible(card, 200,
            scrollable: find.byType(Scrollable).first);
        expect(card, findsOneWidget);
        expect(
            find.descendant(
                of: card,
                matching: find.text(l10n.labsAlgebraBalanceSubtitle)),
            findsOneWidget);
        expect(find.textContaining('algebraBalance'), findsNothing);
        expect(find.textContaining('is mapped to this topic'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });
  });

  // -------------------------------------------------------------------------
  group('O-5 Learning Analytics respects the cut-out inset', () {
    const inset = 38.0; // left display cut-out, logical px (Pixel 6a)

    Finder cardOf(String title) => find
        .ancestor(of: find.text(title), matching: find.byType(Container))
        .first;

    for (final (name, scale, dark) in [
      ('1.0x light', 1.0, false),
      ('2.0x light', 2.0, false),
      ('2.0x dark', 2.0, true),
    ]) {
      testWidgets('locked card, landscape 915x412 $name', (tester) async {
        await LocalPreferencesService.instance.setParentToolsEnabled(false);
        useSize(tester, const Size(915, 412));
        await tester.pumpWidget(app(const ParentTeacherToolsScreen(),
            textScale: scale, dark: dark, leftInset: inset));
        await tester.pumpAndSettle();
        final title = l10n.unlockParentTools;
        final body = '${l10n.enableParentTools} · ${l10n.settingsTitle}';
        final card = tester.getRect(cardOf(title));
        final t = tester.getRect(find.text(title));
        final b = tester.getRect(find.text(body));
        expect(card.left, closeTo(inset + 16, 0.5),
            reason: 'card clears the cut-out ($card)');
        // Oversized-card fix kept: height is content + 17 px insets.
        expect(card.height,
            lessThanOrEqualTo(17 + t.height + 6 + b.height + 17 + 1));
        expect(tester.takeException(), isNull);
        // Gating unchanged.
        expect(find.byType(TextField), findsNothing);
      });
    }

    testWidgets('unlocked state, landscape 915x412 2.0x', (tester) async {
      await LocalPreferencesService.instance.setParentToolsEnabled(true);
      useSize(tester, const Size(915, 412));
      await tester.pumpWidget(app(const ParentTeacherToolsScreen(),
          textScale: 2, leftInset: inset));
      await tester.pumpAndSettle();
      final card = tester.getRect(cardOf(l10n.parentPinStorageNotice));
      expect(card.left, greaterThanOrEqualTo(inset + 16 - 0.5));
      expect(tester.getRect(find.byType(TextField)).left,
          greaterThanOrEqualTo(inset + 16 - 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('portrait without insets is unchanged', (tester) async {
      await LocalPreferencesService.instance.setParentToolsEnabled(false);
      useSize(tester, const Size(412, 915));
      await tester.pumpWidget(app(const ParentTeacherToolsScreen()));
      await tester.pumpAndSettle();
      expect(tester.getRect(cardOf(l10n.unlockParentTools)).left,
          closeTo(16, 0.5));
    });
  });
}
