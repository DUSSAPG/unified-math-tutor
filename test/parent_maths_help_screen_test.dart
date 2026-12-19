import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_catalog.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_view.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'parent_intelligence_screen_test.dart' as host;

class TopicSource implements ParentProgressSource {
  @override
  Future<ParentProgressSnapshot> load(String id) async =>
      ParentProgressSnapshot(
        learnerId: id,
        answered: id == 'a' ? 1 : 0,
        correct: 0,
        topicStages: id == 'a'
            ? const {
                'algebra': ['KS3']
              }
            : const {},
      );
}

class DelayedSource implements ParentProgressSource {
  final requests = <String, List<Completer<ParentProgressSnapshot>>>{};
  @override
  Future<ParentProgressSnapshot> load(String id) {
    final c = Completer<ParentProgressSnapshot>();
    requests.putIfAbsent(id, () => []).add(c);
    return c.future;
  }
}

Future<void> reveal(WidgetTester t, Finder target) async {
  // Use actual scrolling/hit testing; lazy list extents can change after a
  // newly expanded help panel is laid out, especially at 200% landscape.
  final root = find.byType(ListView).first;
  final scroll =
      t.state<ScrollableState>(find.byType(Scrollable).first).position;
  scroll.jumpTo(0);
  await t.pump();
  for (var i = 0; i < 120; i++) {
    if (target.hitTestable().evaluate().isNotEmpty) {
      return;
    }
    await t.drag(root, const Offset(0, -120));
    await t.pump(const Duration(milliseconds: 50));
  }
  expect(target.hitTestable(), findsOneWidget,
      reason: 'Control must be reachable by ordinary scrolling');
}

Future<void> area(WidgetTester t, String name) async {
  final target = find.widgetWithText(OutlinedButton, name);
  await reveal(t, target);
  await t.tap(target);
  await t.pump(const Duration(milliseconds: 350));
}

Future<void> chooseTopic(WidgetTester t, String title) async {
  final field = find.byWidgetPredicate((w) =>
      w is DropdownButtonFormField<String> &&
      w.key.toString().contains('parentHelpTopic:'));
  await reveal(t, field);
  await t.tap(field);
  await t.pump(const Duration(milliseconds: 350));
  final item = find.text(title).last;
  await t.ensureVisible(item);
  await t.tap(item);
  await t.pump(const Duration(milliseconds: 350));
}

Future<void> chooseLearner(WidgetTester t, String name) async {
  final field = find.byWidgetPredicate((w) =>
      w is DropdownButtonFormField<String> &&
      !w.key.toString().contains('parentHelpTopic:'));
  await reveal(t, field);
  await t.tap(field);
  await t.pump(const Duration(milliseconds: 350));
  await t.tap(find.text(name).last);
  await t.pump(const Duration(milliseconds: 350));
}

Future<void> capture(WidgetTester t, String filename) async {
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('parentCapture')));
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/mi_parent05/screenshots/$filename.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  if (!BuildFlags.parentIntelligencePilot) {
    testWidgets('direct help construction is default-off, prod/uat safe',
        (t) async {
      await t.pumpWidget(MaterialApp(
          home: ParentMathsHelpView(initialId: parentMathsHelp.first.id)));
      expect(find.text('Maths Help'), findsNothing);
      expect(find.text('Worked Example'), findsNothing);
    });
    return;
  }
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final font in [
      ('DMSans', 'assets/fonts/DMSans-Variable.ttf'),
      ('DMSerifDisplay', 'assets/fonts/DMSerifDisplay-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf')
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'learner_profiles': jsonEncode([
        {'id': 'a', 'name': 'Ada synthetic'},
        {'id': 'b', 'name': 'Ben synthetic'}
      ]),
      'active_learner_id': 'a',
      // Future/check-feedback metadata is read-only; the help must never consume it.
      'continue_learning_checkpoint_v1_learner:a': jsonEncode({
        'schemaVersion': 1,
        'checkpointId': 'synthetic-cp',
        'learnerScopeId': 'learner:a',
        'activityType': 'practice_session',
        'contentVersion': 'ks3',
        'curriculumLevel': 'KS3',
        'topicId': 'algebra',
        'currentStep': 1,
        'totalSteps': 3,
        'startedAtUtc': '2026-01-01T00:00:00Z',
        'updatedAtUtc': '2026-01-01T00:00:00Z',
        'resumeCount': 2,
        'restorationPayload': {
          'questionIds': ['q1', 'q2', 'q3'],
          'selectedIndices': [0],
          'answerChecked': true
        }
      }),
    });
    final access = LocalPreferencesService.instance;
    await access.init();
    access.clearSessionAccess();
    await access.setParentToolsEnabled(true);
    await access.setParentPin('1234');
    access.unlockParentTools('1234');
    await OnboardingProfileService.instance.init();
    await OnboardingProfileService.instance.setUserType('parent');
    await LearnerProfilesService.instance.init();
    await LocalAccountService.instance.init();
  });
  testWidgets(
      'guide link uses selected owner only; switch resets help; prefs unchanged',
      (t) async {
    final prefs = await SharedPreferences.getInstance();
    final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
    await host.open(t, source: TopicSource());
    await chooseLearner(t, 'Ada synthetic');
    final link = find.byKey(const ValueKey('parentHelpLink:algebra'));
    await reveal(t, link);
    await t.tap(link);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('parentHelpTitle')), findsOneWidget);
    expect(t.widget<Text>(find.byKey(const Key('parentHelpTitle'))).data,
        'Introductory algebra');
    await chooseLearner(t, 'Ben synthetic');
    expect(find.byKey(const Key('parentHelpTitle')), findsNothing);
    expect(find.byKey(const ValueKey('parentHelpLink:algebra')), findsNothing);
    await area(t, 'Maths Help');
    expect(find.byKey(const Key('parentHelpTitle')), findsNothing);
    await chooseTopic(t, 'Fractions');
    // MI-PARENT-07: Back from an area returns to the workspace overview
    // first; Back from the overview leaves the workspace.
    await t.ensureVisible(find.byType(BackButton));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsNothing);
    expect(find.byKey(const Key('parentHelpTitle')), findsNothing);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
    expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, before);
  });
  testWidgets('stale A-B-A evidence cannot produce topic links', (t) async {
    final source = DelayedSource();
    await host.open(t, source: source);
    await chooseLearner(t, 'Ada synthetic');
    await chooseLearner(t, 'Ben synthetic');
    await chooseLearner(t, 'Ada synthetic');
    source.requests['a']!.first
        .complete(const ParentProgressSnapshot(learnerId: 'a', topicStages: {
      'algebra': ['KS3']
    }));
    source.requests['b']!.first
        .complete(const ParentProgressSnapshot(learnerId: 'b', topicStages: {
      'ratio_proportion': ['KS3']
    }));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Loading this learner'), findsOneWidget);
    expect(find.byKey(const ValueKey('parentHelpLink:algebra')), findsNothing);
    expect(find.byKey(const ValueKey('parentHelpLink:ratio_proportion')),
        findsNothing);
    source.requests['a']!.last
        .complete(const ParentProgressSnapshot(learnerId: 'a'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('parentHelpLink:algebra')), findsNothing);
  });
  testWidgets('PIN lock and Student role remove help; Close returns safely',
      (t) async {
    await host.open(t, source: TopicSource());
    await area(t, 'Maths Help');
    await chooseTopic(t, 'Percentages');
    await OnboardingProfileService.instance.setUserType('student');
    await t.pumpAndSettle();
    expect(find.text('Worked Example'), findsNothing);
    expect(find.textContaining('A Parent or Teacher role'), findsOneWidget);
    await OnboardingProfileService.instance.setUserType('parent');
    LocalPreferencesService.instance.clearSessionAccess();
    await t.pumpAndSettle();
    expect(find.byType(ParentMathsHelpView), findsNothing);
  });
  final targets = [
    ('phone', const Size(412, 915), 1.0, ThemeMode.light),
    ('phone200', const Size(412, 915), 2.0, ThemeMode.dark),
    ('landscape200', const Size(915, 412), 2.0, ThemeMode.light),
    ('small200', const Size(320, 640), 2.0, ThemeMode.dark)
  ];
  for (final target in targets) {
    for (final guide in parentMathsHelp) {
      testWidgets(
          '${guide.topicId} ${target.$1}: all sections readable, no progress writes',
          (t) async {
        t.view.physicalSize = target.$2;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final prefs = await SharedPreferences.getInstance();
        final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
        await host.open(t,
            source: TopicSource(), mode: target.$4, scale: target.$3);
        await area(t, 'Maths Help');
        await chooseTopic(t, guide.title);
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('parentHelpTitle')), findsOneWidget);
        expect(find.textContaining('Stage suitability pending review'),
            findsOneWidget);
        if (guide.requiresMathematicalReview) {
          expect(find.textContaining('still requires mathematical review'),
              findsOneWidget);
        }
        for (final title in [
          'Worked Example',
          'How to Explain It',
          'Questions to Ask',
          'Common Mistakes',
          'Try It Together',
          'Parent Refresher'
        ]) {
          final section = find.text(title);
          await reveal(t, section);
          await t.tap(section);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: title);
        }
        final answer = find.text('Answer: ${guide.example.answer}');
        await reveal(t, answer);
        expect(answer, findsOneWidget);
        await Scrollable.ensureVisible(t.element(answer), alignment: 0.5);
        await t.pumpAndSettle();
        if (guide.topicId == 'algebra' ||
            guide.topicId == 'geometry_measures') {
          await capture(t, '${guide.topicId}_${target.$1}');
        }
        expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, before);
        await t.tap(find.byTooltip('Close Parent Intelligence'));
        await t.pumpAndSettle();
        expect(find.text('Open developer workspace'), findsOneWidget);
      });
    }
  }
}
