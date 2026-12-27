import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('legacy history stays stored but is withheld from both profile views',
      () async {
    SharedPreferences.setMockInitialValues({});
    await OnboardingProfileService.instance.init();
    await OnboardingProfileService.instance.setUserType('parent');
    await LearnerProfilesService.instance.init();
    await LearnerProfilesService.instance.addLearner('Synthetic A');
    await SessionHistoryService.instance.add(PracticeSessionResult(
        stage: 'KS3',
        completedAt: DateTime.utc(2026),
        questions: const [
          SessionQuestionResult(
              question: 'Synthetic A only',
              options: ['0', '1'],
              correctIndex: 0,
              selectedIndex: 0,
              topic: 'Algebra')
        ]));
    final b = await LearnerProfilesService.instance.addLearner('Synthetic B');
    await LearnerProfilesService.instance.setActiveLearner(b);
    final legacy = await SessionHistoryService.instance.load();
    expect(legacy, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('practice_session_history'),
        contains('Synthetic A only'));
    final scoped = await LocalParentProgressSource().load(b);
    expect(scoped.answered, 0);
    expect(scoped.completedSessions, 0);
  });
}
