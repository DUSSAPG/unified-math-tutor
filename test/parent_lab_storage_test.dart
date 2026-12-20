import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_lab_storage.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/main_parent_intelligence_lab.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LessonProgressService.instance.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });
  test('wrong native identity refuses before reading/writing ordinary data',
      () async {
    SharedPreferences.setMockInitialValues(
        {'real_profile': 'must remain untouched'});
    await expectLater(
        ParentLabStorage()
            .prepare(nativePackageName: 'com.quantumlab.mathtutor.gb'),
        throwsStateError);
    final p = await SharedPreferences.getInstance();
    expect(p.getKeys(), {'real_profile'});
  });
  test(
      'fresh dedicated storage seeds exactly the synthetic owners and existing records',
      () async {
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final p = await SharedPreferences.getInstance();
    expect(p.getString(parentLabMarker), 'v2.ready');
    expect(jsonDecode(p.getString('learner_profiles')!),
        parentLabAllProfiles.map((p) => p.toJson()).toList());
    expect(LocalPreferencesService.instance.parentAccessGranted, isFalse);
    expect(LocalPreferencesService.instance.hasParentPin, isFalse);
    final source = LocalParentProgressSource();
    final a = await source.load(parentLabProfiles.first.id);
    final b = await source.load(parentLabProfiles.last.id);
    expect([a.completedSessions, a.answered, a.correct], [2, 5, 3]);
    expect([b.completedSessions, b.answered, b.correct], [0, 1, 0]);
    expect(a.unfinished, isNull);
    expect(b.unfinished?.currentStep, 1);
    expect(b.unfinished?.totalSteps, 3);
  });
  test(
      'restart preserves PIN and all synthetic progress, never reseeds or grants access',
      () async {
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final access = LocalPreferencesService.instance;
    await access.setParentPin('1234');
    access.unlockParentTools('1234');
    final p = await SharedPreferences.getInstance();
    final before = {for (final k in p.getKeys()) k: p.get(k)};
    LessonProgressService.instance.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    expect({for (final k in p.getKeys()) k: p.get(k)}, before);
    expect(access.parentAccessGranted, isFalse);
    expect(access.verifyParentPin('1234'), isTrue);
  });
  for (final state in ['v1.preparing', 'v3.ready', 'corrupt']) {
    test('incomplete/future fixture $state fails without erasing stored state',
        () async {
      SharedPreferences.setMockInitialValues(
          {parentLabMarker: state, 'sentinel': 'preserve'});
      await expectLater(
          ParentLabStorage().prepare(nativePackageName: parentLabAppId),
          throwsStateError);
      final p = await SharedPreferences.getInstance();
      expect(p.getString('sentinel'), 'preserve');
      expect(p.getString(parentLabMarker), state);
    });
  }
  test('unknown namespace or changed roster is rejected without migration',
      () async {
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final p = await SharedPreferences.getInstance();
    await p.setString('practice_session_history', 'foreign history');
    await expectLater(
        ParentLabStorage().prepare(nativePackageName: parentLabAppId),
        throwsStateError);
    expect(p.getString('practice_session_history'), 'foreign history');
    await p.remove(
        'practice_session_history'); // Test fixture only, never application recovery.
    await p.setString('learner_profiles', '[]');
    await expectLater(
        ParentLabStorage().prepare(nativePackageName: parentLabAppId),
        throwsStateError);
    expect(p.getString('learner_profiles'), '[]');
  });
  if (!BuildFlags.parentAndroidLab) {
    testWidgets('entrypoint widget refuses normal builds without a lab flag',
        (t) async {
      await t.pumpWidget(const ParentIntelligenceLabApp());
      await t.pumpAndSettle();
      expect(find.textContaining('Lab unavailable'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });
  }
  if (BuildFlags.parentAndroidLab) {
    testWidgets('lab PIN flow opens preview and returns safely', (t) async {
      await t.runAsync(
          () => ParentLabStorage().prepare(nativePackageName: parentLabAppId));
      await t.pumpWidget(const ParentIntelligenceLabApp());
      await t.pumpAndSettle();
      expect(find.text('Synthetic profiles and disposable data only'),
          findsOneWidget);
      await t.enterText(find.byType(TextField), '1234');
      await t.ensureVisible(find.byKey(const Key('labPinAction')));
      await t.tap(find.byKey(const Key('labPinAction')));
      await t.pumpAndSettle();
      expect(find.textContaining('No profile is selected automatically'),
          findsOneWidget);
      await t.tap(find.byTooltip('Close Parent Intelligence'));
      await t.pumpAndSettle();
      t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await t.pump();
      expect(find.text('Synthetic profiles and disposable data only'),
          findsOneWidget);
    });
  }
  if (BuildFlags.parentAndroidLab) {
    testWidgets('legacy route is not registered in the isolated router',
        (t) async {
      await t.runAsync(
          () => ParentLabStorage().prepare(nativePackageName: parentLabAppId));
      await t.pumpWidget(const ParentIntelligenceLabApp());
      await t.pumpAndSettle();
      final context =
          t.element(find.text('Synthetic profiles and disposable data only'));
      GoRouter.of(context).go('/help/parent-teacher-tools/cheat-sheet');
      await t.pumpAndSettle();
      expect(find.text('Synthetic profiles and disposable data only'),
          findsOneWidget);
      expect(find.text('Parent Cheat Sheet'), findsNothing);
    });
    for (final size in [
      const Size(412, 915),
      const Size(915, 412),
      const Size(800, 1333),
      const Size(1333, 800)
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
            'lab PIN home ${size.width}x${size.height} text $scale scrolls',
            (t) async {
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = size;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          await t.runAsync(() =>
              ParentLabStorage().prepare(nativePackageName: parentLabAppId));
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await t.pumpWidget(const ParentIntelligenceLabApp());
          await t.pumpAndSettle();
          expect(
              MediaQuery.textScalerOf(t.element(
                      find.text('Synthetic profiles and disposable data only')))
                  .scale(10),
              10 * scale);
          await t.scrollUntilVisible(find.byKey(const Key('labPinAction')), 100,
              scrollable: find.byType(Scrollable).first);
          expect(t.takeException(), isNull);
          expect(find.byTooltip('Exit lab'), findsOneWidget);
        });
      }
    }
  }
}
