import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/widgets/shared/session_history_scope.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';
import 'package:unified_math_tutor/screens/family_studio/what_your_child_is_learning_screen.dart';
import 'package:unified_math_tutor/screens/settings/parent_cheat_sheet_screen.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';

const key = 'practice_session_history';
final service = SessionHistoryService.instance;

PracticeSessionResult record(String id, String? owner) => PracticeSessionResult(
      stage: 'KS3',
      sessionId: id,
      learnerScopeId: owner,
      completedAt: DateTime.utc(2026),
      questions: [
        SessionQuestionResult(
            question: id,
            options: const ['0', '1'],
            correctIndex: 0,
            selectedIndex: 0,
            topic: id)
      ],
    );

Future<void> restart() async {
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    LocalAccountService.instance.notifier.value = const AccountState.guest();
    SharedPreferences.setMockInitialValues({
      'onboarding_user_type': 'parent',
      'learner_profiles': jsonEncode([
        {'id': 'a', 'name': 'Same display name'},
        {'id': 'b', 'name': 'Same display name'},
      ]),
      'active_learner_id': 'a',
      key: jsonEncode([
        record('A only', 'learner:a').toJson(),
        record('B only', 'learner:b').toJson(),
        record('Unowned legacy', null).toJson(),
        record('Blank owner', '').toJson(),
        record('Unknown owner', 'future:unknown').toJson(),
      ]),
    });
    await restart();
  });

  test('cold restart and A/B switching read only exact owners, never names',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final before = prefs.getString(key);
    expect((await service.load()).single.sessionId, 'A only');
    await LearnerProfilesService.instance.setActiveLearner('b');
    expect((await service.load()).single.sessionId, 'B only');
    await restart();
    expect((await service.load()).single.sessionId, 'B only');
    await LearnerProfilesService.instance.setActiveLearner('a');
    expect((await service.load()).single.sessionId, 'A only');
    expect(prefs.getString(key), before);
  });

  test('unselected or invalid managed learner fails closed, not guest fallback',
      () async {
    LearnerProfilesService.instance.activeLearnerId.value = null;
    expect(await service.load(), isEmpty);
    LearnerProfilesService.instance.activeLearnerId.value = 'not-registered';
    expect(await service.load(), isEmpty);
  });

  test('guest sees only explicitly guest-owned records; legacy stays stored',
      () async {
    await OnboardingProfileService.instance.setUserType('student');
    expect(await service.load(), isEmpty);
    await service.add(record('Guest only', 'device-guest'));
    expect((await service.load()).single.sessionId, 'Guest only');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(key), contains('Unowned legacy'));
  });

  test(
      'local account uses only its persisted opaque scope and fails closed without it',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await OnboardingProfileService.instance.setUserType('student');
    LocalAccountService.instance.notifier.value = const AccountState.signedIn(
        displayName: 'Same display name', email: 'synthetic@example.invalid');
    expect(await service.load(), isEmpty);
    await prefs.setString(
        'continue_learning_local_account_scope_token', 'opaque');
    await service.add(record('Account only', 'account:opaque'));
    expect((await service.load()).single.sessionId, 'Account only');
    await prefs.setString(
        'continue_learning_local_account_scope_token', 'other');
    expect(await service.load(), isEmpty);
  });

  test('unknown malformed record withheld; read does not repair container',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode([
      {'learnerScopeId': 'learner:a', 'stage': 17},
      ...jsonDecode(prefs.getString(key)!) as List
    ]);
    await prefs.setString(key, raw);
    expect((await service.load()).single.sessionId, 'A only');
    expect(prefs.getString(key), raw);
    await prefs.setString(key, '{truncated');
    expect(await service.load(), isEmpty);
    await expectLater(
        service.add(record('new', 'learner:a')), throwsFormatException);
    expect(prefs.getString(key), '{truncated');
  });

  test(
      'invalid question indices and unsupported stages remain stored, never exposed',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final invalid = record('Bad answer', 'learner:a').toJson();
    (invalid['questions'] as List).single['selectedIndex'] = 99;
    final future = record('Future stage', 'learner:a').toJson()
      ..['stage'] = 'KS99';
    final raw = jsonEncode([invalid, future]);
    await prefs.setString(key, raw);
    expect(await service.load(), isEmpty);
    expect(prefs.getString(key), raw);
  });

  test('concurrent additions are idempotent and preserve every old record',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final old = jsonDecode(prefs.getString(key)!) as List;
    await Future.wait([
      service.add(record('same', 'learner:a')),
      service.add(record('same', 'learner:a')),
      service.add(record('same', 'learner:b')),
    ]);
    for (var i = 0; i < 22; i++) {
      await service.add(record('new-$i', 'learner:a'));
    }
    final stored = jsonDecode(prefs.getString(key)!) as List;
    expect(stored.length, old.length + 24);
    expect(stored.sublist(stored.length - old.length), old);
    expect((await service.load()).where((s) => s.sessionId == 'same'),
        hasLength(1));
    await LearnerProfilesService.instance.setActiveLearner('b');
    expect((await service.load()).map((s) => s.sessionId), ['same', 'B only']);
  });

  for (final screen in const [
    WhatYourChildIsLearningScreen(),
    ParentCheatSheetScreen()
  ]) {
    testWidgets(
        'real family/parent view scopes and never rewrites history: $screen',
        (t) async {
      final settings = LocalPreferencesService.instance;
      await settings.init();
      await settings.setParentToolsEnabled(true);
      await settings.setParentPin('1234');
      expect(settings.unlockParentTools('1234'), isTrue);
      final prefs = await SharedPreferences.getInstance();
      final original = prefs.getString(key);
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ));
      await t.pumpAndSettle();
      if (screen is ParentCheatSheetScreen) {
        await t.tap(find.text('KS3 session'));
        await t.pumpAndSettle();
      }
      expect(find.textContaining('A only'), findsWidgets);
      expect(find.textContaining('B only'), findsNothing);
      expect(find.textContaining('Unowned legacy'), findsNothing);
      await t.runAsync(
          () => LearnerProfilesService.instance.setActiveLearner('b'));
      await t.pumpAndSettle();
      expect(find.textContaining('A only'), findsNothing);
      if (screen is ParentCheatSheetScreen) {
        await t.tap(find.text('KS3 session'));
        await t.pumpAndSettle();
      }
      expect(find.textContaining('B only'), findsWidgets);
      expect(prefs.getString(key), original);
      expect(t.takeException(), isNull);
      settings.clearSessionAccess();
    });
  }

  testWidgets('switch discards cached view and an outstanding old-owner result',
      (t) async {
    final pending = Completer<List<PracticeSessionResult>>();
    var calls = 0;
    await t.pumpWidget(MaterialApp(home: SessionHistoryScope(builder: (_) {
      final future = calls++ == 0 ? pending.future : service.load();
      return FutureBuilder<List<PracticeSessionResult>>(
        future: future,
        builder: (_, s) =>
            Text(s.data?.map((r) => r.sessionId).join(',') ?? 'loading'),
      );
    })));
    await t
        .runAsync(() => LearnerProfilesService.instance.setActiveLearner('b'));
    await t.pumpAndSettle();
    pending.complete([record('A only', 'learner:a')]);
    await t.pumpAndSettle();
    expect(find.text('A only'), findsNothing);
    expect(find.text('B only'), findsOneWidget);
    await t
        .runAsync(() => LearnerProfilesService.instance.setActiveLearner('a'));
    await t.pumpAndSettle();
    expect(find.text('B only'), findsNothing);
    expect(find.text('A only'), findsOneWidget);
  });
}
