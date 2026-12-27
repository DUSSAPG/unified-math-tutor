// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navTopics => 'Topics';

  @override
  String get navPractice => 'Practice';

  @override
  String get navProfile => 'Profile';

  @override
  String get navTutor => 'Tutor';

  @override
  String get navHelp => 'Help';

  @override
  String get topicsSearchHint => 'Search topics...';

  @override
  String get topicsFilterAll => 'All';

  @override
  String get topicsFilterPractice => 'Practice';

  @override
  String get topicsFilterRecommended => 'Recommended';

  @override
  String get topicsFilterOxfordTrack => 'Oxford Track';

  @override
  String get topicsFilterGcse => 'GCSE';

  @override
  String get topicsFilterMore => 'More';

  @override
  String get topicsSelectTrack => 'Select Track';

  @override
  String get topicsTrackStandard => 'Standard';

  @override
  String get topicsTrackStandardSub => 'Core curriculum for all Key Stages';

  @override
  String get topicsTrackGcseFoundation => 'GCSE Foundation';

  @override
  String get topicsTrackGcseFoundationSub => 'Foundation tier GCSE preparation';

  @override
  String get topicsTrackGcseHigher => 'GCSE Higher';

  @override
  String get topicsTrackGcseHigherSub => 'Higher tier GCSE preparation';

  @override
  String get topicsTrackOxford => 'Oxford Track';

  @override
  String get topicsTrackOxfordSub =>
      '11+ prep, stretch questions & competition math';

  @override
  String get topicsPremiumComingSoon => 'Premium feature';

  @override
  String get topicsPremiumLabel => 'PREMIUM';

  @override
  String get practiceChooseMode => 'Choose your practice mode';

  @override
  String get practiceModeLabel => 'MODE';

  @override
  String get practiceQuestionsLabel => 'QUESTIONS';

  @override
  String get practiceStartButton => 'Start Practice';

  @override
  String get practiceModeQuickStart => 'Quick Start';

  @override
  String get practiceModeQuickStartSub => 'Mixed review, 10 questions';

  @override
  String get practiceModeTopicDrill => 'Topic Drill';

  @override
  String get practiceModeTopicDrillSub => 'Choose a specific topic';

  @override
  String get practiceModeTimedChallenge => 'Timed Challenge';

  @override
  String get practiceModeTimedChallengeSub => 'Race against the clock';

  @override
  String get practiceModeExamSimulator => 'Exam Simulator';

  @override
  String get practiceModeExamSimulatorSub => 'GCSE-style mock test';

  @override
  String practiceModeExamSimulatorSubFor(String examLabel) {
    return '$examLabel-style mock test';
  }

  @override
  String get practiceExamSimulatorSelectPrompt => 'Select an exam to begin';

  @override
  String get practiceSelectExamLabel => 'SELECT EXAM';

  @override
  String get practiceExamSwissGymnasium => 'Swiss Gymnasium';

  @override
  String get practiceExamEntranceExamPrep => 'Entrance Exam Prep';

  @override
  String get entranceExamHubTitle => 'Entrance Exam Preparation';

  @override
  String get entranceExamHubIntro =>
      'Independent-school entrance exam practice, separate from GCSE Exam Simulator — built for the 11+ age group and marked by comparing your own working to a model answer, not typed multiple choice.';

  @override
  String get entranceExamDisclaimerHeading =>
      'Not affiliated with any school or exam board';

  @override
  String get entranceExamAgeBandLabel => 'Age band';

  @override
  String get entranceExamDurationLabel => 'Duration';

  @override
  String get entranceExamCalculatorLabel => 'Calculator';

  @override
  String get entranceExamCalculatorNone => 'Not allowed';

  @override
  String get entranceExamCalculatorAllowed => 'Allowed';

  @override
  String get entranceExamCalculatorAllowedNonScientific =>
      'Allowed (non-scientific)';

  @override
  String entranceExamDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get entranceExamModePracticeBySkillTitle => 'Practice by Skill';

  @override
  String get entranceExamModePracticeBySkillSub =>
      'Work through questions grouped by skill, with worked methods to compare against.';

  @override
  String get entranceExamModeReviewMethodsTitle => 'Review Methods';

  @override
  String get entranceExamModeReviewMethodsSub =>
      'Revisit every available question\'s full worked method — no timer, no marking.';

  @override
  String get entranceExamModeUntimedPaperTitle => 'Untimed Paper';

  @override
  String get entranceExamModeUntimedPaperSub =>
      'Sit the complete paper with no time limit.';

  @override
  String get entranceExamModeTimedMockTitle => 'Timed Mock';

  @override
  String get entranceExamModeTimedMockSub =>
      'Sit the complete paper under real exam timing.';

  @override
  String get entranceExamModeScholarshipChallengeTitle =>
      'Scholarship Challenge';

  @override
  String get entranceExamModeScholarshipChallengeSub =>
      'A stretch paper for scholarship-tier candidates.';

  @override
  String entranceExamModeLockedFullPaperReason(int declared, int authored) {
    return 'Unlocks once the full $declared-question paper is ready — $authored authored so far.';
  }

  @override
  String get entranceExamModeLockedScholarshipReason =>
      'This pack is Foundation tier — Scholarship Challenge needs a scholarship-tier pack.';

  @override
  String get entranceExamModeLockedBadge => 'Coming soon';

  @override
  String get entranceExamSkillPickerTitle => 'Choose a Skill';

  @override
  String entranceExamSkillQuestionCountLabel(int count) {
    return '$count questions available';
  }

  @override
  String get entranceExamSkillNumberFluency => 'Number Fluency';

  @override
  String get entranceExamSkillFractionsAndPercentages =>
      'Fractions & Percentages';

  @override
  String get entranceExamSkillRatioAndProportion => 'Ratio & Proportion';

  @override
  String get entranceExamSkillAlgebraicReasoning => 'Algebraic Reasoning';

  @override
  String get entranceExamSkillShapeAndSpace => 'Shape & Space';

  @override
  String get entranceExamSkillDataAndLogic => 'Data & Logic';

  @override
  String entranceExamQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get entranceExamRevealMethodButton => 'Reveal worked method';

  @override
  String get entranceExamMethodMarkPrompt =>
      'Compare this to your own working. Which best matches what you wrote?';

  @override
  String get entranceExamMethodMarkCorrect => 'Correct — full method shown';

  @override
  String get entranceExamMethodMarkSlip => 'Method right, one slip';

  @override
  String get entranceExamMethodMarkPartial => 'Partial reasoning';

  @override
  String get entranceExamMethodMarkUnsupported => 'Answer only, no method';

  @override
  String get entranceExamMethodMarkBlank => 'I didn\'t attempt this';

  @override
  String get entranceExamNextQuestionButton => 'Next question';

  @override
  String get entranceExamSessionCompleteTitle => 'Practice Complete';

  @override
  String entranceExamSessionEstimatedMarks(String marks, int total) {
    return 'Estimated marks: $marks / $total';
  }

  @override
  String get entranceExamSessionEstimatedMarksNote =>
      'An estimate from your own self-marking, not an official mark scheme — see the guidance under each question.';

  @override
  String get entranceExamReviewTitle => 'Review Methods';

  @override
  String get entranceExamNoHandwritingNote =>
      'This app never reads or grades your handwritten working — you compare it yourself against the worked method shown.';

  @override
  String get practiceExit => 'Exit';

  @override
  String practiceQuestionOf(int current) {
    return 'Question $current';
  }

  @override
  String get practiceMixedReview => 'Mixed Review';

  @override
  String get practiceExplanation => 'Explanation';

  @override
  String get practiceCheckAnswer => 'Check Answer';

  @override
  String get practiceNextQuestion => 'Next Question →';

  @override
  String get practiceFinishSession => 'Finish Session';

  @override
  String get tutorBotName => 'TutorBot';

  @override
  String get tutorBotSubtitle =>
      'Get hints, explanations and step-by-step support.';

  @override
  String tutorFreeTipsLeft(int count) {
    return 'Free tips left today: $count';
  }

  @override
  String get tutorChipExplain => 'Explain this';

  @override
  String get tutorChipHint => 'Give me a hint';

  @override
  String get tutorChipSteps => 'Show steps';

  @override
  String get tutorChipCheckMistake => 'Check my mistake';

  @override
  String get tutorInputHint => 'Ask TutorBot a question...';

  @override
  String get tutorNeedMoreHelp => 'Need more help?';

  @override
  String get tutorUnlockDeeper =>
      'Unlock deeper explanations with Tutor credits or a paid math pack.';

  @override
  String get tutorBuyCredits => 'Buy Tutor Credits';

  @override
  String get tutorViewPacks => 'View Packs';

  @override
  String get profileSettingsLabel => 'SETTINGS';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get profileAppearanceSub => 'Theme and visual settings';

  @override
  String get profileAccessibility => 'Accessibility';

  @override
  String get profileAccessibilitySub => 'Text size, contrast & animations';

  @override
  String get profileSubscription => 'Subscription';

  @override
  String get profileSubscriptionSub => 'Manage your plan';

  @override
  String get profileCurriculumSettings => 'Curriculum Settings';

  @override
  String get profileCurriculumSettingsSub => 'KS2 · School Support · ks2';

  @override
  String get profilePrivacyData => 'Privacy & Data';

  @override
  String get profilePrivacyDataSub =>
      'GDPR compliant · No ads · No third-party sharing';

  @override
  String get profileSignOut => 'Sign Out';

  @override
  String get profileSignOutSub => 'Clear session and return to welcome';

  @override
  String profileVersionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get profileCopyright => '© QuantumLab Intelligence';

  @override
  String get profileHeaderTitle => 'Profile';

  @override
  String get profileHeaderSubtitle => 'Settings & preferences';

  @override
  String get profilePreferredDisplayName => 'Preferred Display Name';

  @override
  String get profilePreferredDisplayNameNotSet => 'Not set';

  @override
  String get profileChangeDisplayName => 'Change Display Name';

  @override
  String get profileGreetingPreview => 'Greeting Preview';

  @override
  String get profileSwitchLearner => 'Switch Learner';

  @override
  String get profileDisplayNameDialogHint => 'e.g. Sam or a nickname';

  @override
  String get whoIsLearningTitle => 'Who\'s learning today?';

  @override
  String get whoIsLearningAddLearner => 'Add Learner';

  @override
  String get whoIsLearningAddLearnerHint => 'Learner\'s name';

  @override
  String homeLearningAsLabel(String name) {
    return 'Learning as: $name';
  }

  @override
  String get homeSwitchLearnerAction => 'Switch';

  @override
  String get helpHeaderTitle => 'Help & Support';

  @override
  String get helpHeaderSubtitle => 'Support, safety & app information';

  @override
  String get helpFaqTitle => 'Frequently Asked Questions';

  @override
  String get helpFaq1Q => 'How does the Key Stage selection work?';

  @override
  String get helpFaq1A =>
      'During onboarding you choose your Key Stage (KS2–KS5). This tailors topics, difficulty, and exam packs to your curriculum level. You can change it anytime in Curriculum Settings.';

  @override
  String get helpFaq2Q => 'Is my data secure?';

  @override
  String get helpFaq2A =>
      'Yes. We collect only what is needed to personalize your learning. No data is sold or shared with third parties. All data is deletable at any time.';

  @override
  String get helpFaq3Q => 'Can I add multiple children?';

  @override
  String get helpFaq3A =>
      'Derzeit unterstützt jede Installation ein Lernprofil. Learning Analytics und Fortschrittsberichte sind über Mehr oder Profil erreichbar.';

  @override
  String get helpFaq4Q => 'How do GCSE exam packs work?';

  @override
  String get helpFaq4A =>
      'Exam packs are curated sets of past-paper style questions grouped by topic and difficulty tier. Tap Practice → Exam Simulator to start a GCSE-style timed session.';

  @override
  String get helpContactTitle => 'Contact';

  @override
  String get helpContactIntro => 'For questions or issues, contact us:';

  @override
  String get helpContactEmail => 'support@mathtutor.app';

  @override
  String get helpPrivacyTitle => 'Privacy & Safety';

  @override
  String get helpPrivacyHeadline => 'Minimal data. No ads. GDPR compliant.';

  @override
  String get helpPrivacyBullet1 => 'We only collect necessary data';

  @override
  String get helpPrivacyBullet2 => 'No sharing with third parties';

  @override
  String get helpPrivacyBullet3 => 'Learning Analytics verfügbar';

  @override
  String get helpPrivacyBullet4 => 'Deletable at any time';

  @override
  String get helpTermsTitle => 'Terms of Use';

  @override
  String get helpTermsBody =>
      'Free for students and parents. By using Math Intelligence you agree to our terms of service. No payment is required for standard access.';

  @override
  String get helpParentalTitle => 'Learning Analytics';

  @override
  String get helpParentalHeadline =>
      'Fortschritt verstehen, Lernlücken erkennen und den nächsten Schritt unterstützen.';

  @override
  String get helpParentalBullet1 => 'Fortschrittsübersicht';

  @override
  String get helpParentalBullet2 => 'Themenbeherrschung';

  @override
  String get helpParentalBullet3 => 'Lerntrends';

  @override
  String get helpParentalBullet4 => 'Empfohlene Übungen';

  @override
  String get helpReportButton => 'Report a Problem';

  @override
  String get helpFooter =>
      'Minimale Daten. Keine Werbung. Learning Analytics verfügbar.';

  @override
  String get swissChooseLanguage => 'Switzerland • Choose language';

  @override
  String get tutorChipDeepExplanation => 'Deep Explanation';

  @override
  String get tutorChipStepByStep => 'Step-by-step';

  @override
  String get tutorChipMistakeAnalysis => 'Mistake Analysis';

  @override
  String get tutorCreditBadge => '1 credit';

  @override
  String tutorCreditBalance(int count) {
    return '$count credits';
  }

  @override
  String get tutorProLabel => 'Premium';

  @override
  String get tutorExhaustedTitle => 'Free tips used up';

  @override
  String get tutorExhaustedBody =>
      'You\'ve used all 3 free tips. Buy credits or upgrade to continue.';

  @override
  String get tutorCreditRequired => 'Requires 1 credit';

  @override
  String get tutorPracticeContextLabel => 'Practising';

  @override
  String get tutorContextHint => 'Hint';

  @override
  String get tutorContextExplain => 'Explanation';

  @override
  String homeGreetingMorningNamed(String name) {
    return 'Good morning, $name';
  }

  @override
  String get homeGreetingMorningDefault => 'Good morning';

  @override
  String homeGreetingAfternoonNamed(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String get homeGreetingAfternoonDefault => 'Good afternoon';

  @override
  String homeGreetingEveningNamed(String name) {
    return 'Good evening, $name';
  }

  @override
  String get homeGreetingEveningDefault => 'Good evening';

  @override
  String homeGreetingNightNamed(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get homeGreetingNightDefault => 'Welcome back';

  @override
  String get homeStreakGoalMessage => '· 10 minutes to hit your streak goal';

  @override
  String get homeSectionContinueLearning => 'Continue Learning';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeSectionProgress => 'Progress';

  @override
  String get homeStreakHeader => 'Streak';

  @override
  String get homeStreakFirstDay => 'First day of your streak';

  @override
  String get homeThisWeekHeader => 'This week';

  @override
  String get homeDaysActive => 'Days active';

  @override
  String get homeSectionAchievements => 'Achievements';

  @override
  String get homeAchievementStreakTitle => 'Weekly streak reached!';

  @override
  String get homeAchievementStreakSubtitle => '7 days of learning in a row';

  @override
  String get homeAchievementStreakLocked =>
      'Reach a 7-day streak to unlock this';

  @override
  String get homeSectionOxfordTrack => 'Oxford Track';

  @override
  String get homePremiumRequired => 'PREMIUM REQUIRED';

  @override
  String get homeOxfordTrackSubtitle =>
      '11+ prep, advanced challenges & competition math';

  @override
  String get homeSectionLearningPaths => 'Learning Paths';

  @override
  String get homeSectionExamPacks => 'Exam Packs';

  @override
  String get homeExamPacksSubtitle => 'Targeted exam preparation';

  @override
  String get homeViewExamPacks => 'View Exam Packs';

  @override
  String get homeStartPracticeSession => 'Start Practice Session';

  @override
  String get onboardingWelcomeTitle =>
      'Mathematisches Denken entwickeln.\nPotenzial entfalten.';

  @override
  String get onboardingWelcomeSubtitle =>
      'Personalisiertes Lernen. Messbarer Fortschritt.';

  @override
  String get onboardingWhoLabel => 'WHO IS USING THE APP?';

  @override
  String get onboardingStudentLabel => 'Ich bin Lernende oder Lernender';

  @override
  String get onboardingStudentSub =>
      'Übe Mathematik mit einem Lernweg, der auf dich ausgerichtet ist.';

  @override
  String get onboardingParentLabel => 'Ich unterstütze eine lernende Person';

  @override
  String get onboardingParentSub =>
      'Begleite jeden Schritt ihrer mathematischen Entwicklung.';

  @override
  String get onboardingTeacherLabel => 'Ich bin Lehrperson';

  @override
  String get onboardingTeacherSub =>
      'Verfolge den Fortschritt und weise deinen Lernenden Übungen zu.';

  @override
  String get onboardingSelectError => 'Please select an option';

  @override
  String get onboardingSignInPrompt => 'Already have an account?';

  @override
  String get onboardingSignIn => 'Sign In';

  @override
  String get onboardingGuestMode => 'Guest Mode';

  @override
  String get onboardingGuestModeSub => 'Try a limited practice session.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingFooter =>
      'Minimale Daten. Keine Werbung. Learning Analytics verfügbar.';

  @override
  String get onboardingAccessibilityTitle => 'Make it comfortable to read';

  @override
  String get onboardingAccessibilitySub =>
      'You can change these anytime in Settings.';

  @override
  String get onboardingStageTitle => 'Choose your level';

  @override
  String get onboardingStageSub =>
      'We\'ll tailor the content to the right level';

  @override
  String get onboardingStageTitleParent => 'Niveau der lernenden Person wählen';

  @override
  String get onboardingStageSubParent =>
      'Wir passen die Inhalte an das aktuelle Niveau an.';

  @override
  String get onboardingStageCount => '4';

  @override
  String get onboardingStage1Label => 'KS2 (Years 3–6)';

  @override
  String get onboardingStage1Sub => 'Primary school math';

  @override
  String get onboardingStage2Label => 'KS3 (Years 7–9)';

  @override
  String get onboardingStage2Sub => 'Secondary school math';

  @override
  String get onboardingStage3Label => 'KS4 GCSE (Years 10–11)';

  @override
  String get onboardingStage3Sub => 'GCSE math preparation';

  @override
  String get onboardingStage4Label => 'KS5 (Years 12–13)';

  @override
  String get onboardingStage4Sub => 'Advanced math';

  @override
  String get onboardingGoalTitle => 'What\'s the goal?';

  @override
  String get onboardingGoalSub => 'Choose the learning focus';

  @override
  String get onboardingGoalTitleParent => 'Wie möchtest du unterstützen?';

  @override
  String get onboardingGoalSubParent =>
      'Wähle den passenden Unterstützungsschwerpunkt.';

  @override
  String get onboardingGoal1Label => 'Build confidence';

  @override
  String get onboardingGoal1Sub =>
      'Steady, low-pressure practice at your own pace';

  @override
  String get onboardingGoal2Label => 'Improve school maths';

  @override
  String get onboardingGoal2Sub => 'Strengthen everyday classroom topics';

  @override
  String get onboardingGoal3Label => 'Prepare for exams';

  @override
  String get onboardingGoal3Sub => 'Targeted GCSE practice & timed sets';

  @override
  String get onboardingGoal4Label => 'Challenge myself';

  @override
  String get onboardingGoal4Sub => 'Stretch challenges and advanced problems';

  @override
  String get onboardingParentGoal1Label =>
      'Mathematisches Selbstvertrauen stärken';

  @override
  String get onboardingParentGoal1Sub =>
      'Ruhiges, regelmässiges Üben im eigenen Tempo unterstützen.';

  @override
  String get onboardingParentGoal2Label => 'Lernlücken erkennen';

  @override
  String get onboardingParentGoal2Sub =>
      'Themen finden, die zusätzliche Aufmerksamkeit brauchen.';

  @override
  String get onboardingParentGoal3Label => 'Fortschritt über Zeit verfolgen';

  @override
  String get onboardingParentGoal3Sub =>
      'Entwicklung und Regelmässigkeit anhand abgeschlossener Übungen sehen.';

  @override
  String get onboardingParentGoal4Label => 'Prüfungsvorbereitung unterstützen';

  @override
  String get onboardingParentGoal4Sub =>
      'Revision und Übung für kommende Prüfungen begleiten.';

  @override
  String get onboardingGoalTitleTeacher =>
      'Wie möchtest du Math Intelligence nutzen?';

  @override
  String get onboardingGoalSubTeacher => 'Wähle den Fokus für deine Klasse.';

  @override
  String get onboardingTeacherGoal1Label => 'Fortschritt der Klasse verfolgen';

  @override
  String get onboardingTeacherGoal1Sub =>
      'Sieh, wie sich deine Lernenden über die Zeit entwickeln.';

  @override
  String get onboardingTeacherGoal2Label => 'Übungen zuweisen';

  @override
  String get onboardingTeacherGoal2Sub =>
      'Lege gezielte Übungssets für deine Lernenden fest.';

  @override
  String get onboardingTeacherGoal3Label => 'Prüfungsvorbereitung';

  @override
  String get onboardingTeacherGoal3Sub =>
      'Unterstütze die Prüfungsvorbereitung mit gezielten Übungssets.';

  @override
  String get onboardingTeacherGoal4Label => 'Lehrplan erkunden';

  @override
  String get onboardingTeacherGoal4Sub =>
      'Durchstöbere Themen und Musterlösungen, bevor du sie zuweist.';

  @override
  String get onboardingProfileTitle => 'Speichere deinen Fortschritt';

  @override
  String get onboardingProfileSub =>
      'Optional – du kannst dies jederzeit später in deinem Profil ändern.';

  @override
  String get onboardingDisplayNameLabel => 'Wie sollen wir dich nennen?';

  @override
  String get onboardingDisplayNameSub =>
      'Ein Spitzname reicht – das ist nur für deine Begrüssung.';

  @override
  String get onboardingDisplayNameHint => 'z. B. Alex';

  @override
  String get onboardingLearnerNameLabel =>
      'Wie sollen wir deine lernende Person nennen?';

  @override
  String get onboardingLearnerNameSub => 'Personalisiert die Maths Journey.';

  @override
  String get onboardingLearnerNameHint => 'e.g. Alex';

  @override
  String get onboardingRelationshipLabel =>
      'Deine Beziehung zur lernenden Person';

  @override
  String get onboardingRelationshipParent => 'Elternteil';

  @override
  String get onboardingRelationshipGuardian => 'Erziehungsberechtigte/r';

  @override
  String get onboardingRelationshipGrandparent => 'Grosselternteil';

  @override
  String get onboardingRelationshipTutor => 'Tutor/in';

  @override
  String get onboardingRelationshipOther => 'Anderes Familienmitglied';

  @override
  String get onboardingParentEmailLabel =>
      'E-Mail der unterstützenden Person (optional)';

  @override
  String get onboardingParentEmailHint => 'name@example.com';

  @override
  String get onboardingParentEmailSub =>
      'Wird zur Kontoklarheit lokal auf diesem Gerät gespeichert.';

  @override
  String get onboardingPrivacyNote =>
      'Profildaten bleiben lokal. Für diese Version wird keine Cloud-Synchronisierung versprochen.';

  @override
  String get onboardingStartLearning => 'Start Learning';

  @override
  String get onboardingSkipEmail => 'Skip for now';

  @override
  String get appearanceLanguageTitle => 'Language';

  @override
  String get appearanceLanguageSub => 'App display language';

  @override
  String get upgradeTitle => 'Unlock Premium';

  @override
  String get upgradeBody => 'Unlock Premium features with a subscription.';

  @override
  String get upgradeViewPacks => 'View Exam Packs';

  @override
  String get upgradeMaybeLater => 'Maybe Later';

  @override
  String get termsTitle => 'Terms of Use';

  @override
  String get termsSub => 'Please read before using this app';

  @override
  String get tutorCreditComingSoon => 'Available in exam packs.';

  @override
  String get upgradeWhatsIncluded => 'What you\'ll get';

  @override
  String get upgradeBenefit1Title => 'Unlimited AI Tutor';

  @override
  String get upgradeBenefit1Sub =>
      'Ask unlimited questions, get step-by-step explanations, and receive personalized hints without credit limits.';

  @override
  String get upgradeBenefit2Title => 'Oxford-Style Track';

  @override
  String get upgradeBenefit2Sub =>
      'Access the structured Oxford curriculum track with curated problem sets and guided progression from KS3 to A-Level.';

  @override
  String get upgradeBenefit3Title => 'Learning Analytics';

  @override
  String get upgradeBenefit3Sub =>
      'Track your progress with detailed performance charts, weakness detection, and personalized study recommendations.';

  @override
  String get upgradeComingSoonLabel => 'Included in Premium';

  @override
  String get upgradeComingSoon1 => 'Monthly & annual subscription plans';

  @override
  String get upgradeComingSoon2 => 'Multi-profile family accounts';

  @override
  String get upgradeComingSoon3 =>
      'Daily streak reminders & push notifications';

  @override
  String get upgradeComingSoon4 => 'Achievements and milestone rewards';

  @override
  String get upgradeJoinEarlyAccess => 'Join Early Access';

  @override
  String get upgradeEarlyAccessSnackbar =>
      'Early access sign-up is coming soon. Stay tuned!';

  @override
  String get profileAboutLabel => 'About';

  @override
  String get profileReleaseNotes => 'Release Notes';

  @override
  String get tutorEmptyTitle => 'No messages yet';

  @override
  String get tutorEmptySubtitle =>
      'Ask a question about any topic and your AI tutor will help you step by step.';

  @override
  String get homeStreakDays => '5 Day Streak';

  @override
  String get homeAchievementUnlocked => 'Unlocked';

  @override
  String get homeBadgeLocked => 'Locked';

  @override
  String get homeWhatsNewTitle => 'What\'s New in v1.0';

  @override
  String get homeWhatsNewBody =>
      'AI Tutor, Oxford Track, and GCSE exam packs are now live.';

  @override
  String get homeDailyGoalTitle => 'Daily Goal';

  @override
  String get homeDailyGoalSubtitle => 'Solve 15 questions today';

  @override
  String homeDailyGoalProgress(int completed, int target) {
    return '$completed / $target completed';
  }

  @override
  String get tutorHowItWorksTitle => 'How Tutor Works';

  @override
  String get tutorHowItWorksStep1Title => 'Ask any question';

  @override
  String get tutorHowItWorksStep1Sub =>
      'Type a math question or tap a quick action above.';

  @override
  String get tutorHowItWorksStep2Title => 'Get a step-by-step answer';

  @override
  String get tutorHowItWorksStep2Sub =>
      'The AI breaks down the solution so you understand every step.';

  @override
  String get tutorHowItWorksStep3Title => 'Practice what you learn';

  @override
  String get tutorHowItWorksStep3Sub =>
      'Head to Practice to apply what you\'ve just learned.';

  @override
  String get practiceSummaryTitle => 'Session Complete';

  @override
  String practiceSummaryAccuracy(int percent) {
    return '$percent% accuracy';
  }

  @override
  String practiceSummaryCorrect(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get practiceSummaryEncouragement =>
      'Great work! Keep practising to improve your score.';

  @override
  String get practiceSummaryEncouragementLow =>
      'Not quite this time. Every question you try helps, so have another go.';

  @override
  String get practiceSummaryEncouragementFull =>
      'Great work! You got every question right.';

  @override
  String get practiceSummaryClose => 'Back to Practice';

  @override
  String get aliRecommendationTitle => 'Suggested next step';

  @override
  String aliRecommendationPractiseHeading(String topic) {
    return 'Practise $topic';
  }

  @override
  String aliRecommendationPractiseReason(
      int correct, int answered, String topic) {
    return 'You answered $correct of your last $answered $topic questions correctly.';
  }

  @override
  String get aliRecommendationRepeatedNote =>
      'Some of these mistakes happened in more than one session.';

  @override
  String aliRecommendationTryHeading(String topic) {
    return 'Try $topic next';
  }

  @override
  String aliRecommendationTryReason(String topic, String stage) {
    return 'You have not practised $topic at $stage yet, and practice questions are ready for it.';
  }

  @override
  String aliRecommendationStartAction(String topic) {
    return 'Start $topic practice';
  }

  @override
  String get aliRecommendationNeedMoreEvidence =>
      'Answer a few more questions on a topic and we will suggest what to practise next.';

  @override
  String get aliRecommendationOnTrack =>
      'Your recent answers are on track. Keep practising to build up more evidence.';

  @override
  String get aliRecommendationBasis =>
      'Based only on your recent practice answers in this app.';

  @override
  String get helpFeatureRequestButton => 'Request a Feature';

  @override
  String get helpFeatureRequestSnackbar =>
      'Feature requests coming soon — thanks for your interest!';

  @override
  String get helpReportSnackbar =>
      'Thanks for your report! We\'ll look into it soon.';

  @override
  String get mentalMathVaultTitle => 'Mental Math Vault';

  @override
  String get mentalMathVaultSubtitle => 'Learn powerful calculation shortcuts';

  @override
  String get homeFormulaLibraryTitle => 'Formula Library';

  @override
  String get homeFormulaLibrarySubtitle =>
      'Quick reference for key maths formulas';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get dailyBrainTeaser => 'Daily Brain Teaser';

  @override
  String get revealAnswer => 'Reveal Answer';

  @override
  String get captainNumberFuel => 'Captain Number Fuel';

  @override
  String get dailyMissionTitle => 'Captain Number needs fuel!';

  @override
  String get dailyMissionSubtitle =>
      'Solve 5 questions to power today\'s mission.';

  @override
  String get workedExample => 'Worked example';

  @override
  String get practiceExample => 'Practice example';

  @override
  String get loading => 'Loading...';

  @override
  String get practiceNoQuestions => 'No practice questions are available.';

  @override
  String get practiceTopicDrillEmpty =>
      'No questions found for this topic at this stage yet. Try a different topic or stage.';

  @override
  String get practiceUnavailableTitle =>
      'This practice area is not available yet.';

  @override
  String get practiceUnavailableAction => 'Choose a different topic';

  @override
  String get practiceEnglishContentNotice =>
      'Practice questions are currently only available in English.';

  @override
  String practiceTopicUnavailableForStage(
      String topic, String stage, String stages) {
    return '$topic isn\'t available for $stage yet — try $stages.';
  }

  @override
  String practiceTopicUnavailableEverywhere(String topic) {
    return '$topic isn\'t available for practice yet in any stage.';
  }

  @override
  String get topicHubSubtitle =>
      'See what you can genuinely do with this topic';

  @override
  String get topicHubStageLabel => 'Stage';

  @override
  String get topicHubSectionPractise => 'Practise';

  @override
  String get topicHubSectionLearn => 'Learn';

  @override
  String get topicHubSectionExplore => 'Explore';

  @override
  String topicHubNoActivities(String stage) {
    return 'No activities are available for this topic at $stage yet.';
  }

  @override
  String get ratioFoundationsHubCardTitle => 'Ratio scaling foundations';

  @override
  String get ratioFoundationsHubCardReason =>
      'Recognise equivalent ratios, then guided and independent practice scaling both parts consistently.';

  @override
  String get ratioFoundationsScreenTitle => 'Ratio Scaling Foundations';

  @override
  String get ratioFoundationsRungRecognise => 'Recognise';

  @override
  String get ratioFoundationsRungGuided => 'Guided practice';

  @override
  String get ratioFoundationsRungFluency => 'Fluency practice';

  @override
  String get ratioFoundationsShowHint => 'Show hint';

  @override
  String get ratioFoundationsHideHint => 'Hide hint';

  @override
  String get ratioFoundationsCorrect => 'Correct!';

  @override
  String get ratioFoundationsIncorrect => 'Not quite';

  @override
  String get ratioFoundationsContinue => 'Continue';

  @override
  String get ratioFoundationsNextItem => 'Next item';

  @override
  String ratioFoundationsFluencyProgress(int correct, int target) {
    return '$correct of $target fluency items correct so far';
  }

  @override
  String get ratioFoundationsCompletionTitle =>
      'Ratio scaling foundations completed.';

  @override
  String get ratioFoundationsCompletionBody =>
      'More Ratio learning is coming soon.';

  @override
  String get mascotGreeting => 'Ready to power up your maths?';

  @override
  String get mascotThinking => 'Take your time. Think it through!';

  @override
  String get mascotSuccess => 'Great calculation! Fuel added.';

  @override
  String get mascotEncouragement => 'Good try. The next one is yours!';

  @override
  String get mascotLevelUp => 'Mission powered! Captain Number is ready!';

  @override
  String get homeTopicFractionsTitle => 'Fractions & Percentages';

  @override
  String get homeTopicFractionsSubtitle => 'Basics & conversion';

  @override
  String get homeTopicAlgebraTitle => 'Algebra Basics';

  @override
  String get homeTopicAlgebraSubtitle => 'Equations & variables';

  @override
  String get homeTopicStatisticsTitle => 'Statistics & Probability';

  @override
  String get homeTopicStatisticsSubtitle => 'Data handling & chance';

  @override
  String get homeLearningFractionsTitle => 'Fractions';

  @override
  String get homeLearningFractionsSubtitle => 'Learn fractions and conversions';

  @override
  String get homeLearningStatisticsTitle => 'Statistics';

  @override
  String get homeLearningStatisticsSubtitle =>
      'Introduction to data and probability';

  @override
  String get topicsStandardSelected => 'Standard track selected.';

  @override
  String get topicsNoResults => 'No topics found';

  @override
  String get topicsClearFilters => 'Clear filters';

  @override
  String get examPacksCtaSubtitle =>
      'Unlock GCSE Foundation, GCSE Higher, Oxford Track and Tutor Credits.';

  @override
  String get examPacksIntro =>
      'Choose a pack to unlock focused practice and Tutor support.';

  @override
  String examPackSelected(String stage) {
    return '$stage selected';
  }

  @override
  String get examPackKs2Title => 'KS2 Maths';

  @override
  String get examPackKs3Title => 'KS3 Maths';

  @override
  String get examPackKs4Title => 'KS4 GCSE Maths';

  @override
  String get examPackKs5Title => 'KS5 Maths';

  @override
  String get examPackPrimarySubtitle => 'Primary school practice';

  @override
  String get examPackSecondarySubtitle => 'Secondary school practice';

  @override
  String get examPackGcseSubtitle => 'GCSE preparation';

  @override
  String get examPackAdvancedSubtitle => 'Advanced maths practice';

  @override
  String get examPackTutorCreditsTitle => 'Tutor Credits';

  @override
  String get examPackTutorCreditsSubtitle =>
      'Extra hints, explanations and step-by-step support';

  @override
  String get examPackIncluded => 'Included';

  @override
  String get examPackTopUp => 'Top-up';

  @override
  String homeStreakCount(int days) {
    return '$days day streak';
  }

  @override
  String homeMilestone(int days) {
    return '$days-day milestone';
  }

  @override
  String get homeRewardsOn => 'Rewards on';

  @override
  String get homeRewardsOff => 'Rewards off';

  @override
  String homeThemeToggleSemanticLabel(String mode) {
    return 'Theme: $mode. Change theme';
  }

  @override
  String get homeBadgeFirstSession => 'First session';

  @override
  String get homeBadgeTenQuestions => '10 questions';

  @override
  String get homeBadgeAlgebraStarter => 'Algebra starter';

  @override
  String get homeContinueKs2Topic => 'Fractions';

  @override
  String get homeContinueKs2Subtopic => 'Equivalent fractions';

  @override
  String get homeContinueKs3Topic => 'Algebra';

  @override
  String get homeContinueKs3Subtopic => 'Solving equations';

  @override
  String get homeContinueKs4Topic => 'GCSE Maths';

  @override
  String get homeContinueKs4Subtopic => 'Quadratics & functions';

  @override
  String get homeContinueKs5Topic => 'Pure Maths';

  @override
  String get homeContinueKs5Subtopic => 'Differentiation';

  @override
  String homeContinueSessionProgress(String stage, int answered, int total) {
    return '$stage practice in progress: $answered of $total questions answered';
  }

  @override
  String get homeContinueNoSession => 'No practice session in progress';

  @override
  String get quietStudyModeLabel => 'Quiet Study Mode';

  @override
  String get quietStudyModeTooltip =>
      'Inspired by Nyepi, a Balinese tradition of reflection, stillness and focus.';

  @override
  String nextUp(String topic) {
    return 'Next up: $topic';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsParentToolsRewards =>
      'Learning Analytics und Belohnungsanimationen';

  @override
  String get enableParentTools => 'Learning Analytics aktivieren';

  @override
  String get parentToolsLocalOnly => 'Lokale Learning Analytics erlauben';

  @override
  String get unlockParentTools => 'Learning Analytics entsperren';

  @override
  String get parentToolsPinPrompt =>
      'Lokale 4-stellige PIN für Learning Analytics erstellen oder eingeben.';

  @override
  String get parentTeacherTools => 'Learning Analytics';

  @override
  String get createParentPin => 'Create Parent PIN';

  @override
  String get parentPinStorageNotice =>
      'The 4-digit PIN is stored locally as a SHA-256 hash. No data leaves this device.';

  @override
  String get fourDigitPin => '4-digit PIN';

  @override
  String get openCheatSheet => 'Open Cheat Sheet';

  @override
  String get unlockWithPremium => 'Unlock with Premium';

  @override
  String get rewardsAnimations => 'Rewards animations';

  @override
  String get rewardsAnimationsSubtitle =>
      'Show celebrations after correct answers and milestones';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get rewardsLabel => 'Rewards';

  @override
  String get premiumFeature => 'Premium feature';

  @override
  String get includedInPremium => 'Included in Premium';

  @override
  String get availableInExamPacks => 'Available in exam packs';

  @override
  String get unlockWithSubscription => 'Unlock with subscription';

  @override
  String get enterParentPin => 'Enter Parent PIN';

  @override
  String get resetParentPin => 'Reset Parent PIN';

  @override
  String get currentPin => 'Current PIN';

  @override
  String get resetLabel => 'Reset';

  @override
  String get vaultLoadError => 'The vault could not be loaded.';

  @override
  String get pinMustBeFourDigits => 'Enter exactly 4 digits.';

  @override
  String get pinIncorrect => 'Incorrect PIN.';

  @override
  String get pinResetFailed => 'PIN reset failed.';

  @override
  String get navJourney => 'Journey';

  @override
  String get navMore => 'More';

  @override
  String get interactiveStudiosTitle => 'Interactive Studios';

  @override
  String get footballStudioDescription =>
      'Football Studio includes applied-learning activities in Coordinates, Ratio & Scale, Angles, Distance-Time-Speed, Area, and Algebra.';

  @override
  String get footballStudioChecking =>
      'Checking whether Football Studio is installed…';

  @override
  String get footballStudioInstalled =>
      'Football Studio is installed and ready to open.';

  @override
  String get footballStudioUnavailable =>
      'Football Studio is not installed on this device.';

  @override
  String get footballStudioInstallNeeded =>
      'Install Football Studio separately to open these activities.';

  @override
  String get footballStudioOpen => 'Open Football Studio';

  @override
  String get footballStudioOpening => 'Opening Football Studio…';

  @override
  String get footballStudioCheckFailed =>
      'Could not check whether Football Studio is installed.';

  @override
  String get footballStudioLaunchFailed =>
      'Football Studio is installed, but Android could not open it.';

  @override
  String get footballStudioTryAgain => 'Try opening again';

  @override
  String get footballStudioCheckAgain => 'Check again';

  @override
  String get footballStudioAndroidOnly =>
      'Football Studio is available as a separate Android app.';

  @override
  String get footballStudioProgressOwnership =>
      'Achievements and progress stay on this device in Football Studio for V1. Unified Math Tutor does not read or share them.';

  @override
  String get navHideAction => 'Hide navigation';

  @override
  String get navShowAction => 'Show navigation';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get journeyTitle => 'Your Journey';

  @override
  String get journeySubtitle =>
      'Streaks, achievements, and milestones in one place.';

  @override
  String get journeyTeaserSubtitle =>
      'See your streak, achievements, and milestones';

  @override
  String get practiceExitSessionTitle => 'Exit session?';

  @override
  String get practiceExitSessionBody =>
      'Your current progress may not be saved.';

  @override
  String get onboardingDiscardTitle => 'Discard your answers?';

  @override
  String get onboardingDiscardBody =>
      'Going back will clear what you\'ve entered on this step.';

  @override
  String get onboardingProductName => 'Math Intelligence';

  @override
  String get onboardingTechBadge => 'Powered by Adaptive Learning Intelligence';

  @override
  String get onboardingHeroStatement =>
      'Mathematisches Denken entwickeln.\nPotenzial entfalten.';

  @override
  String get onboardingSupportingStatement =>
      'Personalisiertes Lernen.\nMessbarer Fortschritt.';

  @override
  String get onboardingRoleClarification =>
      'Für Eltern, Erziehungsberechtigte, Lehrpersonen, Tutorinnen und Tutoren sowie Homeschooling-Familien.';

  @override
  String get onboardingCreateAccount => 'Konto erstellen';

  @override
  String get onboardingCreateAccountSub =>
      'Speichert Fortschritt, Maths-Journey-Daten und Erfolge auf diesem Gerät.';

  @override
  String get learningAnalyticsTitle => 'Learning Analytics';

  @override
  String get learningAnalyticsSummary =>
      'Fortschritt verstehen, Lernlücken erkennen und den nächsten Schritt unterstützen.';

  @override
  String get learningAnalyticsEmptyState =>
      'Schliesse eine Übungseinheit ab, um Learning Analytics aufzubauen.';

  @override
  String get exploreMathIntelligenceTitle => 'Explore Math Intelligence';

  @override
  String get exploreHeaderSubtitle =>
      'What Math Intelligence offers today, and what\'s coming next.';

  @override
  String get exploreAvailableTodaySection => 'AVAILABLE TODAY';

  @override
  String get exploreInAtelierSection => 'IN ATELIER';

  @override
  String get exploreInAtelierBadge => 'In Atelier';

  @override
  String get exploreInDevelopmentNote =>
      'This feature is currently in development.';

  @override
  String get exploreRoadmapTitle => 'Roadmap Philosophy';

  @override
  String get exploreRoadmapBody =>
      'Math Intelligence is designed to grow over time. Some capabilities are available today. Others are currently being developed and tested before release.';

  @override
  String get explorePersonalisedPracticeTitle => 'Personalised Practice';

  @override
  String get explorePersonalisedPracticeBody =>
      'Adaptive question sessions based on your selected level and learning goals.';

  @override
  String get exploreTopicLearningTitle => 'Topic Learning';

  @override
  String get exploreTopicLearningBody =>
      'Focus on individual mathematical topics.';

  @override
  String get exploreTimedChallengesTitle => 'Timed Challenges';

  @override
  String get exploreTimedChallengesBody => 'Develop speed and confidence.';

  @override
  String get exploreExamSimulatorTitle => 'Exam Simulator';

  @override
  String get exploreExamSimulatorBody =>
      'Practise using structured exam sessions.';

  @override
  String get exploreMathsJourneyTitle => 'My Maths Journey';

  @override
  String get exploreMathsJourneyBody =>
      'Track your learning journey over time.';

  @override
  String get exploreLearningAnalyticsBody =>
      'Monitor progress and identify growth opportunities.';

  @override
  String get exploreFormulaLibraryBody => 'Quick offline reference.';

  @override
  String get explorePhotoUploadTitle => 'Photo Question Upload';

  @override
  String get explorePhotoUploadBody =>
      'Upload worksheets, textbook pages or exam questions.';

  @override
  String get exploreMarkMyPaperTitle => 'Mark My Paper';

  @override
  String get exploreMarkMyPaperBody =>
      'Receive structured feedback on completed work.';

  @override
  String get exploreExaminerIntelligenceTitle => 'Examiner Intelligence';

  @override
  String get exploreExaminerIntelligenceBody =>
      'Learn how examiners award marks and identify common mistakes.';

  @override
  String get exploreAdaptiveStudyPlansTitle => 'Adaptive Study Plans';

  @override
  String get exploreAdaptiveStudyPlansBody =>
      'Personalised study recommendations based on your learning journey.';

  @override
  String get exploreTutorConversationsTitle => 'Tutor Conversations';

  @override
  String get exploreTutorConversationsBody =>
      'Natural-language mathematical coaching.';

  @override
  String get journeyCardTitleDefault => 'My Maths Journey';

  @override
  String journeyCardTitleNamed(String name) {
    return '$name\'s Maths Journey';
  }

  @override
  String get journeyCardCurrentFocusLabel => 'Current focus';

  @override
  String get journeyCardGettingStarted => 'Getting started';

  @override
  String get journeyCardCurrentStreakLabel => 'Current streak';

  @override
  String get journeyCardStartStreakToday => 'Start your streak today';

  @override
  String journeyCardStreakDays(int days) {
    return '$days-day streak';
  }

  @override
  String get journeyCardNextMilestoneLabel => 'Next milestone';

  @override
  String journeyCardDaysToMilestoneOne(int milestone) {
    return '1 day to your $milestone-day streak';
  }

  @override
  String journeyCardDaysToMilestoneMany(int days, int milestone) {
    return '$days days to your $milestone-day streak';
  }

  @override
  String get journeyCardAllMilestonesReached =>
      'You\'ve reached every streak milestone!';

  @override
  String get journeyCardGoalConfidence => 'You are building confidence';

  @override
  String get journeyCardGoalSchool => 'You are improving school maths';

  @override
  String get journeyCardGoalExams => 'You are preparing for exams';

  @override
  String get journeyCardGoalChallenge => 'You are tackling challenge problems';

  @override
  String get journeyCardGoalParentGaps => 'You are finding learning gaps';

  @override
  String get journeyCardGoalParentProgress =>
      'You are tracking progress over time';

  @override
  String get journeyCardGoalParentGcse => 'You are preparing for GCSE';

  @override
  String get journeyCardGoalTeacherMonitor =>
      'You are monitoring class progress';

  @override
  String get journeyCardGoalTeacherAssign => 'You are assigning practice';

  @override
  String get journeyCardGoalTeacherExplore =>
      'You are exploring the curriculum';

  @override
  String get mathStudioNavCardTitle => 'Math Studio';

  @override
  String get mathStudioNavCardSubtitle => 'Discover the maths you already use';

  @override
  String get mathStudioHubTitle => 'Math Studio';

  @override
  String get mathStudioHubTagline =>
      'Discover the mathematics you\'ve been using all your life.';

  @override
  String get mathStudioBuildConfidenceTitle => 'Build Confidence';

  @override
  String get mathStudioBuildConfidenceSubtitle =>
      'Gentle, untimed practice with worked explanations';

  @override
  String get mathStudioMentalMathsTitle => 'Mental Maths';

  @override
  String get mathStudioMentalMathsSubtitle =>
      'Daily number strategies, no pressure';

  @override
  String get mathStudioVisualMathsTitle => 'Visual Maths';

  @override
  String get mathStudioVisualMathsSubtitle =>
      'See maths through models you can move';

  @override
  String get mathStudioDiscoveryTitle => 'Discovery Library';

  @override
  String get mathStudioDiscoverySubtitle =>
      'Real-world maths, one card at a time';

  @override
  String get mathStudioMathMagicTitle => 'Math & Magic';

  @override
  String get mathStudioMathMagicSubtitle =>
      'Puzzles, patterns and playful mathematical surprises';

  @override
  String get mathStudioMathMagicBody =>
      'Recreational puzzles, number tricks and mathematical curiosities';

  @override
  String get mathStudioMathMagicNumberTricksLabel => 'Visual Number Tricks';

  @override
  String get mathStudioMathMagicNumberTricksSubtitle =>
      'Watch a number trick unfold, step by step';

  @override
  String get mathStudioMathMagicPatternsLabel => 'Patterns';

  @override
  String get mathStudioMathMagicPatternsSubtitle =>
      'Grow a dot pattern and discover the rule behind it';

  @override
  String get mathStudioMathMagicMagicSquaresLabel => 'Magic Squares';

  @override
  String get mathStudioMathMagicMagicSquaresSubtitle =>
      'Arrange numbers so every line adds up the same';

  @override
  String get mathStudioMathMagicParityLabel => 'Parity';

  @override
  String get mathStudioMathMagicParitySubtitle =>
      'Explore what happens when you add odd and even numbers';

  @override
  String get mathStudioSpatialIntelligenceTitle => 'Spatial Intelligence';

  @override
  String get mathStudioSpatialIntelligenceSubtitle =>
      'Build your sense of shape, space and movement';

  @override
  String get mathStudioSpatialIntelligenceBody =>
      'Cube nets, rotations, transformations and spatial puzzles';

  @override
  String get mathStudioInDevelopmentBadge => 'In development';

  @override
  String get mathStudioInDevelopmentNote =>
      'This area is still being built — check back soon for new content.';

  @override
  String get mathStudioSpatialCubeActivitiesLabel => 'Cube activities';

  @override
  String get mathStudioSpatialRotationsLabel => 'Rotations';

  @override
  String get mathStudioSpatialTransformationsLabel => 'Transformations';

  @override
  String get mathStudioSpatialPuzzlesLabel => 'Spatial puzzles';

  @override
  String get mathStudioSpatialCubeNetsLabel => 'Cube Nets';

  @override
  String get mathStudioSpatialCubeNetsSubtitle =>
      'Decide which nets fold into a closed cube';

  @override
  String get mathStudioSpatialRotationsSubtitle =>
      'Turn a shape around a fixed point and see what changes';

  @override
  String get mathStudioSpatialTransformationsSubtitle =>
      'Translate, reflect, rotate and enlarge on a coordinate grid';

  @override
  String get mathStudioSpatialPuzzlesSubtitle =>
      'Short puzzles about shape, space and 3D thinking';

  @override
  String get mathStudioFeaturedFormatsSectionLabel => 'Featured formats';

  @override
  String get mathStudioRelatedLabsSectionLabel => 'Related labs';

  @override
  String get mathStudioSpatialLabsEntrySubtitle =>
      'Try Flight Path Lab and other hands-on tools that build spatial reasoning';

  @override
  String get mathStudioDiscoveryEmptyCategory =>
      'More cards for this category are coming soon.';

  @override
  String get mathStudioCategoryEverydayLife => 'Everyday Life';

  @override
  String get mathStudioCategoryShopping => 'Shopping';

  @override
  String get mathStudioCategoryCooking => 'Cooking';

  @override
  String get mathStudioCategorySports => 'Sports';

  @override
  String get mathStudioCategoryAviation => 'Aviation';

  @override
  String get mathStudioCategoryTruckingLogistics => 'Trucking & Logistics';

  @override
  String get mathStudioCategoryHealthcare => 'Healthcare';

  @override
  String get mathStudioCategoryEngineeringConstruction =>
      'Engineering & Construction';

  @override
  String get mathStudioCategoryArtDesign => 'Art & Design';

  @override
  String get mathStudioCategoryGaming => 'Gaming';

  @override
  String get mathStudioCategoryBusinessFinance => 'Business & Finance';

  @override
  String get mathStudioCategoryArchitectureConstruction =>
      'Architecture & Construction';

  @override
  String get mathStudioCategoryEnvironmentClimate => 'Environment & Climate';

  @override
  String get mathStudioCategoryComputingCryptography =>
      'Computing & Cryptography';

  @override
  String get mathStudioCategoryAll => 'All';

  @override
  String get mathStudioDifficultyFoundation => 'Foundation';

  @override
  String get mathStudioDifficultyIntermediate => 'Intermediate';

  @override
  String get mathStudioDifficultyAdvanced => 'Advanced';

  @override
  String get mathStudioThinkLabel => 'Think it through';

  @override
  String get mathStudioRevealButton => 'Reveal the solution';

  @override
  String get mathStudioRevealedLabel => 'Worked solution';

  @override
  String get mathStudioWhereYoullUseThisLabel => 'Where you\'ll use this';

  @override
  String get mathStudioFollowUpLabel => 'Try one yourself';

  @override
  String get mathStudioFollowUpCheckButton => 'Check my answer';

  @override
  String get mathStudioFollowUpCorrect => 'Nice work — that\'s right.';

  @override
  String get mathStudioFollowUpTryAgain =>
      'Not quite — take another look at the steps above.';

  @override
  String get mathStudioFollowUpAnswerLabel => 'Answer';

  @override
  String get mathStudioExportButton => 'Print or share';

  @override
  String get mathStudioExportChallengeOnly => 'Challenge sheet';

  @override
  String get mathStudioExportSolutionOnly => 'Worked solution sheet';

  @override
  String get mathStudioExportCombined => 'Challenge + solution';

  @override
  String get mathStudioExportIncludeNameLabel =>
      'Include my name on this export';

  @override
  String get mathStudioExportShareAction => 'Share';

  @override
  String get captainMathCurious => 'There\'s a discovery here — take a look.';

  @override
  String get captainMathEncouraging => 'Nice thinking — keep going.';

  @override
  String get captainMathCalm => 'Notice how this connects to something else.';

  @override
  String get captainMathCelebrating => 'Well done!';

  @override
  String get mentalMathsCategoryNumberBonds => 'Number Bonds';

  @override
  String get mentalMathsCategoryDecomposition => 'Decomposition';

  @override
  String get mentalMathsCategoryCompensation => 'Compensation';

  @override
  String get mentalMathsCategoryEstimation => 'Estimation';

  @override
  String get mentalMathsCategoryMultiplicationStrategies =>
      'Multiplication Strategies';

  @override
  String get mentalMathsCategoryDivisionStrategies => 'Division Strategies';

  @override
  String get mentalMathsCategoryPercentages => 'Percentages';

  @override
  String get mentalMathsCategoryFractions => 'Fractions';

  @override
  String get mentalMathsCategoryPlaceValue => 'Place Value';

  @override
  String get mentalMathsCategoryPatternRecognition => 'Pattern Recognition';

  @override
  String get mentalMathsTodaysChallenge => 'Today\'s Challenge';

  @override
  String get mentalMathsUntimedNote => 'No timer — take the time you need.';

  @override
  String buildConfidenceProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get buildConfidenceContinueButton => 'Continue';

  @override
  String get buildConfidenceCompletionTitle => 'Nicely done';

  @override
  String get buildConfidenceCompletionBody =>
      'You worked through today\'s session at your own pace. Come back whenever you\'re ready for another.';

  @override
  String get buildConfidenceDoneButton => 'Done';

  @override
  String get visualMathsNumberLineTitle => 'Number Line';

  @override
  String get visualMathsNumberLineSubtitle =>
      'Drag the point to explore numbers on a line';

  @override
  String get visualMathsFractionBarsTitle => 'Fraction Bars';

  @override
  String get visualMathsFractionBarsSubtitle =>
      'Compare fractions as bars, side by side';

  @override
  String get visualMathsAbacusTitle => 'Animated Abacus';

  @override
  String get visualMathsAbacusSubtitle =>
      'See place value in action, bead by bead';

  @override
  String get visualMathsPlaceValueTitle => 'Place Value Explorer';

  @override
  String get visualMathsPlaceValueSubtitle =>
      'Break numbers apart by their place value';

  @override
  String get visualMathsInteractiveBadge => 'Interactive';

  @override
  String get visualMathsPreviewBadge => 'Preview';

  @override
  String get visualMathsComingSoonNote =>
      'Interactive version coming in a future release.';

  @override
  String get visualMathsTryAnotherExample => 'Try another example';

  @override
  String get numberLineExampleBasicWholeNumber =>
      'A whole number on a 0 to 10 line';

  @override
  String get numberLineExampleNegativeNumber =>
      'A negative number on a −10 to 10 line';

  @override
  String get numberLineExampleSimpleFraction => 'A fraction on a 0 to 1 line';

  @override
  String get numberLineExampleDecimal => 'A decimal on a 0 to 5 line';

  @override
  String get fractionBarsCaption1 => '1/2 is exactly half of the whole bar.';

  @override
  String get fractionBarsCaption2 =>
      '2/4 covers the same length as 1/2 — equivalent fractions.';

  @override
  String get fractionBarsCaption3 =>
      '3/4 is more than half, less than the whole.';

  @override
  String get fractionBarsCaption4 => '5/8 is just over half of the whole bar.';

  @override
  String get abacusCaption1 =>
      'One bead moved in the ones column represents 1.';

  @override
  String get abacusCaption2 =>
      'Ten ones regroup into a single bead in the tens column.';

  @override
  String get abacusCaption3 =>
      'A bead in the hundreds column is worth 100 ones.';

  @override
  String get placeValueCaption1 =>
      '3,742 breaks into 3 thousands, 7 hundreds, 4 tens, 2 ones.';

  @override
  String get placeValueCaption2 => '6.4 breaks into 6 ones and 4 tenths.';

  @override
  String get placeValueCaption3 =>
      '805 breaks into 8 hundreds, 0 tens, 5 ones — the 0 holds the tens place.';

  @override
  String get abacusColumnHundreds => 'Hundreds';

  @override
  String get abacusColumnTens => 'Tens';

  @override
  String get abacusColumnOnes => 'Ones';

  @override
  String get mathStudioRecallCardsTitle => 'Recall Cards';

  @override
  String get mathStudioRecallCardsSubtitle =>
      'Quick retrieval practice for the facts you need to keep';

  @override
  String get recallCardsHubTitle => 'Recall Cards';

  @override
  String get recallCardsHubSubtitle =>
      'Short, focused practice for formulas, vocabulary, symbols and the ideas behind them';

  @override
  String get recallCardsQuickReviewTitle => 'Five-Card Quick Review';

  @override
  String get recallCardsQuickReviewSubtitle =>
      'A short daily set, chosen for you';

  @override
  String get recallCardsReviewDueTitle => 'Review Due';

  @override
  String recallCardsReviewDueCount(int count) {
    return '$count due for review';
  }

  @override
  String get recallCardsReviewDueEmpty => 'Nothing due right now — nice work';

  @override
  String get recallCardsBrowseByTopicTitle => 'Browse by Topic';

  @override
  String get recallCardsBrowseByTypeTitle => 'Browse by Card Type';

  @override
  String get recallCardsTopicFilterGroupLabel => 'Topic';

  @override
  String get recallCardsTypeFilterGroupLabel => 'Card type';

  @override
  String get recallCardsMoreChipLabel => 'More';

  @override
  String get recallCardsMoreTopicsSheetTitle => 'More topics';

  @override
  String get recallCardsMoreTypesSheetTitle => 'More card types';

  @override
  String get recallCardsClearFiltersButton => 'Clear filters';

  @override
  String get recallCardsSearchTitle => 'Search';

  @override
  String get recallCardsSearchHint => 'Search formulas, terms and ideas';

  @override
  String get recallCardsBookmarksTitle => 'Bookmarks';

  @override
  String get recallCardsEmptyBookmarks =>
      'No bookmarks yet — tap the bookmark icon on any card to save it here';

  @override
  String get recallCardsNoResults => 'No cards found';

  @override
  String get recallCardsRevealButton => 'Reveal the answer';

  @override
  String get recallCardsRevealedLabel => 'Answer';

  @override
  String get recallCardsExplainLabel => 'Why this works';

  @override
  String get recallCardsCommonMistakeLabel => 'Common mistake';

  @override
  String get recallCardsConnectLabel => 'Where this is used';

  @override
  String get recallCardsRelatedDiscoveryLabel => 'Related Discovery Cards';

  @override
  String get recallCardsRelatedPracticeLabel => 'Related Practice';

  @override
  String get recallCardsRelatedLabsLabel => 'Related Interactive Labs';

  @override
  String get recallCardsLabComingSoon => 'Coming soon';

  @override
  String get recallCardsRememberedButton => 'I remembered this';

  @override
  String get recallCardsNotYetButton => 'Not yet';

  @override
  String get recallCardsAskMeTomorrowButton => 'Ask Me Tomorrow';

  @override
  String get recallCardsBookmarkAdd => 'Bookmark this card';

  @override
  String get recallCardsBookmarkRemove => 'Remove bookmark';

  @override
  String get recallCardsExportButton => 'Print or share';

  @override
  String get recallCardsExportFiveCardSheet => 'Recall sheet (questions only)';

  @override
  String get recallCardsExportAnswerSheet => 'Answer sheet';

  @override
  String get recallCardsSessionComplete => 'Session complete';

  @override
  String get recallCardsSessionCompleteSubtitle =>
      'Great work — come back tomorrow for more';

  @override
  String recallCardsCardOf(int current, int total) {
    return 'Card $current of $total';
  }

  @override
  String get recallCardsStateNew => 'New';

  @override
  String get recallCardsStateLearning => 'Learning';

  @override
  String get recallCardsStateReviewDue => 'Review due';

  @override
  String get recallCardsStateMastered => 'Mastered';

  @override
  String get recallCardsTypeFormula => 'Formula';

  @override
  String get recallCardsTypeMeaning => 'Meaning';

  @override
  String get recallCardsTypeSymbol => 'Symbol';

  @override
  String get recallCardsTypeVocabulary => 'Vocabulary';

  @override
  String get recallCardsTypeStrategy => 'Strategy';

  @override
  String get recallCardsTypeMisconception => 'Common Misconception';

  @override
  String get recallCardsTypeVisual => 'Visual';

  @override
  String get recallCardsTypeRealWorldConnection => 'Real-World Connection';

  @override
  String get recallCardsTopicNumber => 'Number';

  @override
  String get recallCardsTopicRatioAndProportion => 'Ratio & Proportion';

  @override
  String get recallCardsTopicAlgebra => 'Algebra';

  @override
  String get recallCardsTopicGeometryAndMeasures => 'Geometry & Measures';

  @override
  String get recallCardsTopicStatistics => 'Statistics';

  @override
  String get recallCardsTopicProbability => 'Probability';

  @override
  String get mathStudioInteractiveLabsTitle => 'Interactive Labs';

  @override
  String get mathStudioInteractiveLabsSubtitle =>
      'Hands-on maths you can touch, change and test';

  @override
  String get labsHubTitle => 'Interactive Labs';

  @override
  String get labsHubSubtitle =>
      'See a concept, touch it, change it, and test your prediction';

  @override
  String get labsResetButton => 'Reset';

  @override
  String get labsCheckButton => 'Check';

  @override
  String get labsNextChallengeButton => 'Next';

  @override
  String get labsFeedbackCorrect => 'Nice work — that\'s right.';

  @override
  String get labsFeedbackTryAgain => 'Not quite — have another go.';

  @override
  String get labsRelatedRecallCardsLabel => 'Related Recall Cards';

  @override
  String get labsFractionBuilderTitle => 'Fraction Builder';

  @override
  String get labsFractionBuilderSubtitle =>
      'Build a fraction by filling equal parts';

  @override
  String get labsFractionBuilderConcept =>
      'A fraction is a count of equal parts out of a whole. Tap segments to fill them and match the target fraction.';

  @override
  String get labsFractionBuilderWhereUsed =>
      'Sharing food fairly, reading recipes, and measuring ingredients all rely on fractions of a whole.';

  @override
  String labsFractionBuilderPrompt(int numerator, int denominator) {
    return 'Fill in $numerator out of $denominator segments.';
  }

  @override
  String labsFractionBuilderFilledCount(int filled, int denominator) {
    return '$filled of $denominator filled';
  }

  @override
  String get labsAlgebraBalanceTitle => 'Algebra Balance';

  @override
  String get labsAlgebraBalanceSubtitle =>
      'Keep both sides equal to solve for x';

  @override
  String get labsAlgebraBalanceConcept =>
      'An equation stays true only if you do the same thing to both sides. Simplify step by step until x stands alone.';

  @override
  String get labsAlgebraBalanceWhereUsed =>
      'Working backwards from a total to find an unknown amount uses exactly this balancing idea.';

  @override
  String labsAlgebraBalanceEquationLabel(String equation) {
    return 'Equation: $equation';
  }

  @override
  String get labsAlgebraBalanceStep1Button => 'Remove the constant';

  @override
  String get labsAlgebraBalanceStep2Button => 'Divide to isolate x';

  @override
  String labsAlgebraBalanceSolvedFeedback(int x) {
    return 'Solved! x = $x';
  }

  @override
  String get labsNumberLineExplorerTitle => 'Number Line Explorer';

  @override
  String get labsNumberLineExplorerSubtitle =>
      'Drag to match a value on the line';

  @override
  String get labsNumberLineExplorerConcept =>
      'A number\'s position on a number line matches its value — including negative numbers and decimals.';

  @override
  String get labsNumberLineExplorerWhereUsed =>
      'Reading thermometers, timelines and measuring scales all rely on position matching value.';

  @override
  String labsNumberLineExplorerPrompt(String target) {
    return 'Drag the point to $target.';
  }

  @override
  String get labsFlightPathLabTitle => 'Flight Path Lab';

  @override
  String get labsFlightPathLabSubtitle =>
      'Set a heading and speed to reach the target';

  @override
  String get labsFlightPathLabConcept =>
      'A heading (bearing) and speed, held for a fixed time, fix exactly where you end up — this combines bearings with speed, distance and time.';

  @override
  String get labsFlightPathLabWhereUsed =>
      'Pilots and sailors use bearing and speed together to navigate to a destination.';

  @override
  String labsFlightPathLabPrompt(int bearing, int distance) {
    return 'Target: bearing $bearing°, $distance km away. Flight time is fixed at 2 hours — choose a heading and speed to reach it.';
  }

  @override
  String get labsFlightPathLabRadarLabel =>
      'A radar view showing the target and, after a test flight, where the aircraft landed.';

  @override
  String labsFlightPathLabSpeedLabel(int speed) {
    return 'Speed: $speed km/h';
  }

  @override
  String get labsFlightPathLabTestButton => 'Test Flight';

  @override
  String get labsFlightPathLabResultSpotOn => 'Spot on!';

  @override
  String get labsFlightPathLabResultClose => 'Close — try a small adjustment.';

  @override
  String get labsFlightPathLabResultTryAgain =>
      'Try adjusting the heading or speed.';

  @override
  String labsFlightPathLabResultDistance(int distance) {
    return 'You landed $distance km from the target.';
  }

  @override
  String get labsDataDetectiveTitle => 'Data Detective';

  @override
  String get labsDataDetectiveSubtitle =>
      'See how one outlier changes an average';

  @override
  String get labsDataDetectiveConcept =>
      'The mean is pulled toward an outlier much more than the median is. Remove values and watch each average update live.';

  @override
  String get labsDataDetectiveWhereUsed =>
      'Reporting a \'typical\' salary, price or score fairly means knowing when the mean is misleading and the median is a better summary.';

  @override
  String get labsDataDetectiveAddValueButton => 'Add a typical value';

  @override
  String get labsDataDetectivePredictionPrompt =>
      'Which will change more once the outlier is removed?';

  @override
  String get labsDataDetectivePredictMeanButton => 'Mean';

  @override
  String get labsDataDetectivePredictMedianButton => 'Median';

  @override
  String get labsDataDetectiveRevealButton => 'Remove outlier & reveal';

  @override
  String get labsDataDetectiveCorrectPrediction => 'Correct prediction!';

  @override
  String get labsDataDetectiveIncorrectPrediction =>
      'Not quite — look at the shift below.';

  @override
  String labsDataDetectiveShiftSummary(String meanShift, String medianShift) {
    return 'Mean moved by $meanShift, median moved by $medianShift.';
  }

  @override
  String get labsDataDetectiveMeanLabel => 'Mean';

  @override
  String get labsDataDetectiveMedianLabel => 'Median';

  @override
  String get labsDataDetectiveRangeLabel => 'Range';

  @override
  String get labsSpatialCubeLabTitle => 'Spatial Cube Lab';

  @override
  String get labsSpatialCubeLabSubtitle =>
      'Rotate, fold and explore a labelled cube';

  @override
  String get labsSpatialCubeLabIntro =>
      'Drag the cube to turn it. Notice how faces stay in the same place relative to each other, no matter which way you turn.';

  @override
  String get labsSpatialCubeLabFreePlayCaption =>
      'Try it: drag the cube, or use the buttons below.';

  @override
  String get labsSpatialCubeWhichFaceOppositeTitle => 'Which Face Is Opposite?';

  @override
  String get labsSpatialCubeWhichFaceOppositeSubtitle =>
      'Predict the opposite face, then check by rotating';

  @override
  String get labsSpatialCubeRotateToMatchTitle => 'Rotate to Match';

  @override
  String get labsSpatialCubeRotateToMatchSubtitle =>
      'Turn your cube to match the target orientation';

  @override
  String get labsSpatialCubeHiddenFaceTitle => 'Hidden Face';

  @override
  String get labsSpatialCubeHiddenFaceSubtitle =>
      'Work out which label is on a face you can\'t see';

  @override
  String get labsSpatialCubeNetExplorerTitle => 'Cube Net Explorer';

  @override
  String get labsSpatialCubeNetExplorerSubtitle =>
      'Predict opposite faces on a flat net, then fold it';

  @override
  String get labsEarlyMathsPlaygroundTitle => 'Early Maths Playground';

  @override
  String get labsEarlyMathsPlaygroundSubtitle =>
      'Calm, playful counting, sharing and early-fraction activities for younger learners';

  @override
  String get earlyMathsPlaygroundIntro =>
      'A calm, untimed space for younger learners to practise counting, sharing and early fractions — no scores, no timers, no pressure.';

  @override
  String get feedTheHungryPandaTitle => 'Feed the Hungry Panda';

  @override
  String get feedTheHungryPandaSubtitle =>
      'Count out apples one at a time to feed Panda';

  @override
  String get abacusPlayModeGuided => 'Guided';

  @override
  String get abacusPlayModeFree => 'Free explore';

  @override
  String get abacusPlayFreeTitle => 'Free explore';

  @override
  String get abacusPlayFreeIntro =>
      'Slide beads across the bar to make any number up to 999. There is no goal here. Just explore.';

  @override
  String get abacusPlayHowTo =>
      'Tap a bead, or drag it across the bar, to count it. Tap a counted bead to send it back.';

  @override
  String get abacusPlayReset => 'Reset';

  @override
  String get abacusPlayBuildTitle => 'Build a number';

  @override
  String get abacusPlayBuildTask =>
      'Build 34. Slide 3 tens and 4 ones across the bar.';

  @override
  String get abacusPlayBuildDone => 'You built 34: 3 tens and 4 ones.';

  @override
  String get abacusPlayBreakTitle => 'Break a number apart';

  @override
  String get abacusPlayBreakTask =>
      'This is 47. Slide the 7 ones back so only the tens are left.';

  @override
  String get abacusPlayBreakDone => '47 breaks apart into 40 and 7.';

  @override
  String get abacusPlayExchangeTitle => 'Swap ten ones for one ten';

  @override
  String get abacusPlayExchangeTask =>
      'This is 29. Press +1 to add one more, and watch what happens to the ones.';

  @override
  String get abacusPlayExchangeDone =>
      '10 ones swapped for 1 ten, so 29 + 1 = 30.';

  @override
  String get abacusPlayNoteTenOnes => '10 ones swapped for 1 ten.';

  @override
  String get abacusPlayNoteTenTens => '10 tens swapped for 1 hundred.';

  @override
  String get abacusPlayNoteTenOnesAndTens =>
      '10 ones swapped for 1 ten, and 10 tens for 1 hundred.';

  @override
  String get abacusPlayNoteTenToOnes => '1 ten swapped for 10 ones.';

  @override
  String get abacusPlayNoteHundredToTens => '1 hundred swapped for 10 tens.';

  @override
  String get abacusPlayNoteHundredCascade =>
      '1 hundred swapped for 10 tens, and 1 ten for 10 ones.';

  @override
  String get abacusPlayParentNote =>
      'For grown-ups: each rod holds up to nine beads. The Number Board shows the same number in digits, and the two always match. Ten beads on one rod swap for one bead on the rod to its left. Ask your child to say what changed. This is a hands-on picture of place value, not a test.';

  @override
  String get abacusBoardTitle => 'Number Board';

  @override
  String get abacusBoardZero => '0: no beads counted yet';

  @override
  String get abacusBoardAddOne => 'Add 1';

  @override
  String get abacusBoardSubtractOne => 'Take away 1';

  @override
  String get abacusBoardAddTen => 'Add 10';

  @override
  String get abacusBoardSubtractTen => 'Take away 10';

  @override
  String get abacusSpokenZero => '0. No beads are counted yet.';

  @override
  String abacusPlayRodLabel(String name) {
    return '$name rod';
  }

  @override
  String abacusPlayRodValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beads counted',
      one: '1 bead counted',
      zero: 'No beads counted',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartHundreds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hundreds',
      one: '1 hundred',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartTens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tens',
      one: '1 ten',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartOnes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ones',
      one: '1 one',
    );
    return '$_temp0';
  }

  @override
  String abacusBoardEquationOne(int value, String a) {
    return '$value = $a';
  }

  @override
  String abacusBoardEquationTwo(int value, String a, String b) {
    return '$value = $a + $b';
  }

  @override
  String abacusBoardEquationThree(int value, String a, String b, String c) {
    return '$value = $a + $b + $c';
  }

  @override
  String abacusSpokenOne(int value, String a) {
    return '$value is $a';
  }

  @override
  String abacusSpokenTwo(int value, String a, String b) {
    return '$value is $a and $b';
  }

  @override
  String abacusSpokenThree(int value, String a, String b, String c) {
    return '$value is $a, $b and $c';
  }

  @override
  String feedPandaInstruction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apples',
      one: '1 apple',
    );
    return 'Feed Panda $_temp0.';
  }

  @override
  String feedPandaWellDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apples',
      one: '1 apple',
    );
    return 'Well done! Panda ate $_temp0.';
  }

  @override
  String get feedPandaHowManyLeft => 'How many apples are left?';

  @override
  String get feedPandaHasEnough => 'Panda has enough. Let\'s count together.';

  @override
  String get feedPandaReplayInstructionButton => 'Replay instruction';

  @override
  String get feedPandaNewRoundButton => 'New Round';

  @override
  String feedPandaFruitSemanticLabel(int position, int total) {
    return 'Apple $position of $total. Double tap to select.';
  }

  @override
  String get feedPandaSelectedSuffix => 'Selected.';

  @override
  String feedPandaPandaSemanticReady(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining more apples needed',
      one: '1 more apple needed',
    );
    return 'Feed Panda. $_temp0.';
  }

  @override
  String get feedPandaPandaSemanticFull => 'Panda has enough for this round.';

  @override
  String feedPandaAnswerChoiceSemanticLabel(int value) {
    return 'Answer $value.';
  }

  @override
  String get feedPandaTryAgainMessage => 'Not quite — let\'s try again!';

  @override
  String get feedPandaRoundCompleteMessage => 'You counted brilliantly!';

  @override
  String feedPandaBasketSemanticLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apples in the basket.',
      one: '1 apple in the basket.',
      zero: 'The basket is empty.',
    );
    return '$_temp0';
  }

  @override
  String feedPandaBowlSemanticLabel(int given, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target apples',
      one: '1 apple',
    );
    return 'Panda has $given of $_temp0.';
  }

  @override
  String get feedPandaDropZoneLabel => 'Give apples to Panda here';

  @override
  String get feedPandaTapPandaHint => 'Apple picked. Now tap Panda to give it.';

  @override
  String get labsSpatialCubeWhichFaceOppositeMission =>
      'Look at the cube, then decide which face is opposite the one asked about.';

  @override
  String labsSpatialCubeWhichFaceOppositeQuestion(String faceLabel) {
    return 'Which face is opposite $faceLabel?';
  }

  @override
  String get labsSpatialCubeWhichFaceOppositeHintButton => 'Hint';

  @override
  String get labsSpatialCubeWhichFaceOppositeHintText =>
      'Opposite faces never share an edge — front/back, top/bottom and left/right are always the three pairs.';

  @override
  String get labsSpatialCubeWhichFaceOppositeCorrect =>
      'Good thinking. You kept the face relationships in mind.';

  @override
  String get labsSpatialCubeWhichFaceOppositeIncorrect =>
      'Nearly there. Try looking at which faces share an edge.';

  @override
  String get labsSpatialCubeWhichFaceOppositeWhereUsed =>
      'Packing boxes, reading dice, and working with 3D nets all rely on knowing which faces of a cube are opposite each other.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatToDo =>
      'Rotate the cube if you like, then choose the face you think is opposite the one asked about.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatToNotice =>
      'Notice that opposite faces are never next to each other, however you turn the cube.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatItMeans =>
      'Every cube has exactly three pairs of opposite faces — front/back, top/bottom, left/right — and rotating the cube never changes which faces are paired.';

  @override
  String labsSpatialCubeWhichFaceOppositeReveal(
      String correctLabel, String askedLabel) {
    return '$correctLabel is opposite $askedLabel.';
  }

  @override
  String get labsSpatialCubeRotateToMatchMission =>
      'Rotate your cube until it matches the target orientation shown.';

  @override
  String get labsSpatialCubeRotateToMatchTargetLabel => 'Target orientation';

  @override
  String get labsSpatialCubeRotateToMatchYourCubeLabel => 'Your cube';

  @override
  String get labsSpatialCubeRotateToMatchTestButton => 'Test my rotation';

  @override
  String get labsSpatialCubeRotateToMatchCorrect =>
      'Well done — that\'s a close match.';

  @override
  String get labsSpatialCubeRotateToMatchIncorrect =>
      'Not quite yet. Compare which face is at the front and which is on top.';

  @override
  String get labsSpatialCubeRotateToMatchWhereUsed =>
      'Matching an object\'s orientation to a diagram is part of reading technical drawings and assembly instructions.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatToDo =>
      'Drag your cube so its faces line up with the target shown alongside it, then test your rotation.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatToNotice =>
      'Notice you don\'t need a pixel-perfect match — being close enough that the same faces are at the front and top counts.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatItMeans =>
      'An orientation is fully described by which face is at the front and which is on top — those two facts fix everything else.';

  @override
  String get labsSpatialCubeHiddenFaceMission =>
      'Look at the three visible faces, then work out what\'s on the hidden one.';

  @override
  String labsSpatialCubeHiddenFaceQuestion(String direction) {
    return 'Which label is on the face $direction?';
  }

  @override
  String get labsSpatialCubeHiddenFaceHintButton => 'Hint';

  @override
  String get labsSpatialCubeHiddenFaceHintText =>
      'Work out which faces you CAN see first — the hidden face is one of the three left over.';

  @override
  String get labsSpatialCubeHiddenFaceCorrect =>
      'Well done. You predicted the hidden face correctly.';

  @override
  String get labsSpatialCubeHiddenFaceIncorrect =>
      'Good attempt. Rotate the cube to check, then try the next one.';

  @override
  String get labsSpatialCubeHiddenFaceWhereUsed =>
      'Reading isometric diagrams and technical drawings means reasoning about faces you can\'t directly see.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatToDo =>
      'Look at the three faces you can see, then choose the label you think is on the hidden face named.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatToNotice =>
      'Notice only three faces are ever visible at once from this angle — the other three are always hidden.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatItMeans =>
      'A cube only ever shows three faces from one viewpoint, so working out a hidden face means reasoning about the whole cube, not just what\'s in view.';

  @override
  String get labsSpatialCubeNetExplorerMission =>
      'Look at the flat net, predict which faces will end up opposite each other, then fold it to check.';

  @override
  String get labsSpatialCubeNetExplorerPredictPrompt =>
      'Which two squares do you think will end up opposite each other?';

  @override
  String get labsSpatialCubeNetExplorerFoldButton => 'Fold';

  @override
  String get labsSpatialCubeNetExplorerUnfoldButton => 'Unfold';

  @override
  String get labsSpatialCubeNetExplorerNextNetButton => 'Next net';

  @override
  String get labsSpatialCubeNetExplorerStepBackButton => 'Back';

  @override
  String get labsSpatialCubeNetExplorerStepForwardButton => 'Next step';

  @override
  String get labsSpatialCubeNetExplorerWhereUsed =>
      'Packaging design and sheet-metal work both start from a flat net that folds into a finished 3D shape.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatToDo =>
      'Study the flat net, then press Fold to see whether it closes into a cube.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatToNotice =>
      'Notice that not every arrangement of six squares folds into a closed cube — some overlap or leave a gap.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatItMeans =>
      'A net is a 2D shape that folds along its edges into a 3D solid — the same square can end up on very different sides of the cube depending on the net\'s shape.';

  @override
  String get labsAircraftLandingLabTitle => 'Aircraft Landing Lab';

  @override
  String get labsAircraftLandingLabSubtitle =>
      'Fly the descent angle, distance and speed that bring a plane in safely';

  @override
  String get labsAircraftLandingLabIntro =>
      'Adjust the descent angle and speed, then press Test Approach to watch the aircraft fly the path and see where it touches down.';

  @override
  String get labsAircraftLandingLabFreePlayCaption =>
      'Try it: drag the sliders, then press Test Approach.';

  @override
  String get labsAircraftLandingFindTheTimeTitle => 'Find the Time';

  @override
  String get labsAircraftLandingFindTheTimeSubtitle =>
      'Work out how long the flight to the runway takes';

  @override
  String get labsAircraftLandingDescentLineTitle => 'Follow the Descent Line';

  @override
  String get labsAircraftLandingDescentLineSubtitle =>
      'Match your descent angle to a target glide line';

  @override
  String get labsAircraftLandingGlidePathTitle => 'Land on the Glide Path';

  @override
  String get labsAircraftLandingGlidePathSubtitle =>
      'Choose angle and speed to land safely on the runway';

  @override
  String get labsAircraftLandingVectorApproachTitle => 'Vector Approach';

  @override
  String get labsAircraftLandingVectorApproachSubtitle =>
      'Adjust horizontal and vertical speed to match a target approach';

  @override
  String labsAircraftLandingDescentAngleLabel(int degrees) {
    return 'Descent angle: $degrees°';
  }

  @override
  String labsAircraftLandingAirspeedLabel(int metresPerSecond) {
    return 'Airspeed: $metresPerSecond m/s';
  }

  @override
  String get labsAircraftLandingTestApproachButton => 'Test Approach';

  @override
  String labsAircraftLandingFindTheTimeDiagramLabel(
      int distanceM, int speedMps) {
    return 'An aircraft $distanceM metres from the runway, flying at $speedMps metres per second.';
  }

  @override
  String labsAircraftLandingFindTheTimeSpeedLabel(int speedMps) {
    return 'Speed: $speedMps m/s';
  }

  @override
  String get labsAircraftLandingFindTheTimeQuestion =>
      'How long will it take to reach the runway?';

  @override
  String get labsAircraftLandingFindTheTimeHintButton => 'Hint';

  @override
  String get labsAircraftLandingFindTheTimeHintText =>
      'Time = distance ÷ speed.';

  @override
  String get labsAircraftLandingFindTheTimeMission =>
      'Use the distance and speed shown to work out how long the flight to the runway will take.';

  @override
  String get labsAircraftLandingFindTheTimeWhereUsed =>
      'Pilots and air traffic controllers constantly estimate time-to-runway from speed and distance to sequence safe landings.';

  @override
  String get labsAircraftLandingFindTheTimeCorrect =>
      'Correct — you found the time to the runway.';

  @override
  String get labsAircraftLandingFindTheTimeIncorrect =>
      'Not quite. Try dividing the distance by the speed.';

  @override
  String labsAircraftLandingFindTheTimeReveal(int seconds) {
    return 'The correct time is $seconds seconds.';
  }

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatToDo =>
      'Read the distance and speed shown, then choose the matching time from the options.';

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatToNotice =>
      'Notice that a faster speed always means a shorter time for the same distance.';

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatItMeans =>
      'Time, distance and speed are always connected by time = distance ÷ speed — the same relationship used for any journey, not just flights.';

  @override
  String get labsAircraftLandingDescentLineTestButton => 'Test my line';

  @override
  String get labsAircraftLandingDescentLineMission =>
      'Adjust your descent angle until your line matches the dashed target line.';

  @override
  String get labsAircraftLandingDescentLineWhereUsed =>
      'Matching a required gradient comes up whenever a path, ramp or pipe has to follow a fixed slope.';

  @override
  String get labsAircraftLandingDescentLineCorrect =>
      'Well done — your line matches the target glide path.';

  @override
  String get labsAircraftLandingDescentLineIncorrect =>
      'Not yet. Compare how steep your line is against the dashed target.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatToDo =>
      'Move the descent-angle slider until your solid line sits on top of the dashed target line, then test it.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatToNotice =>
      'Notice that a steeper angle makes the line fall faster — a bigger negative gradient.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatItMeans =>
      'The descent angle is the line\'s gradient: altitude change divided by distance travelled, written as y = mx + c with a negative m.';

  @override
  String get labsAircraftLandingGlidePathSafe =>
      'Smooth landing — right on the runway.';

  @override
  String get labsAircraftLandingGlidePathTooSteep =>
      'Too steep — the aircraft touched down before the runway.';

  @override
  String get labsAircraftLandingGlidePathTooShallow =>
      'Too shallow — the aircraft was still airborne past the runway.';

  @override
  String get labsAircraftLandingGlidePathMission =>
      'Choose an angle and speed, then test your approach to land safely on the runway.';

  @override
  String get labsAircraftLandingGlidePathWhereUsed =>
      'Every real landing balances a safe descent angle against speed and distance to touch down in exactly the right place.';

  @override
  String labsAircraftLandingGlidePathTouchdownError(int metres) {
    return '$metres metres from the runway threshold.';
  }

  @override
  String get labsAircraftLandingGlidePathHelpWhatToDo =>
      'Adjust the angle and speed, then press Test Approach to see where the aircraft actually touches down.';

  @override
  String get labsAircraftLandingGlidePathHelpWhatToNotice =>
      'Notice how the touchdown point moves as you change the angle, even when the speed stays the same.';

  @override
  String get labsAircraftLandingGlidePathHelpWhatItMeans =>
      'tan(angle) = altitude ÷ distance — this exact ratio is what makes a descent land precisely on the runway instead of short or long.';

  @override
  String labsAircraftLandingVectorHorizontalLabel(int metresPerSecond) {
    return 'Horizontal speed: $metresPerSecond m/s';
  }

  @override
  String labsAircraftLandingVectorVerticalLabel(int metresPerSecond) {
    return 'Vertical speed: $metresPerSecond m/s';
  }

  @override
  String labsAircraftLandingVectorResultantLabel(int metresPerSecond) {
    return 'Combined (resultant) speed: $metresPerSecond m/s';
  }

  @override
  String get labsAircraftLandingVectorApproachMission =>
      'Adjust the horizontal and vertical speed components to match the target approach.';

  @override
  String get labsAircraftLandingVectorApproachWhereUsed =>
      'Combining a horizontal and vertical speed into one resultant vector is exactly how a real flight path, or any 2D motion, is described mathematically.';

  @override
  String get labsAircraftLandingVectorApproachCorrect =>
      'Correct — your components match the target approach.';

  @override
  String get labsAircraftLandingVectorApproachIncorrect =>
      'Not yet. Compare your horizontal and vertical speeds to the target.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatToDo =>
      'Adjust the horizontal and vertical speed sliders, then test your approach.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatToNotice =>
      'Notice how the resultant speed and the descent path both change as you adjust either component.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatItMeans =>
      'Any velocity can be split into a horizontal and a vertical component, and recombined using Pythagoras\' theorem to find the resultant speed.';

  @override
  String get labsTryAgainButton => 'Try again';

  @override
  String get labsHelpButton => 'Help';

  @override
  String get labsNarrationReplayButton => 'Replay';

  @override
  String get labsNarrationSectionLabel => 'CAPTAIN MATH NARRATION';

  @override
  String get labsNarrationOnOffLabel => 'Narration';

  @override
  String get labsNarrationTextOnlyLabel => 'Text only (no spoken audio)';

  @override
  String get labsNarrationSpeedLabel => 'Speed';

  @override
  String get labsNarrationSpeedSlower => 'Slower';

  @override
  String get labsNarrationSpeedNormal => 'Normal';

  @override
  String get labsNarrationSpeedFaster => 'Faster';

  @override
  String get labsHelpTitle => 'Help';

  @override
  String get labsHelpWhatToDo => 'What to do';

  @override
  String get labsHelpWhatToNotice => 'What to notice';

  @override
  String get labsHelpWhatItMeans => 'What the maths means';

  @override
  String get labsHelpWhereUsed => 'Where this is used';

  @override
  String get labsFirstUseTitle => 'Before you start';

  @override
  String get labsFirstUseGotItButton => 'Got it';

  @override
  String get labsGuidanceLevelLabel => 'Guidance level';

  @override
  String get labsGuidanceExplorer => 'Explorer';

  @override
  String get labsGuidanceBuilder => 'Builder';

  @override
  String get labsGuidanceNavigator => 'Navigator';

  @override
  String get labsDirectionAway => 'Away from you';

  @override
  String get labsDirectionRight => 'Right';

  @override
  String get labsDirectionToward => 'Toward you';

  @override
  String get labsDirectionLeft => 'Left';

  @override
  String get labsFlightPathLabMission =>
      'Point the plane toward the yellow target, then press Test Flight to see where it lands.';

  @override
  String labsFlightPathLabHeadingLabel(String direction, int degrees) {
    return 'Direction: $direction  •  Heading: $degrees°';
  }

  @override
  String labsFlightPathLabHeadingNavigatorLabel(String bearing) {
    return 'Heading: $bearing';
  }

  @override
  String get labsFlightPathLabHeadingHelper =>
      'Turn this to choose which way the plane points';

  @override
  String get labsFlightPathLabSpeedHelper =>
      'Choose how far the plane should travel';

  @override
  String labsFlightPathLabTargetExplanation(int distance, String bearing) {
    return 'The yellow marker is your target. It is $distance km away, on a bearing of $bearing.';
  }

  @override
  String get labsFlightPathLabPredictionPrompt =>
      'Before you test: will you land short, on target, or overshoot?';

  @override
  String get labsFlightPathLabPredictShort => 'Short';

  @override
  String get labsFlightPathLabPredictOnTarget => 'On target';

  @override
  String get labsFlightPathLabPredictOver => 'Overshoot';

  @override
  String get labsFlightPathLabHelpWhatToDo =>
      'Set the heading and speed, make a prediction if asked, then press Test Flight.';

  @override
  String get labsFlightPathLabHelpWhatToNotice =>
      'Notice how far from the target the plane lands, and which way you need to adjust.';

  @override
  String get labsFlightPathLabHelpWhatItMeans =>
      'A steady heading and speed, held for a fixed time, always lead to exactly one landing point — that\'s speed, distance and time combined with direction.';

  @override
  String get labsFlightPathLabFirstUseStep1 =>
      'Point the plane toward the yellow target.';

  @override
  String get labsFlightPathLabFirstUseStep2 =>
      'Choose how far the plane should travel.';

  @override
  String get labsFlightPathLabFirstUseStep3 =>
      'Press Test Flight to see where it lands.';

  @override
  String get labsDataDetectiveMission =>
      'Predict what happens to the mean and median, then remove the unusual value to find out.';

  @override
  String labsDataDetectiveOutlierExplanation(int outlier) {
    return 'One value, $outlier, stands out from the rest — it\'s much higher or lower than the others. That\'s called an outlier.';
  }

  @override
  String labsDataDetectiveBeforeAfter(String meanBefore, String meanAfter,
      String medianBefore, String medianAfter) {
    return 'Mean: $meanBefore → $meanAfter. Median: $medianBefore → $medianAfter.';
  }

  @override
  String get labsDataDetectiveHelpWhatToDo =>
      'Look at the values, predict whether the mean or median will change more, then remove the outlier to reveal the answer.';

  @override
  String get labsDataDetectiveHelpWhatToNotice =>
      'Notice how much the mean moves compared to the median once the outlier is gone.';

  @override
  String get labsDataDetectiveHelpWhatItMeans =>
      'The mean uses every value, so one extreme value can pull it a long way. The median only depends on the middle position, so it barely moves.';

  @override
  String get labsDataDetectiveFirstUseStep1 =>
      'Look at the list of values — one of them stands out.';

  @override
  String get labsDataDetectiveFirstUseStep2 =>
      'Predict which will change more: the mean or the median.';

  @override
  String get labsDataDetectiveFirstUseStep3 =>
      'Remove the outlier and reveal the answer.';

  @override
  String get labsAlgebraBalanceMission =>
      'Keep both sides balanced until x is on its own.';

  @override
  String labsAlgebraBalanceStep1RemoveButton(int value) {
    return 'Remove $value from both sides';
  }

  @override
  String labsAlgebraBalanceStep1AddButton(int value) {
    return 'Add $value to both sides';
  }

  @override
  String labsAlgebraBalanceStep2DivideButton(int value) {
    return 'Divide both sides by $value';
  }

  @override
  String get labsAlgebraBalanceHelpWhatToDo =>
      'Clear the number term first, then divide to leave x on its own.';

  @override
  String get labsAlgebraBalanceHelpWhatToNotice =>
      'Notice that both pans always change together, by the same amount — the equation never stops being true.';

  @override
  String get labsAlgebraBalanceHelpWhatItMeans =>
      'Doing the same operation to both sides of an equation keeps it balanced, which is how you can safely simplify down to just x.';

  @override
  String get labsAlgebraBalanceFirstUseStep1 =>
      'Look at the equation and the balance below it.';

  @override
  String get labsAlgebraBalanceFirstUseStep2 =>
      'Use the buttons to simplify both sides together.';

  @override
  String get labsAlgebraBalanceFirstUseStep3 =>
      'Keep going until x stands alone.';

  @override
  String labsFractionBuilderMission(int numerator, int denominator) {
    return 'Fill in $numerator out of $denominator equal parts.';
  }

  @override
  String get labsFractionBuilderTapGuidance =>
      'Tap a segment to fill it in, or tap again to empty it.';

  @override
  String labsFractionBuilderSymbolicResult(int numerator, int denominator) {
    return '$numerator/$denominator — $numerator equal part(s) filled out of $denominator.';
  }

  @override
  String get labsFractionBuilderHelpWhatToDo =>
      'Tap segments until the number filled matches the fraction, then press Check.';

  @override
  String get labsFractionBuilderHelpWhatToNotice =>
      'Notice that the denominator is the total number of equal parts, and the numerator is how many are filled.';

  @override
  String get labsFractionBuilderHelpWhatItMeans =>
      'A fraction counts equal parts of a whole — the same idea whether it\'s a bar, a pizza, or a measuring cup.';

  @override
  String get labsFractionBuilderFirstUseStep1 =>
      'Look at how many parts to fill in.';

  @override
  String get labsFractionBuilderFirstUseStep2 =>
      'Tap segments to fill them in.';

  @override
  String get labsFractionBuilderFirstUseStep3 =>
      'Press Check to see if you matched the fraction.';

  @override
  String labsNumberLineExplorerMission(String target) {
    return 'Move the point to $target.';
  }

  @override
  String labsNumberLineExplorerStartInstruction(String min) {
    return 'Start at $min and move the point to the target.';
  }

  @override
  String labsNumberLineExplorerMoveRight(String distance) {
    return 'Move $distance more to the right';
  }

  @override
  String labsNumberLineExplorerMoveLeft(String distance) {
    return 'Move $distance more to the left';
  }

  @override
  String get labsNumberLineExplorerIncreaseButton => 'Move right';

  @override
  String get labsNumberLineExplorerDecreaseButton => 'Move left';

  @override
  String get labsNumberLineExplorerHelpWhatToDo =>
      'Drag the point, or use the arrow buttons, to reach the target value, then press Check.';

  @override
  String get labsNumberLineExplorerHelpWhatToNotice =>
      'Notice how the point\'s position matches its value — further right is a bigger number, further left is smaller.';

  @override
  String get labsNumberLineExplorerHelpWhatItMeans =>
      'A number line shows every number in order, in both directions from zero, including negative numbers and decimals.';

  @override
  String get labsNumberLineExplorerFirstUseStep1 =>
      'See where the point starts.';

  @override
  String get labsNumberLineExplorerFirstUseStep2 =>
      'Drag the point, or use the arrow buttons, toward the target.';

  @override
  String get labsNumberLineExplorerFirstUseStep3 =>
      'Press Check to see if you reached it.';

  @override
  String labsMissionOf(int current, int total) {
    return 'Mission $current of $total';
  }

  @override
  String get labsDirectionUp => 'Up';

  @override
  String get labsDirectionUpRight => 'Up-right';

  @override
  String get labsDirectionDownRight => 'Down-right';

  @override
  String get labsDirectionDown => 'Down';

  @override
  String get labsDirectionDownLeft => 'Down-left';

  @override
  String get labsDirectionUpLeft => 'Up-left';

  @override
  String get labsCompassNorth => 'North';

  @override
  String get labsCompassNortheast => 'Northeast';

  @override
  String get labsCompassEast => 'East';

  @override
  String get labsCompassSoutheast => 'Southeast';

  @override
  String get labsCompassSouth => 'South';

  @override
  String get labsCompassSouthwest => 'Southwest';

  @override
  String get labsCompassWest => 'West';

  @override
  String get labsCompassNorthwest => 'Northwest';

  @override
  String labsFlightPathLabHeadingExplorerLabel(String direction, int degrees) {
    return 'Direction: $direction ($degrees°)';
  }

  @override
  String labsFlightPathLabHeadingCompassLabel(String compass, String bearing) {
    return '$compass • Heading: $bearing';
  }

  @override
  String get labsFlightPathLabTapTargetHint =>
      'Tip: tap the target to aim automatically';

  @override
  String get labsFlightPathLabDragCue => 'Drag the plane to turn it';

  @override
  String get labsFlightPathLabNarrationIntroExplorer =>
      'Point the plane at the yellow target, then press Test Flight to see where it lands.';

  @override
  String get labsFlightPathLabNarrationIntroBuilder =>
      'Set a heading and speed, predict where you\'ll land, then test your prediction.';

  @override
  String get labsFlightPathLabNarrationIntroNavigator =>
      'Choose a bearing and speed; the resulting displacement is bearing and speed-time combined into one vector.';

  @override
  String get labsFlightPathLabNarrationResultNearMissExplorer =>
      'So close! Try a slightly different speed or direction and test again.';

  @override
  String get labsFlightPathLabNarrationResultNearMissBuilder =>
      'You landed close to the target. Check whether you\'re slightly early or late, and adjust speed or heading a little.';

  @override
  String get labsFlightPathLabNarrationResultNearMissNavigator =>
      'The resultant displacement is close to the target vector but not exact — refine heading and/or speed and re-test.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarExplorer =>
      'Good direction! But the plane flew too far. Try a slower speed.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarBuilder =>
      'The heading is right, but you travelled further than the target distance. Keep the direction and lower the speed.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarNavigator =>
      'Bearing matches the target vector; the magnitude (speed × time) overshoots it — reduce speed to shorten the displacement.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortExplorer =>
      'Good direction! But the plane didn\'t fly far enough. Try a faster speed.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortBuilder =>
      'The heading is right, but you didn\'t travel far enough. Keep the direction and raise the speed.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortNavigator =>
      'Bearing matches the target vector; the magnitude falls short — increase speed to extend the displacement.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceExplorer =>
      'The distance is right, but the plane is pointing the wrong way. Turn it toward the yellow target.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceBuilder =>
      'You flew the right distance, but the wrong direction. Adjust the heading toward the target bearing and keep the speed.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceNavigator =>
      'The magnitude is correct but the bearing is off — rotate the heading toward the target bearing without changing speed.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceExplorer =>
      'The plane is pointing the wrong way and went the wrong distance. Aim at the target, then choose a speed.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceBuilder =>
      'Both the direction and the distance need adjusting. Re-aim toward the target bearing, then set a speed for the right distance.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceNavigator =>
      'Both bearing and magnitude are off the target vector — correct the heading first, then adjust speed for the required distance.';

  @override
  String get labsFlightPathLabNarrationCompletionExplorer =>
      'Excellent! You aimed the plane and picked the right speed to land exactly on target.';

  @override
  String get labsFlightPathLabNarrationCompletionBuilder =>
      'Excellent! Matching heading and speed to a target is exactly how real flight plans are built.';

  @override
  String get labsFlightPathLabNarrationCompletionNavigator =>
      'Exact match: the displacement vector (bearing and magnitude) equals the target vector — this is how flight planning and navigation calculations work in practice.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedExplorer =>
      'That\'s the same try as last time. Change the direction or speed before testing again.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedBuilder =>
      'You tested the exact same heading and speed again. Try changing one of them before the next test.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedNavigator =>
      'Heading and speed are unchanged from the previous attempt — vary at least one variable to gather new information.';

  @override
  String get labsFlightPathLabNarrationHintInactivityExplorer =>
      'Still there? Drag the plane or move the speed slider to keep going.';

  @override
  String get labsFlightPathLabNarrationHintInactivityBuilder =>
      'Take your time — drag the plane to aim it, or adjust the speed, whenever you\'re ready.';

  @override
  String get labsFlightPathLabNarrationHintInactivityNavigator =>
      'No input recorded recently — adjust heading or speed to continue refining the solution.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongExplorer =>
      'Not quite — look at whether you need to move left or right, then try again.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongBuilder =>
      'Compare your value to the target: move toward it by the difference, then check again.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongNavigator =>
      'The value differs from the target by more than one step — adjust by the required increment and retest.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseExplorer =>
      'So close! Just one small step away — try nudging it once more.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseBuilder =>
      'You\'re one step away from the target. Adjust by a single increment and check again.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseNavigator =>
      'The value is within one increment of the target — a single adjustment should resolve it.';

  @override
  String get labsNumberLineExplorerNarrationCompletionExplorer =>
      'Exactly right! You found the target\'s exact position on the line.';

  @override
  String get labsNumberLineExplorerNarrationCompletionBuilder =>
      'Exactly right! Matching a value to its position is how number lines represent size and order.';

  @override
  String get labsNumberLineExplorerNarrationCompletionNavigator =>
      'Exact match: the value\'s position on the line corresponds precisely to its numeric value, including sign and magnitude.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedExplorer =>
      'That\'s the same spot as last time — move it before checking again.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedBuilder =>
      'You checked the same value again. Move it by at least one step before the next check.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedNavigator =>
      'The value is unchanged from the previous check — adjust before retesting.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityExplorer =>
      'Still there? Drag the marker or use the +/- buttons.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityBuilder =>
      'Take your time — drag the marker or use the +/- buttons whenever you\'re ready.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityNavigator =>
      'No input recorded recently — adjust the value to continue.';

  @override
  String get labsFractionBuilderNarrationResultWrongExplorer =>
      'Not quite the right number of parts — count the filled segments and compare to the target.';

  @override
  String get labsFractionBuilderNarrationResultWrongBuilder =>
      'Compare the filled segments to the numerator, then add or remove one to match.';

  @override
  String get labsFractionBuilderNarrationResultWrongNavigator =>
      'The filled-segment count must equal the numerator exactly — adjust by the difference.';

  @override
  String get labsFractionBuilderNarrationCompletionExplorer =>
      'That\'s it! You filled exactly the right number of parts.';

  @override
  String get labsFractionBuilderNarrationCompletionBuilder =>
      'That\'s it! Counting filled parts against a numerator is exactly what a fraction represents.';

  @override
  String get labsFractionBuilderNarrationCompletionNavigator =>
      'Exact match: filled segments equal the numerator over the shown denominator, matching the fraction\'s defining ratio.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedExplorer =>
      'Same count as last time — change it before checking again.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedBuilder =>
      'You checked the same filled count again. Change it before the next check.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedNavigator =>
      'The filled count is unchanged from the previous check — adjust before retesting.';

  @override
  String get labsFractionBuilderNarrationHintInactivityExplorer =>
      'Still there? Tap a segment to fill or unfill it.';

  @override
  String get labsFractionBuilderNarrationHintInactivityBuilder =>
      'Take your time — tap segments to adjust the count whenever you\'re ready.';

  @override
  String get labsFractionBuilderNarrationHintInactivityNavigator =>
      'No input recorded recently — tap a segment to continue.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepExplorer =>
      'Remove the number first, then divide to find x.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepBuilder =>
      'First remove the constant from both sides, then divide both sides by the coefficient of x.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepNavigator =>
      'Apply the inverse additive operation first, then the inverse multiplicative operation, to isolate x.';

  @override
  String get labsAlgebraBalanceNarrationCompletionExplorer =>
      'Solved! You found the value of x.';

  @override
  String get labsAlgebraBalanceNarrationCompletionBuilder =>
      'Solved! Every equation of this form is solved by removing the constant, then dividing.';

  @override
  String get labsAlgebraBalanceNarrationCompletionNavigator =>
      'Solved: x is isolated by inverse operations applied to both sides, preserving equality throughout.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityExplorer =>
      'Still there? Try the first button to remove the number.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityBuilder =>
      'Take your time — remove the constant, then divide, whenever you\'re ready.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityNavigator =>
      'No input recorded recently — apply the next inverse operation to continue.';

  @override
  String get labsDataDetectiveNarrationResultWrongExplorer =>
      'Not quite — look at how much each average moved and pick again.';

  @override
  String get labsDataDetectiveNarrationResultWrongBuilder =>
      'Compare how much the mean and median each changed, then predict again based on which shifted more.';

  @override
  String get labsDataDetectiveNarrationResultWrongNavigator =>
      'Re-examine the computed shifts: predict again based on which statistic changed by the larger magnitude.';

  @override
  String get labsDataDetectiveNarrationCompletionExplorer =>
      'Correct! You spotted which average the outlier affects most.';

  @override
  String get labsDataDetectiveNarrationCompletionBuilder =>
      'Correct! Identifying which statistic an outlier distorts most is exactly this lab\'s key idea.';

  @override
  String get labsDataDetectiveNarrationCompletionNavigator =>
      'Correct: the statistic with the larger shift is more sensitive to the outlier, consistent with the mean\'s sensitivity to extreme values relative to the median.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedExplorer =>
      'Same guess as last time — try the other one.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedBuilder =>
      'You predicted the same statistic again. Consider the other option.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedNavigator =>
      'The same prediction was repeated — reconsider using the computed shift values.';

  @override
  String get labsDataDetectiveNarrationHintInactivityExplorer =>
      'Still there? Pick Mean or Median, then tap Reveal.';

  @override
  String get labsDataDetectiveNarrationHintInactivityBuilder =>
      'Take your time — pick a prediction and tap Reveal whenever you\'re ready.';

  @override
  String get labsDataDetectiveNarrationHintInactivityNavigator =>
      'No input recorded recently — choose a prediction to continue.';

  @override
  String get labsFractionBuilderNarrationIntro =>
      'Tap segments to fill the fraction, then check your answer.';

  @override
  String get labsNumberLineExplorerNarrationIntro =>
      'Move the marker to the target value, then check your answer.';

  @override
  String get labsAlgebraBalanceNarrationIntro =>
      'Use the balance operations to isolate x, one step at a time.';

  @override
  String get labsDataDetectiveNarrationIntro =>
      'Predict which average the outlier affects most, then reveal the answer.';

  @override
  String get allieLabel => 'Allie';

  @override
  String get familyMathsEntryTitle => 'Family Maths';

  @override
  String get familyMathsWelcomeTitle => 'Welcome';

  @override
  String get familyMathsWelcomeBody =>
      'Helping your child with maths doesn\'t require perfect knowledge. Small conversations. Simple games. Curiosity. Consistency. We\'ll help with the rest.';

  @override
  String get familyMathsAllieIntro =>
      'You don\'t need to remember every school method. Choose one topic. I\'ll suggest a five-minute activity that helps your child think mathematically.';

  @override
  String get familyMathsPhilosophyTagline =>
      'Parents don\'t need to become teachers.';

  @override
  String get familyMathsStartActivityButton => 'Start a Family Activity';

  @override
  String get familyMathsBrowseTopicsButton => 'Browse Topics';

  @override
  String get familyMathsLibraryTitle => 'Family Activities';

  @override
  String get familyMathsEmptyCategory =>
      'No activities yet for this topic. More are on the way.';

  @override
  String familyActivityAgeRange(int min, int max) {
    return 'Ages $min-$max';
  }

  @override
  String familyActivityTimeRange(int min, int max) {
    return '$min-$max min';
  }

  @override
  String get familyActivityMaterialsLabel => 'Materials Needed';

  @override
  String get familyActivityWhatYourChildLearnsLabel => 'What Your Child Learns';

  @override
  String get familyActivityLetsExploreLabel => 'Let\'s Explore';

  @override
  String get familyActivityQuestionsToAskLabel => 'Questions to Ask';

  @override
  String get familyActivityMisconceptionsLabel => 'Common Misconceptions';

  @override
  String get familyActivityTryTomorrowLabel => 'Try Tomorrow';

  @override
  String get familyActivityStudioConnectionLabel => 'Studio Connection';

  @override
  String get familyMathsCategoryNumberSense => 'Number Sense';

  @override
  String get familyMathsCategoryAddition => 'Addition';

  @override
  String get familyMathsCategorySubtraction => 'Subtraction';

  @override
  String get familyMathsCategoryMultiplication => 'Multiplication';

  @override
  String get familyMathsCategoryDivision => 'Division';

  @override
  String get familyMathsCategoryFractions => 'Fractions';

  @override
  String get familyMathsCategoryDecimals => 'Decimals';

  @override
  String get familyMathsCategoryRatio => 'Ratio';

  @override
  String get familyMathsCategoryPercentages => 'Percentages';

  @override
  String get familyMathsCategoryGeometry => 'Geometry';

  @override
  String get familyMathsCategoryMeasurement => 'Measurement';

  @override
  String get familyMathsCategoryAlgebra => 'Algebra';

  @override
  String get familyMathsCategoryPatterns => 'Patterns';

  @override
  String get familyMathsCategoryLogic => 'Logic';

  @override
  String get familyMathsCategorySpatialReasoning => 'Spatial Reasoning';

  @override
  String get familyMathsReassurance1 =>
      'You do not need to know the answer immediately.';

  @override
  String get familyMathsReassurance2 =>
      'Ask your child to explain what they notice.';

  @override
  String get familyMathsReassurance3 =>
      'A wrong answer can start a useful conversation.';

  @override
  String get familyMathsReassurance4 => 'Five focused minutes is enough.';

  @override
  String get familyMathsReassurance5 => 'Let your child choose the objects.';

  @override
  String get familyMathsReassurance6 =>
      'Try a different representation if the first one does not help.';

  @override
  String get onboardingFamilyRoleDetailTitle => 'Tell us about your family';

  @override
  String get onboardingFamilyRoleDetailSub =>
      'A couple of quick questions so we can help the right way.';

  @override
  String get onboardingFamilyLearnerNamesLabel => 'Learner name(s)';

  @override
  String get onboardingFamilyLearnerNamesSub =>
      'Add at least one — you can add more later.';

  @override
  String get onboardingFamilyAddAnotherLearner => 'Add another learner';

  @override
  String get onboardingFamilyLearnerContextTitle =>
      'What stage is your child at?';

  @override
  String get onboardingFamilyLearnerContextSub =>
      'This helps us suggest the right activities and topics.';

  @override
  String get onboardingFamilyGoalTitle => 'What brings you here?';

  @override
  String get onboardingFamilyGoalSub =>
      'Choose what matters most right now — you can change this later.';

  @override
  String get onboardingFamilyGoalHomework => 'Help with homework';

  @override
  String get onboardingFamilyGoalUnderstandMethods =>
      'Understand modern methods';

  @override
  String get onboardingFamilyGoalBuildConfidence => 'Build confidence';

  @override
  String get onboardingFamilyGoalPractiseTogether => 'Practise together';

  @override
  String get onboardingFamilyGoalPrepareExam => 'Prepare for an exam';

  @override
  String get onboardingFamilyGoalMonitorProgress => 'Monitor progress';

  @override
  String get onboardingFamilyGoalSupportStruggling =>
      'Support a learner who finds maths difficult';

  @override
  String get onboardingFamilyActivityLengthLabel => 'Preferred activity length';

  @override
  String get onboardingFamilyActivityLengthShort => '~10 minutes';

  @override
  String get onboardingFamilyActivityLengthMedium => '~20 minutes';

  @override
  String get onboardingFamilyActivityLengthLong => '~30 minutes';

  @override
  String get onboardingFamilyPreferencesTitle => 'Almost done';

  @override
  String get onboardingFamilyPreferencesSub =>
      'A couple of optional extras, then you\'re in.';

  @override
  String get onboardingFamilyAllieIntro =>
      'You do not need to explain everything immediately.';

  @override
  String get onboardingFamilyNotificationsLabel => 'Gentle reminders';

  @override
  String get onboardingFamilyNotificationsSub =>
      'Optional — occasional nudges about your family activity.';

  @override
  String get onboardingFamilyPinLabel => 'Set a Parent PIN (optional)';

  @override
  String get onboardingFamilyPinSub =>
      'Protects Family Maths and parent content on a shared device. You can set this later in Settings instead.';

  @override
  String get onboardingFamilyFinishButton => 'Go to Family Studio';

  @override
  String get recallTopicNumber => 'Number';

  @override
  String get recallTopicRatioAndProportion => 'Ratio and Proportion';

  @override
  String get recallTopicAlgebra => 'Algebra';

  @override
  String get recallTopicGeometryAndMeasures => 'Geometry and Measures';

  @override
  String get recallTopicStatistics => 'Statistics';

  @override
  String get recallTopicProbability => 'Probability';

  @override
  String get familyStudioHubTitle => 'Family Studio';

  @override
  String get familyStudioHubOpeningPromise =>
      'Parents do not need to become teachers.';

  @override
  String get familyStudioHubSupportingCopy =>
      'Choose a topic, a short activity or a homework goal. Math Intelligence will help you begin.';

  @override
  String get familyStudioHubAllieMessage =>
      'Ask what your child notices first.';

  @override
  String get familyStudioProfileEntrySubtitle =>
      'Activities, homework help and progress for your family.';

  @override
  String get familyStudioPrimaryActionStartActivity =>
      'Start a Family Activity';

  @override
  String get familyStudioPrimaryActionHomework => 'Help with Homework';

  @override
  String get familyStudioPrimaryActionLearning =>
      'See What My Child Is Learning';

  @override
  String get familyStudioPrimaryActionGuides => 'Browse Parent Guides';

  @override
  String get familyStudioSectionTodaysActivityTitle =>
      'Today\'s Family Activity';

  @override
  String get familyStudioSectionTodaysActivitySubtitle =>
      'One deterministic pick for today, from Family Maths.';

  @override
  String get familyStudioSectionHomeworkCompanionTitle => 'Homework Companion';

  @override
  String get familyStudioSectionHomeworkCompanionSubtitle =>
      'A short, deterministic session for tonight\'s homework.';

  @override
  String get familyStudioSectionLearningTitle => 'What Your Child Is Learning';

  @override
  String get familyStudioSectionLearningSubtitle => 'Recent Practice topics.';

  @override
  String get familyStudioSectionExplainTitle => 'Explain This Method';

  @override
  String get familyStudioSectionExplainSubtitle => 'Open the Formula Library.';

  @override
  String get familyStudioSectionConversationStartersTitle =>
      'Conversation Starters';

  @override
  String get familyStudioSectionConversationStartersSubtitle =>
      'Questions to ask while you work together.';

  @override
  String get familyStudioSectionParentRecallCardsTitle => 'Eltern-Merkkarten';

  @override
  String get familyStudioSectionParentRecallCardsSubtitle =>
      'Warmherzige, praktische Tipps — keine Pruefungsfragen.';

  @override
  String get familyStudioSectionFractionsRatioTitle => 'Fractions and Ratio';

  @override
  String get familyStudioSectionFractionsRatioSubtitle =>
      'Family Maths activities for this topic.';

  @override
  String get familyStudioSectionMentalMathsTitle => 'Mental Maths Together';

  @override
  String get familyStudioSectionMentalMathsSubtitle =>
      'Quick number challenges for two.';

  @override
  String get familyStudioSectionCubeSpatialTitle =>
      'Cube and Spatial Activities';

  @override
  String get familyStudioSectionCubeSpatialSubtitle =>
      'Build and view together.';

  @override
  String get familyStudioSectionProgressTitle => 'Progress Snapshot';

  @override
  String get familyStudioSectionProgressSubtitle =>
      'Topics studied, strengths and areas to revisit.';

  @override
  String get familyStudioSectionTutorToolsTitle => 'Tutor Tools';

  @override
  String get familyStudioSectionTutorToolsSubtitle =>
      'Choose a learner, assign practice, add a note.';

  @override
  String get familyStudioPinReminderTitle => 'Family Studio schützen';

  @override
  String get familyStudioPinReminderBody =>
      'Erstelle eine Eltern-PIN, um Aufgaben, Berichte und Lerneinstellungen zu schützen.';

  @override
  String get familyStudioPinReminderSetPinButton => 'PIN festlegen';

  @override
  String get familyStudioPinReminderLaterButton => 'Später erinnern';

  @override
  String get familyStudioTodayStartButton => 'Start this activity';

  @override
  String get familyStudioLearningNoDataYet =>
      'No Practice sessions yet — recent topics will appear here.';

  @override
  String get familyStudioLearningTopicSubtitle =>
      'Recently studied in Practice.';

  @override
  String get familyStudioConversationAllieMessage =>
      'A mistake can start a useful conversation.';

  @override
  String get familyStudioHomeworkTopicLabel => 'Topic';

  @override
  String get familyStudioHomeworkTimeLabel => 'Time available';

  @override
  String familyStudioHomeworkMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get familyStudioHomeworkHelpTypeLabel => 'Type of help needed';

  @override
  String get familyStudioHomeworkHelpUnderstandMethod =>
      'Understand the method';

  @override
  String get familyStudioHomeworkHelpPractiseTogether => 'Practise together';

  @override
  String get familyStudioHomeworkHelpReviewMistakes => 'Review mistakes';

  @override
  String get familyStudioHomeworkHelpPrepareTomorrow => 'Prepare for tomorrow';

  @override
  String get familyStudioHomeworkHelpBuildConfidence => 'Build confidence';

  @override
  String get familyStudioHomeworkGenerateButton => 'Generate session';

  @override
  String get familyStudioHomeworkEmptySession =>
      'Nothing to suggest yet for this combination — try a different topic or time.';

  @override
  String get familyStudioProgressRecentTopics => 'Topics recently studied';

  @override
  String get familyStudioProgressActivitiesCompleted => 'Activities completed';

  @override
  String get familyStudioProgressAreasToRevisit => 'Areas to revisit';

  @override
  String get familyStudioProgressSuggestedActivity =>
      'Suggested family activity';

  @override
  String get familyStudioProgressNoDataYet =>
      'Not enough data yet — this will fill in as your family uses the app.';

  @override
  String get familyStudioTutorChooseLearnerLabel => 'Choose a learner';

  @override
  String get familyStudioTutorAssignLabel => 'Assign';

  @override
  String get familyStudioTutorAssignPractice => 'Assign Practice';

  @override
  String get familyStudioTutorAssignRecallCards => 'Assign Recall Cards';

  @override
  String familyStudioTutorCompletionLabel(int count) {
    return '$count interactive lab completions so far';
  }

  @override
  String get familyStudioTutorNotesLabel => 'Notes';

  @override
  String get familyStudioTutorNotesHint => 'A short note for next time';

  @override
  String get appearanceThemeTitle => 'Appearance';

  @override
  String get appearanceThemeSub =>
      'Choose how Math Intelligence looks — match your device, or pick Dark or Light.';

  @override
  String get appearanceThemeSystem => 'System';

  @override
  String get appearanceThemeDark => 'Dark';

  @override
  String get appearanceThemeLight => 'Light';

  @override
  String get appearanceAccessibilityHeading => 'ACCESSIBILITY';

  @override
  String get appearanceReadingSizeTitle => 'Reading Size';

  @override
  String get appearanceReadingSizeSub =>
      'Small, Default, or Large text scaling';

  @override
  String get appearanceTouchTargetsTitle => 'Touch Targets 44px';

  @override
  String get appearanceTouchTargetsSub => 'Ergonomic controls';

  @override
  String get appearanceTypographyTitle => 'Clear Typography';

  @override
  String get appearanceTypographySub => 'Readable font at all sizes';

  @override
  String get appearanceResetOnboardingHeading => 'RESET ONBOARDING';

  @override
  String get appearanceResetOnboardingSub =>
      'Reset the app introduction to go through the initial setup again.';

  @override
  String get numberSenseLabTitle => 'Number Sense Lab';

  @override
  String get numberSenseModeGuided => 'Guided';

  @override
  String get numberSenseModeFreeExplore => 'Free explore';

  @override
  String get numberSenseExampleEquivalenceTitle =>
      'Make an equivalent fraction';

  @override
  String get numberSenseExampleEquivalenceTask =>
      'Show one half using equal parts.';

  @override
  String get numberSenseExamplePlacementTitle => 'Place a fraction';

  @override
  String get numberSenseExamplePlacementTask =>
      'Place three eighths on the number line.';

  @override
  String get numberSenseExampleComparisonTitle => 'Compare fractions';

  @override
  String get numberSenseExampleComparisonTask =>
      'Choose how these fractions compare.';

  @override
  String numberSenseTarget(String fraction) {
    return 'Target: $fraction';
  }

  @override
  String get numberSenseCompareLessThan => 'Less than';

  @override
  String get numberSenseCompareEqualTo => 'Equal to';

  @override
  String get numberSenseCompareGreaterThan => 'Greater than';

  @override
  String get numberSenseComplete => 'You found it.';

  @override
  String get numberSenseReset => 'Reset';

  @override
  String get numberSenseTryAnotherExample => 'Try another example';

  @override
  String get numberSenseLabDescription =>
      'Build, place and compare unit fractions.';

  @override
  String get appearanceResetOnboardingButton => 'Reset Onboarding';

  @override
  String get numberSenseFreeExploreInstruction =>
      'Choose a model, then tap equal parts or tap/drag a point to explore fractions.';

  @override
  String get numberSenseClearExplore => 'Clear';

  @override
  String get numberSenseScopeStatement =>
      'This starter whole-part model supports 2, 3, 4, 6 or 8 equal parts only. Hundredths are supported on the precision line; other unsupported denominators need a precision or zoomed line.';

  @override
  String get numberSenseWholePartModel => 'Whole-part bar';

  @override
  String get numberSensePrecisionLine => 'Precision line';

  @override
  String get numberSenseExampleHundredthsTitle => 'Find one hundredth';

  @override
  String get numberSenseExampleHundredthsTask =>
      'Use the zoomed number line to find one hundredth. Each step is one hundredth.';

  @override
  String get numberSenseHundredthsExploreInstruction =>
      'Choose a hundredth from 0.00 to 0.10. Tap a labelled point or drag along the line.';

  @override
  String get numberSenseHundredthsTargetEquation => '1/100 = 0.01';

  @override
  String get numberSenseHundredthsLineLabel =>
      'Zoomed number line from 0.00 to 0.10, marked in hundredths';

  @override
  String numberSenseHundredthsSelectionExplanation(
      String fraction, String decimal, int count) {
    return '$fraction means $decimal: $count of 100 equal parts.';
  }

  @override
  String numberSenseHundredthsIncorrectFeedback(String decimal) {
    return 'You selected $decimal. One hundredth is the next tick after 0.00: choose 0.01.';
  }

  @override
  String get numberSenseHundredthsZeroExplanation =>
      'Zero is at the start of the line.';

  @override
  String get numberSenseHundredthsZeroGuidedFeedback =>
      '0.00 is zero. One hundredth is the first tick to the right: 0.01.';

  @override
  String numberSenseGuidedWrongAdjacent(
      String selected, String direction, String target) {
    return 'Not quite. You chose $selected. Move one tick $direction to reach $target.';
  }

  @override
  String numberSenseGuidedWrongGeneral(String selected, String target) {
    return 'Not quite. You chose $selected. The target is $target. Change the shaded equal parts to show the target amount.';
  }

  @override
  String numberSenseGuidedWrongPartition(String selected, String target) {
    return 'Not quite. You chose $selected. The target is $target. Choose equal parts that can show the target fraction.';
  }

  @override
  String numberSenseGuidedWrongEquivalenceWhole(
      String selected, String target) {
    return '$selected is one whole, not $target. Shade half of the equal parts.';
  }

  @override
  String get numberSenseGuidedDirectionLeft => 'left';

  @override
  String get numberSenseGuidedDirectionRight => 'right';

  @override
  String get numberSenseEqualPartsLabel => 'Equal parts';

  @override
  String numberSenseCompareLeftLabel(String fraction) {
    return 'Left: $fraction';
  }

  @override
  String numberSenseCompareRightLabel(String fraction) {
    return 'Right: $fraction';
  }

  @override
  String get numberSenseCompareSharedLineLabel =>
      'Shared number line from zero to one. The circle marks the left fraction and the diamond marks the right fraction.';

  @override
  String get numberSenseCompareLeftMarkerSemantics =>
      'Number line marker for two thirds, 2/3';

  @override
  String get numberSenseCompareRightMarkerSemantics =>
      'Number line marker for three fourths, 3/4';

  @override
  String get numberSenseCompareLeftMarkerExplanation =>
      '2/3 = 0.666… — two of three equal parts';

  @override
  String get numberSenseCompareRightMarkerExplanation =>
      '3/4 = 0.75 — three of four equal parts';

  @override
  String get numberSenseComparisonProof =>
      '2 × 4 = 8; 3 × 3 = 9; since 8 < 9, 2/3 < 3/4.';

  @override
  String get numberSenseComparisonIncorrectResult =>
      'Not quite. 2/3 is less than 3/4.';

  @override
  String get numberSenseComparisonCorrectResult => 'Correct: 2/3 < 3/4.';

  @override
  String numberSenseComparisonCorrectResultDynamic(
      String leftFraction, String relation, String rightFraction) {
    return 'Correct: $leftFraction $relation $rightFraction.';
  }

  @override
  String numberSenseComparisonIncorrectResultDynamic(
      String leftFraction, String relationWords, String rightFraction) {
    return 'Not quite. $leftFraction is $relationWords $rightFraction.';
  }

  @override
  String numberSenseComparisonProofDynamic(
      int leftNumerator,
      int rightDenominator,
      int leftProduct,
      int rightNumerator,
      int leftDenominator,
      int rightProduct,
      String relation,
      String leftFraction,
      String rightFraction) {
    return '$leftNumerator × $rightDenominator = $leftProduct; $rightNumerator × $leftDenominator = $rightProduct; since $leftProduct $relation $rightProduct, $leftFraction $relation $rightFraction.';
  }

  @override
  String get numberSenseCompareLessThanWords => 'less than';

  @override
  String get numberSenseCompareEqualWords => 'equal to';

  @override
  String get numberSenseCompareGreaterThanWords => 'greater than';

  @override
  String numberSenseCompareMarkerExplanation(
      String fraction, String decimal, int numerator, int denominator) {
    return '$fraction = $decimal — $numerator of $denominator equal parts';
  }

  @override
  String numberSenseComparisonCorrectFeedback(String proof) {
    return 'Correct. $proof';
  }

  @override
  String numberSenseComparisonIncorrectFeedback(String proof) {
    return 'Not quite. The correct relation is 2/3 < 3/4. $proof';
  }

  @override
  String get numberSenseComparisonCorrectLabel => 'Correct';

  @override
  String get numberSenseComparisonReviewLabel => 'Review the comparison';

  @override
  String get numberSenseHelpNumeratorLabel => 'Numerator';

  @override
  String get numberSenseHelpDenominatorLabel => 'Denominator';

  @override
  String get numberSenseHelpEquivalentLabel => 'Equivalent';

  @override
  String get numberSenseHelpNumeratorDescription =>
      'The numerator is the top number. It counts how many equal parts are selected.';

  @override
  String get numberSenseHelpDenominatorDescription =>
      'The denominator is the bottom number. It tells how many equal parts make one whole.';

  @override
  String get numberSenseHelpEquivalentDescription =>
      'Equivalent fractions name the same amount, even when they use different-sized equal parts.';

  @override
  String get numberSenseHelpLessThanLabel => 'Explain the less-than symbol';

  @override
  String get numberSenseHelpEqualLabel => 'Explain the equal-to symbol';

  @override
  String get numberSenseHelpGreaterThanLabel =>
      'Explain the greater-than symbol';

  @override
  String get numberSenseHelpLessThanDescription =>
      'The less-than symbol means the value on its left is smaller than the value on its right.';

  @override
  String get numberSenseHelpEqualDescription =>
      'The equal-to symbol means both values are the same amount.';

  @override
  String get numberSenseHelpGreaterThanDescription =>
      'The greater-than symbol means the value on its left is larger than the value on its right.';

  @override
  String get numberSenseHelpWhatToDo =>
      'Read the fraction or symbol, then connect it to the amount shown.';

  @override
  String get numberSenseHelpWhatItMeans =>
      'Use this idea to read, describe and compare fractions.';

  @override
  String get numberSenseHelpWhereUsed =>
      'These words and symbols help explain fractions in maths and everyday sharing.';

  @override
  String numberSenseSkillProgress(int current, int total, String name) {
    return 'Skill $current of $total: $name';
  }

  @override
  String get numberSenseSkillPlaceFraction => 'Place a fraction';

  @override
  String get numberSenseSkillMakeEquivalent => 'Make an equivalent fraction';

  @override
  String get numberSenseSkillCompareFractions => 'Compare fractions';

  @override
  String get numberSenseSkillFindOneHundredth => 'Find one hundredth';

  @override
  String get numberSensePractiseThis => 'Practise this';

  @override
  String get numberSenseNextSkill => 'Next skill';

  @override
  String get numberSenseChooseSkill => 'Choose a skill';

  @override
  String get numberSenseChooseComparisonType => 'Choose a comparison type';

  @override
  String get numberSenseSkillSheetClose => 'Close';

  @override
  String get numberSenseFocusSameDenominator => 'Same denominator';

  @override
  String get numberSenseFocusSameNumerator => 'Same numerator';

  @override
  String get numberSenseFocusEquivalent => 'Equivalent fractions';

  @override
  String get numberSenseFocusCompareToHalf => 'Compare to one half';

  @override
  String get numberSenseFocusMixed => 'Mixed practice';

  @override
  String numberSenseComparisonExplanationEquivalent(
      String leftFraction, String rightFraction) {
    return '$leftFraction is the same value as $rightFraction. Both are at the same point on the number line.';
  }

  @override
  String numberSenseComparisonExplanationSameDenominator(
      String unit,
      int largerCount,
      int smallerCount,
      String leftFraction,
      String relation,
      String rightFraction) {
    return 'Both fractions are in $unit. $largerCount $unit is more than $smallerCount $unit, so $leftFraction $relation $rightFraction.';
  }

  @override
  String numberSenseComparisonExplanationSameNumerator(
      int numerator,
      String largerUnit,
      String smallerUnit,
      String largerFraction,
      String relation,
      String smallerFraction) {
    return 'Both fractions show $numerator parts. $largerUnit are larger pieces than $smallerUnit, so $largerFraction $relation $smallerFraction.';
  }

  @override
  String numberSenseComparisonExplanationBenchmarkHalf(
      String halfEquivalent,
      String otherFraction,
      String unit,
      String direction,
      String leftFraction,
      String relation,
      String rightFraction) {
    return 'One half is $halfEquivalent. Since $otherFraction is one $unit $direction than $halfEquivalent, $leftFraction $relation $rightFraction.';
  }

  @override
  String get numberSenseComparisonHalf => 'half';

  @override
  String get numberSenseComparisonThird => 'third';

  @override
  String get numberSenseComparisonFourth => 'fourth';

  @override
  String get numberSenseComparisonSixth => 'sixth';

  @override
  String get numberSenseComparisonEighth => 'eighth';

  @override
  String get numberSenseComparisonHalves => 'halves';

  @override
  String get numberSenseComparisonThirds => 'thirds';

  @override
  String get numberSenseComparisonFourths => 'fourths';

  @override
  String get numberSenseComparisonSixths => 'sixths';

  @override
  String get numberSenseComparisonEighths => 'eighths';

  @override
  String get numberSenseComparisonCapHalves => 'Halves';

  @override
  String get numberSenseComparisonCapThirds => 'Thirds';

  @override
  String get numberSenseComparisonCapFourths => 'Fourths';

  @override
  String get numberSenseComparisonCapSixths => 'Sixths';

  @override
  String get numberSenseComparisonCapEighths => 'Eighths';

  @override
  String get numberSenseComparisonMore => 'more';

  @override
  String get numberSenseComparisonLess => 'less';

  @override
  String get numberSenseAnotherExample => 'Another example';

  @override
  String get numberSenseExamplePlacementTaskHalf =>
      'Place one half on the number line.';

  @override
  String get numberSenseExamplePlacementTaskTwoThirds =>
      'Place two thirds on the number line.';

  @override
  String numberSenseExampleEquivalenceTaskParts(int count) {
    return 'Show one half using $count equal parts.';
  }

  @override
  String numberSenseExampleHundredthsTitleCount(int count) {
    return 'Find $count hundredths';
  }

  @override
  String numberSenseExampleHundredthsTaskCount(int count) {
    return 'Use the zoomed number line to find $count hundredths. Each step is one hundredth.';
  }

  @override
  String numberSenseHundredthsTargetEquationDynamic(
      String fraction, String decimal) {
    return '$fraction = $decimal';
  }

  @override
  String numberSenseHundredthsIncorrectFeedbackTarget(
      String decimal, int count, String target) {
    return 'You selected $decimal. Count $count ticks to the right of 0.00 to reach $target.';
  }

  @override
  String numberSenseHundredthsZeroGuidedFeedbackTarget(
      int count, String target) {
    return '0.00 is zero. Count $count ticks to the right to reach $target.';
  }

  @override
  String get pandaPortionsTitle => 'Panda Portions';

  @override
  String get pandaPortionsSubtitle =>
      'Share an apple fairly and discover fractions.';

  @override
  String get pandaPortionsMenuIntro =>
      'Choose where to start. You can change lessons at any time.';

  @override
  String get pandaPortionsGuidedPathTitle => 'Guided Path';

  @override
  String get pandaPortionsGuidedPathDescription =>
      'Equal parts, then halves, then quarters — one step at a time.';

  @override
  String get pandaPortionsPractiseHalvesTitle => 'Practise Halves';

  @override
  String get pandaPortionsPractiseHalvesDescription =>
      'Share one apple into 2 equal parts.';

  @override
  String get pandaPortionsPractiseQuartersTitle => 'Practise Quarters';

  @override
  String get pandaPortionsPractiseQuartersDescription =>
      'Share one apple into 4 equal parts.';

  @override
  String pandaPortionsGuidedStep(int step, int total) {
    return 'Guided Path · step $step of $total';
  }

  @override
  String get pandaPortionsLessonEqualPartsTitle => 'Equal parts';

  @override
  String get pandaPortionsLessonEqualPartsPurpose =>
      'Find the apple that is shared fairly.';

  @override
  String get pandaPortionsLessonHalvesTitle => 'Halves';

  @override
  String get pandaPortionsLessonHalvesPurpose =>
      'Feed Panda one half of an apple.';

  @override
  String get pandaPortionsLessonQuartersTitle => 'Quarters';

  @override
  String get pandaPortionsLessonQuartersPurpose =>
      'Feed Panda one quarter of an apple.';

  @override
  String get pandaPortionsPromptEqualParts =>
      'Which plate shows one apple shared into equal parts?';

  @override
  String get pandaPortionsPromptHalves => 'Feed Panda one half.';

  @override
  String get pandaPortionsPromptQuarters => 'Feed Panda one quarter.';

  @override
  String get pandaPortionsTeachEqualParts =>
      'Fractions are equal parts of one whole.';

  @override
  String get pandaPortionsSuccessEqualParts =>
      'Yes — every part on this plate is the same size.';

  @override
  String pandaPortionsSuccessFedPart(int parts, String fraction) {
    return 'You fed Panda 1 of $parts equal parts: $fraction.';
  }

  @override
  String pandaPortionsSuccessAte(int parts, String fraction) {
    return 'Panda ate 1 of $parts equal parts. That is $fraction.';
  }

  @override
  String pandaPortionsRemainingLeft(String fraction) {
    return '$fraction of the apple is left.';
  }

  @override
  String get pandaPortionsMisconceptionUnequal =>
      'These parts are not equal, so they are not halves or quarters.';

  @override
  String get pandaPortionsIncorrectSelection =>
      'Try again. Look for one equal part of the whole apple.';

  @override
  String get pandaPortionsHintEqualParts =>
      'In a fair share, every part is the same size. Compare the parts on each plate.';

  @override
  String get pandaPortionsHintHalves =>
      'Halves are 2 equal parts. Both parts of one whole apple are the same size.';

  @override
  String get pandaPortionsHintQuarters =>
      'Quarters are 4 equal parts. All 4 parts of one whole apple are the same size.';

  @override
  String get pandaPortionsRetryEqualParts => 'Try another example';

  @override
  String get pandaPortionsRetryHalves => 'Try another half';

  @override
  String get pandaPortionsRetryQuarters => 'Try another quarter';

  @override
  String get pandaPortionsSuggestTryHalves => 'You could try halves next.';

  @override
  String get pandaPortionsSuggestTryQuarters => 'You could try quarters next.';

  @override
  String get pandaPortionsSuggestNewChallenge => 'Ready for a new challenge?';

  @override
  String get pandaPortionsWhatNext => 'What next?';

  @override
  String get pandaPortionsNextLesson => 'Next lesson';

  @override
  String get pandaPortionsKeepPractising => 'Keep practising this';

  @override
  String get pandaPortionsChooseLesson => 'Choose a lesson';

  @override
  String get pandaPortionsResetApple => 'Reset apple';

  @override
  String get pandaPortionsShowHint => 'Show me a hint';

  @override
  String get pandaPortionsHideHint => 'Hide hint';

  @override
  String get pandaPortionsWholeApple => '1 whole apple';

  @override
  String pandaPortionsPlateLabel(String plate) {
    return 'Plate $plate';
  }

  @override
  String pandaPortionsPlateEqualSemantic(String plate, int parts) {
    return 'Plate $plate: one apple cut into $parts equal parts.';
  }

  @override
  String pandaPortionsPlateUnequalSemantic(String plate, int parts) {
    return 'Plate $plate: one apple cut into $parts parts that are not the same size.';
  }

  @override
  String pandaPortionsPieceEqualSemantic(
      String plate, int index, int parts, String fraction) {
    return 'Plate $plate, piece $index of $parts. An equal part: $fraction of the apple.';
  }

  @override
  String pandaPortionsPieceUnequalSemantic(String plate, int index, int parts) {
    return 'Plate $plate, piece $index of $parts. Not an equal part.';
  }

  @override
  String pandaPortionsPlatePiecesSemantic(String plate, int parts) {
    return 'Plate $plate: one apple cut into $parts pieces.';
  }

  @override
  String pandaPortionsPlateLargerSmallerSemantic(String plate) {
    return 'Plate $plate: one apple cut into 2 pieces, one larger piece and one smaller piece.';
  }

  @override
  String pandaPortionsPlateMixedSizesSemantic(String plate, int parts) {
    return 'Plate $plate: one apple cut into $parts pieces, some larger and some smaller.';
  }

  @override
  String pandaPortionsPieceSemantic(String plate, int index, int parts) {
    return 'Plate $plate, piece $index of $parts.';
  }

  @override
  String get pandaPortionsPiecePicked =>
      'Piece picked. Now tap Panda to give it.';

  @override
  String get pandaPortionsFeedPanda => 'Give the piece to Panda';

  @override
  String get pandaPortionsBowlEmpty => 'Panda\'s bowl is empty.';

  @override
  String pandaPortionsBowlHas(String fraction) {
    return 'Panda\'s bowl has $fraction of the apple.';
  }

  @override
  String pandaPortionsStripLabel(int fed, int parts) {
    return 'Fraction strip: $fed of $parts equal parts given to Panda.';
  }

  @override
  String get pandaPortionsStripFed => 'fed';

  @override
  String pandaPortionsChoosePlate(String plate) {
    return 'Choose plate $plate';
  }

  @override
  String get labsAppliedMathsStudioTitle => 'Applied Maths Studio';

  @override
  String get labsAppliedMathsStudioSubtitle =>
      'Interactive explorations for mathematical ideas you can see, move and test.';

  @override
  String get labsAppliedMathsStudioIntro =>
      'Choose an exploration to investigate a mathematical idea through an interactive model.';

  @override
  String get labsBinomialVolumeLabTitle => 'Binomial Volume Lab';

  @override
  String get labsBinomialVolumeLabSubtitle =>
      'Pull apart a cube to see the terms in (a + b)³.';

  @override
  String get labsBinomialVolumeLabKind => 'Binomial expansion visualisation';

  @override
  String get labsBinomialIntro =>
      'A cube with side length a + b can be split into smaller volumes. Move the slider to pull the pieces apart.';

  @override
  String labsBinomialModelSemantic(int percent) {
    return 'Cube model with side length a + b, split into eight pieces. Pulled apart $percent percent.';
  }

  @override
  String get labsBinomialModelHint =>
      'Use the left and right arrow keys to move between pieces.';

  @override
  String get labsBinomialExplosionLabel => 'Explosion amount';

  @override
  String labsBinomialExplosionValue(int percent) {
    return '$percent percent';
  }

  @override
  String get labsBinomialAssemble => 'Assemble';

  @override
  String get labsBinomialAssembleSemantic => 'Assemble cube';

  @override
  String get labsBinomialPullApart => 'Pull apart';

  @override
  String get labsBinomialPullApartSemantic => 'Pull cube apart';

  @override
  String get labsBinomialResetView => 'Reset view';

  @override
  String get labsBinomialResetViewSemantic => 'Reset cube view';

  @override
  String get labsBinomialPiecesHeading => 'The pieces';

  @override
  String get labsBinomialSelectACubed => 'Select a cubed block';

  @override
  String get labsBinomialSelectASquaredB => 'Select an a squared b prism';

  @override
  String get labsBinomialSelectABSquared => 'Select an a b squared prism';

  @override
  String get labsBinomialSelectBCubed => 'Select b cubed block';

  @override
  String get labsBinomialOneCube => 'one cube';

  @override
  String get labsBinomialThreePrisms => 'three prisms';

  @override
  String get labsBinomialExplainACubed =>
      'This cube measures a × a × a, so its volume is a³. There is one of these cubes.';

  @override
  String get labsBinomialExplainASquaredB =>
      'This prism measures a × a × b, so its volume is a²b. There are three of these prisms.';

  @override
  String get labsBinomialExplainABSquared =>
      'This prism measures a × b × b, so its volume is ab². There are three of these prisms.';

  @override
  String get labsBinomialExplainBCubed =>
      'This cube measures b × b × b, so its volume is b³. There is one of these cubes.';

  @override
  String labsBinomialExplainNumeric(int a, int b, int volume) {
    return 'With a = $a and b = $b, each one has volume $volume.';
  }

  @override
  String get labsBinomialSelectPrompt =>
      'Tap a piece in the model, or choose one from the list, to see its volume.';

  @override
  String get labsBinomialStepsHeading => 'Guided steps';

  @override
  String get labsBinomialStepsNote => 'Choose any step, in any order.';

  @override
  String labsBinomialStepChip(int number) {
    return 'Step $number';
  }

  @override
  String labsBinomialStepChipSemantic(int number, String title) {
    return 'Step $number: $title';
  }

  @override
  String get labsBinomialStep1 => 'Find the a³ cube';

  @override
  String get labsBinomialStep2 => 'Find the three a²b prisms';

  @override
  String get labsBinomialStep3 => 'Find the three ab² prisms';

  @override
  String get labsBinomialStep4 => 'Find the b³ cube';

  @override
  String get labsBinomialStep5 => 'Reveal the complete expansion';

  @override
  String get labsBinomialStepFound =>
      'Found it. Every matching piece is outlined.';

  @override
  String get labsBinomialStepKeepLooking =>
      'That piece has a different volume. Keep looking for the one this step asks for.';

  @override
  String get labsBinomialNextStep => 'Next step';

  @override
  String get labsBinomialRevealBody =>
      'Each of the eight pieces is one term. Grouping the pieces with the same volume gives:';

  @override
  String get labsBinomialDimensionsHeading => 'Side lengths';

  @override
  String get labsBinomialSideA => 'Length a';

  @override
  String get labsBinomialSideB => 'Length b';

  @override
  String get labsBinomialNumericCheckHeading => 'Numeric check';

  @override
  String labsBinomialNumericCheckSpoken(int side, int aCubed, int aSquaredB,
      int aBSquared, int bCubed, int total) {
    return '$side cubed equals $aCubed plus $aSquaredB plus $aBSquared plus $bCubed, which equals $total.';
  }

  @override
  String get labsBinomialLegendHeading => 'Key';

  @override
  String get labsBinomialLegendBody =>
      'Each edge is cut into a length a and a length b. Every piece is named by a label and a pattern, not only by its colour.';

  @override
  String get labsBinomialCompleteHeading => 'You have seen the whole expansion';

  @override
  String get labsBinomialCompleteBody =>
      'Whatever lengths you choose, the eight pieces always fill the same cube of side a + b.';

  @override
  String get labsBinomialExploreAgain => 'Explore again';

  @override
  String get labsBinomialChooseStep => 'Choose a step';

  @override
  String get labsBinomialBackToStudio => 'Back to Applied Maths Studio';

  @override
  String get labsCreateAngleTitle => 'Create the Angle';

  @override
  String get labsCreateAngleCardSubtitle =>
      'Aim a pass or shot to create the target angle.';

  @override
  String get labsCreateAngleCardKind => 'Applied exploration';

  @override
  String get labsCreateAngleIntro =>
      'Aim the pass. Drag the round handle from the ball until the dashed aim line makes the target angle with the solid baseline, then check your angle.';

  @override
  String get labsCreateAngleLegend =>
      'Solid line: baseline · Dashed line: your aim';

  @override
  String get labsCreateAngleTargetsHeading => 'Choose a target angle';

  @override
  String labsCreateAngleDegrees(String angle) {
    return '$angle°';
  }

  @override
  String labsCreateAngleTargetChipSemantic(String target) {
    return '$target degree target';
  }

  @override
  String labsCreateAngleTargetChipMatchedSemantic(String target) {
    return '$target degree target, created';
  }

  @override
  String labsCreateAngleTargetReadout(String target) {
    return 'Target: $target°';
  }

  @override
  String labsCreateAngleCurrentReadout(String angle) {
    return 'Your angle: $angle°';
  }

  @override
  String labsCreateAngleTargetSemantic(String target) {
    return 'Target angle: $target degrees';
  }

  @override
  String labsCreateAngleCurrentSemantic(String angle) {
    return 'Your angle: $angle degrees';
  }

  @override
  String get labsCreateAnglePitchSemantic =>
      'Football pitch. The solid baseline runs right from the ball. Drag the round aim handle, or use the arrow keys, to turn the dashed aim line.';

  @override
  String labsCreateAnglePitchValue(String angle) {
    return '$angle degrees';
  }

  @override
  String get labsCreateAngleDecrease => 'Decrease angle';

  @override
  String get labsCreateAngleIncrease => 'Increase angle';

  @override
  String get labsCreateAngleReset => 'Reset pitch';

  @override
  String get labsCreateAngleCheck => 'Check angle';

  @override
  String labsCreateAngleToleranceNote(String tolerance) {
    return 'A match is within $tolerance° of the target.';
  }

  @override
  String get labsCreateAngleKeyboardHint =>
      'No dragging needed: use the buttons, or focus the pitch and press the left and right arrow keys to turn one degree at a time.';

  @override
  String labsCreateAngleMatched(String target, String attempted) {
    return 'You created a $target° angle. Your aim was $attempted°, so the aim line has snapped to exactly $target°.';
  }

  @override
  String labsCreateAngleTurnWider(
      String attempted, String difference, String target) {
    return 'Your angle is $attempted°. Turn the aim line $difference° wider to reach $target°.';
  }

  @override
  String labsCreateAngleTurnNarrower(
      String attempted, String difference, String target) {
    return 'Your angle is $attempted°. Turn the aim line $difference° narrower to reach $target°.';
  }

  @override
  String get labsCreateAngleExplain30 =>
      '30° is a narrow angle: one third of a right angle.';

  @override
  String get labsCreateAngleExplain45 =>
      '45° is exactly half a right angle: the diagonal pass.';

  @override
  String get labsCreateAngleExplain60 =>
      '60° is two thirds of a right angle, a wider turn than 45°.';

  @override
  String get labsCreateAngleExplain90 =>
      '90° is a right angle: a quarter turn, square to the baseline.';

  @override
  String labsCreateAngleNextTarget(String target) {
    return 'Try $target° next';
  }

  @override
  String labsCreateAngleProgress(int count, int total) {
    return '$count of $total target angles created this visit';
  }

  @override
  String get labsCreateAngleCompleteTitle => 'All four angles created';

  @override
  String get labsCreateAngleCompleteBody =>
      'You created 30°, 45°, 60° and 90° in this visit. Explore again, pick any target to revisit, or head back to Applied Maths Studio.';

  @override
  String get labsCreateAngleExploreAgain => 'Explore again';

  @override
  String get labsCreateAngleBackToStudio => 'Back to Applied Maths Studio';

  @override
  String get labsCreateAngleSessionNote =>
      'Optional exploration. Nothing is saved: leaving this screen clears this visit.';

  @override
  String get labsPitchCoordinatesTitle => 'Pitch Coordinates';

  @override
  String get labsPitchCoordinatesCardSubtitle =>
      'Find and move players using coordinates on a grid.';

  @override
  String get labsPitchCoordinatesCardKind => 'Applied exploration';

  @override
  String get labsPitchCoordinatesIntro =>
      'Each player stands where two grid lines cross. The first number tells you how many steps right or left from the origin. The second tells you how many steps up or down.';

  @override
  String get labsPitchCoordinatesChooseStart => 'Where should the grid start?';

  @override
  String get labsPitchCoordinatesCornerStart => 'Corner start';

  @override
  String get labsPitchCoordinatesCornerStartHint =>
      'The origin is the corner flag. Numbers go right and up.';

  @override
  String get labsPitchCoordinatesCentreStart => 'Centre start';

  @override
  String get labsPitchCoordinatesCentreStartHint =>
      'The origin is the centre spot. Numbers go right, left, up and down.';

  @override
  String get labsPitchCoordinatesPromptRead =>
      'Where is this player? Enter their coordinates.';

  @override
  String labsPitchCoordinatesPromptPlace(int x, int y) {
    return 'Put the player at ($x, $y).';
  }

  @override
  String labsPitchCoordinatesPromptTranslate(String move) {
    return 'Move the player $move. Where do they finish?';
  }

  @override
  String get labsPitchCoordinatesPromptInverse =>
      'What move takes the player from the start to the finish?';

  @override
  String labsPitchCoordinatesPromptTransfer(String move) {
    return 'Grid only: move the player $move. Where do they finish?';
  }

  @override
  String labsPitchCoordinatesMoveBoth(String h, String v) {
    return '$h and $v';
  }

  @override
  String labsPitchCoordinatesStepsRight(int n) {
    return '$n right';
  }

  @override
  String labsPitchCoordinatesStepsLeft(int n) {
    return '$n left';
  }

  @override
  String labsPitchCoordinatesStepsUp(int n) {
    return '$n up';
  }

  @override
  String labsPitchCoordinatesStepsDown(int n) {
    return '$n down';
  }

  @override
  String get labsPitchCoordinatesNoHorizontal => 'no steps right or left';

  @override
  String get labsPitchCoordinatesNoVertical => 'no steps up or down';

  @override
  String labsPitchCoordinatesSelectedWords(String h, String v) {
    return 'Selected: $h, $v.';
  }

  @override
  String get labsPitchCoordinatesFirstNumber => 'First number';

  @override
  String get labsPitchCoordinatesSecondNumber => 'Second number';

  @override
  String labsPitchCoordinatesYourPair(int x, int y) {
    return 'Your coordinates: ($x, $y)';
  }

  @override
  String get labsPitchCoordinatesExploreGrid => 'Explore the grid';

  @override
  String get labsPitchCoordinatesStepperIncrease => 'Increase';

  @override
  String get labsPitchCoordinatesStepperDecrease => 'Decrease';

  @override
  String get labsPitchCoordinatesConfirmSpot => 'Confirm this spot';

  @override
  String get labsPitchCoordinatesConfirmNumbers => 'Confirm these numbers';

  @override
  String get labsPitchCoordinatesConfirmMove => 'Confirm this move';

  @override
  String get labsPitchCoordinatesMoveRight => 'Move right';

  @override
  String get labsPitchCoordinatesMoveLeft => 'Move left';

  @override
  String get labsPitchCoordinatesMoveUp => 'Move up';

  @override
  String get labsPitchCoordinatesMoveDown => 'Move down';

  @override
  String get labsPitchCoordinatesEdgeRight => 'No more steps right';

  @override
  String get labsPitchCoordinatesEdgeLeft => 'No more steps left';

  @override
  String get labsPitchCoordinatesEdgeUp => 'No more steps up';

  @override
  String get labsPitchCoordinatesEdgeDown => 'No more steps down';

  @override
  String get labsPitchCoordinatesPickHorizontal => 'Right or left';

  @override
  String get labsPitchCoordinatesPickVertical => 'Up or down';

  @override
  String get labsPitchCoordinatesOptRight => 'Right';

  @override
  String get labsPitchCoordinatesOptLeft => 'Left';

  @override
  String get labsPitchCoordinatesOptUp => 'Up';

  @override
  String get labsPitchCoordinatesOptDown => 'Down';

  @override
  String get labsPitchCoordinatesOptNone => 'No move';

  @override
  String get labsPitchCoordinatesSteps => 'Steps';

  @override
  String get labsPitchCoordinatesPlayerUnanswered => 'Player';

  @override
  String labsPitchCoordinatesPlayerAnswered(String h, String v, int x, int y) {
    return 'Player at $h, $v: coordinates $x, $y';
  }

  @override
  String labsPitchCoordinatesStartMarker(String h, String v) {
    return 'Start: $h, $v';
  }

  @override
  String labsPitchCoordinatesFinishMarker(String h, String v) {
    return 'Finish: $h, $v';
  }

  @override
  String get labsPitchCoordinatesSameColumn => 'Same column as the player';

  @override
  String get labsPitchCoordinatesSameRow => 'Same row as the player';

  @override
  String get labsPitchCoordinatesOnPlayer => 'On the player';

  @override
  String labsPitchCoordinatesAxisHorizontal(int lo, int hi) {
    return 'Horizontal number line, from $lo to $hi';
  }

  @override
  String labsPitchCoordinatesAxisVertical(int lo, int hi) {
    return 'Vertical number line, from $lo to $hi';
  }

  @override
  String get labsPitchCoordinatesCorrect => 'Yes, that\'s correct.';

  @override
  String get labsPitchCoordinatesFbGeneric =>
      'Not yet. Check the first number for right or left, then the second number for up or down.';

  @override
  String get labsPitchCoordinatesFbOrderSwapped =>
      'The numbers are the wrong way round. The first number is right or left; the second is up or down.';

  @override
  String get labsPitchCoordinatesFbOriginCounted =>
      'The origin counts as 0. Count each step along the lines from there.';

  @override
  String get labsPitchCoordinatesFbStartNotMoved =>
      'That is where the player started. Now make the move.';

  @override
  String get labsPitchCoordinatesFbHorizontalOnly =>
      'You made the right-or-left move. Now make the up-or-down move too.';

  @override
  String get labsPitchCoordinatesFbVerticalOnly =>
      'You made the up-or-down move. Now make the right-or-left move too.';

  @override
  String get labsPitchCoordinatesFbBothReversed =>
      'Both moves went the opposite way. Right and up make the numbers bigger; left and down make them smaller.';

  @override
  String get labsPitchCoordinatesFbHorizontalReversed =>
      'Check the right-or-left move: right makes the first number bigger, left makes it smaller.';

  @override
  String get labsPitchCoordinatesFbVerticalReversed =>
      'Check the up-or-down move: up makes the second number bigger, down makes it smaller.';

  @override
  String get labsPitchCoordinatesFbMovesSwapped =>
      'The two moves were swapped. The right-or-left move changes the first number.';

  @override
  String get labsPitchCoordinatesFbGaveMove =>
      'That is the move. Where does the player finish?';

  @override
  String get labsPitchCoordinatesFbGaveFinish =>
      'That is where the player finishes. What move gets them there?';

  @override
  String get labsPitchCoordinatesFbGaveStart =>
      'That is where the player started. What move gets them to the finish?';

  @override
  String get labsPitchCoordinatesFbMoveReversed =>
      'That move goes from the finish back to the start. Go from the start to the finish.';

  @override
  String get labsPitchCoordinatesTryAgain => 'Try again';

  @override
  String get labsPitchCoordinatesShowMe => 'Show me';

  @override
  String get labsPitchCoordinatesNext => 'Next';

  @override
  String get labsPitchCoordinatesExploreAgain => 'Explore again';

  @override
  String get labsFractionsOfASetTitle => 'Fractions of a Set';

  @override
  String get labsFractionsOfASetCardSubtitle =>
      'Share a collection into equal groups to find a fraction of it.';

  @override
  String get labsFractionsOfASetCardKind => 'Number model';

  @override
  String get labsFractionsOfASetIntro =>
      'The bottom number says how many equal groups to make. The top number says how many groups to take.';

  @override
  String labsFractionsOfASetPromptFind(int total, String fraction) {
    return 'What is $fraction of these $total counters?';
  }

  @override
  String labsFractionsOfASetPromptTransfer(int total, String fraction) {
    return '$fraction of $total = ?';
  }

  @override
  String labsFractionsOfASetPromptWhat(int total, int chosen) {
    return '$chosen of these $total counters are chosen. What fraction of the collection is that?';
  }

  @override
  String labsFractionsOfASetPromptCompare(
      int total, String fractionA, String fractionB) {
    return 'Which is more: $fractionA of $total or $fractionB of $total?';
  }

  @override
  String labsFractionsOfASetPromptEqual(int groups) {
    return 'Is this a fair split into $groups equal groups?';
  }

  @override
  String get labsFractionsOfASetPrediction => 'Your answer';

  @override
  String get labsFractionsOfASetConfirmAnswer => 'Confirm my answer';

  @override
  String labsFractionsOfASetStepGroup(int groups) {
    return 'Make $groups equal groups. Tap a tray to put a counter in it.';
  }

  @override
  String get labsFractionsOfASetDeal => 'Deal one to each tray';

  @override
  String labsFractionsOfASetTakeOneOutOfTray(int index) {
    return 'Take one out of tray $index';
  }

  @override
  String get labsFractionsOfASetStartAgain => 'Start again';

  @override
  String labsFractionsOfASetLeftToPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count counters left to place',
      one: '1 counter left to place',
      zero: 'Every counter is placed.',
    );
    return '$_temp0';
  }

  @override
  String get labsFractionsOfASetGroupsReady => 'These groups are ready';

  @override
  String labsFractionsOfASetStepTake(int groups, int n) {
    return 'Take $n of the $groups groups. Tap the trays you want.';
  }

  @override
  String get labsFractionsOfASetTakeConfirm => 'Take these groups';

  @override
  String labsFractionsOfASetTakeCount(int chosen, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Take $n trays.',
      one: 'Take 1 tray.',
    );
    return '$_temp0 You have chosen $chosen.';
  }

  @override
  String labsFractionsOfASetTray(int groups, int count, int index) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count counters',
      one: '1 counter',
      zero: 'empty',
    );
    return 'Tray $index of $groups: $_temp0';
  }

  @override
  String get labsFractionsOfASetChosen => 'chosen';

  @override
  String get labsFractionsOfASetDifferent => 'different';

  @override
  String labsFractionsOfASetCollection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collection: $count counters to place',
      one: 'Collection: 1 counter to place',
      zero: 'Collection: empty',
    );
    return '$_temp0';
  }

  @override
  String get labsFractionsOfASetTopNumber => 'Top number';

  @override
  String labsFractionsOfASetOutOfGroups(int groups) {
    return 'out of $groups equal groups';
  }

  @override
  String get labsFractionsOfASetSame => 'They are the same';

  @override
  String get labsFractionsOfASetYes => 'Yes, it\'s fair';

  @override
  String get labsFractionsOfASetNo => 'No, it\'s not fair';

  @override
  String labsFractionsOfASetRevealFind(int total, int answer, String fraction) {
    return '$fraction of $total is $answer.';
  }

  @override
  String labsFractionsOfASetRevealSteps(
      int total, int groups, int n, int size, int answer) {
    return '$total ÷ $groups = $size, then $n × $size = $answer';
  }

  @override
  String labsFractionsOfASetRevealWhat(
      int total, int chosen, int groups, int n, String fraction) {
    return '$chosen of $total is $fraction: $n of the $groups equal groups.';
  }

  @override
  String labsFractionsOfASetRevealCompare(
      int total, int valueA, int valueB, String fractionA, String fractionB) {
    return '$fractionA of $total is $valueA; $fractionB of $total is $valueB.';
  }

  @override
  String labsFractionsOfASetRevealEqual(int groups, int size) {
    return '$groups trays with $size in each.';
  }

  @override
  String get labsFractionsOfASetCorrect => 'Yes, that\'s correct.';

  @override
  String labsFractionsOfASetFbDivNum(int groups, int n) {
    return 'The bottom number, $groups, says how many equal groups to make. The top number, $n, says how many of those groups to take.';
  }

  @override
  String get labsFractionsOfASetFbTookN =>
      'The fraction is of the whole collection, so take whole groups, not single counters.';

  @override
  String labsFractionsOfASetFbOneGroup(int n) {
    return 'That is one group. The top number says take $n groups, so count them all.';
  }

  @override
  String labsFractionsOfASetFbOtherGroups(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'the $n groups',
      one: 'the group',
    );
    return 'That counts the groups you did not take. Count only $_temp0 the top number asks for.';
  }

  @override
  String get labsFractionsOfASetFbWhole =>
      'That is the whole collection. The fraction is only part of it.';

  @override
  String labsFractionsOfASetFbFindGeneric(int groups, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of them',
      one: 'one of them',
    );
    return 'Make $groups equal groups, then count the counters in $_temp0.';
  }

  @override
  String get labsFractionsOfASetFbObjectCount =>
      'That is the number of chosen counters. The top number counts groups, not counters.';

  @override
  String get labsFractionsOfASetFbGroupSize =>
      'That is how many counters are in one group. The top number counts the chosen groups.';

  @override
  String get labsFractionsOfASetFbNotChosen =>
      'That counts the groups that are not chosen.';

  @override
  String labsFractionsOfASetFbWhatWhole(int groups) {
    return 'That would be all $groups groups: the whole collection.';
  }

  @override
  String labsFractionsOfASetFbWhatGeneric(int groups) {
    return 'Share the counters into $groups equal groups, then count the groups that are chosen.';
  }

  @override
  String labsFractionsOfASetFbBiggerDenominator(
      int total, String fractionA, String fractionB) {
    return 'More equal groups means each group is smaller, so $fractionB of $total is less than $fractionA of $total.';
  }

  @override
  String get labsFractionsOfASetFbSame =>
      'Different numbers of equal groups give different group sizes, so these are not the same.';

  @override
  String get labsFractionsOfASetFbUnequalTrays =>
      'Some trays have different numbers of counters, so the groups are not equal. The trays that differ are outlined. \"Deal one to each tray\" shares fairly.';

  @override
  String get labsFractionsOfASetFbUnequalAccepted =>
      'Look again: two trays have different counts. They are outlined. Equal groups must all be the same size.';

  @override
  String labsFractionsOfASetFbEqualRejected(int size) {
    return 'Every tray has $size counters, so these groups are equal.';
  }

  @override
  String get labsFractionsOfASetNext => 'Next';

  @override
  String get labsFractionsOfASetExploreAgain => 'Explore again';

  @override
  String get labsFractionsOfASetBack => 'Back';

  @override
  String get labsFractionsOfASetStepperIncrease => 'Increase';

  @override
  String get labsFractionsOfASetStepperDecrease => 'Decrease';

  @override
  String labsFractionsOfASetHalves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n halves',
      one: 'one half',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetThirds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n thirds',
      one: 'one third',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetQuarters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n quarters',
      one: 'one quarter',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetFifths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fifths',
      one: 'one fifth',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetSixths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sixths',
      one: 'one sixth',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetEighths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n eighths',
      one: 'one eighth',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetTenths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tenths',
      one: 'one tenth',
    );
    return '$_temp0';
  }

  @override
  String get earlyMathsEntryIntro =>
      'Pick a friendly place to start. Age is only a suggestion, not a level. There is no test, and you can switch at any time.';

  @override
  String get earlyMathsLaneChooserLabel => 'Choose a starting point';

  @override
  String get earlyMathsLanePlayTitle => 'Early Maths Play';

  @override
  String get earlyMathsLanePlayAges => 'Typical ages 4–5 · Reception';

  @override
  String get earlyMathsLaneKs1Title => 'KS1 Maths Foundations';

  @override
  String get earlyMathsLaneKs1Ages => 'Typical ages 5–7 · Years 1–2';

  @override
  String get earlyMathsLaneNotSureTitle => 'I\'m not sure';

  @override
  String get earlyMathsLaneNotSureSubtitle =>
      'No test needed. We\'ll suggest one gentle first step.';

  @override
  String get earlyMathsLaneSwitchNote =>
      'Switching never removes anything your child has already done.';

  @override
  String get earlyMathsActivitiesHeading => 'Activities to try';

  @override
  String get earlyMathsNotSureHeading => 'A gentle first step';

  @override
  String get earlyMathsNotSureBody =>
      'There is no right or wrong choice. Try this one small activity and see how it feels. You can choose a different starting point above whenever you like.';

  @override
  String get earlyMathsPandaScope =>
      'Count out 1 to 3 apples from 5, then say how many are left.';

  @override
  String get earlyMathsAbacusTitle => 'Abacus';

  @override
  String get earlyMathsAbacusScope =>
      'An interactive place-value tool: tap or drag beads to explore hundreds, tens and ones.';

  @override
  String get earlyMathsParentHeading => 'For grown-ups';

  @override
  String get earlyMathsParentCardTitle => 'Parent-led activities';

  @override
  String get earlyMathsParentCardSubtitle =>
      'Short activities to do together. Opens with your parent PIN.';

  @override
  String earlyMathsParentTitlesLine(String titles) {
    return 'Includes: $titles';
  }

  @override
  String get accessibilitySettingsSubtitle =>
      'Adjust for comfort and readability';

  @override
  String get accessibilityReadingSizeSubtitle =>
      'Choose a comfortable reading size';

  @override
  String get accessibilityReadingSizeSmall => 'Small';

  @override
  String get accessibilityReadingSizeDefault => 'Default';

  @override
  String get accessibilityReadingSizeLarge => 'Large';

  @override
  String get accessibilityReduceMotionTitle => 'Reduce Motion';

  @override
  String get accessibilityReduceMotionSubtitle =>
      'Minimise animations and transitions';

  @override
  String get accessibilityQuietStudyModeSubtitle =>
      'Inspired by Nyepi, a Balinese tradition of reflection, stillness and focus — reduces Captain Math and sound cues';

  @override
  String get accessibilitySoundCuesTitle => 'Sound Cues';

  @override
  String get accessibilitySoundCuesSubtitle =>
      'Short, optional sounds for Interactive Labs actions';

  @override
  String onboardingTimeEstimateSeconds(int seconds) {
    return '~$seconds seconds';
  }

  @override
  String get lessonHubSectionTitle => 'Lesson';

  @override
  String get lessonHubCardReason =>
      'Explanations, worked examples and practice';

  @override
  String get lessonReviewPendingLabel =>
      'Draft lesson: awaiting educational review';

  @override
  String get lessonEnglishContentNotice =>
      'This lesson is currently only available in English.';

  @override
  String get lessonObjectivesHeading => 'You will learn to';

  @override
  String get lessonPrerequisitesHeading => 'Before you start';

  @override
  String get lessonKeyPointLabel => 'Key point';

  @override
  String get lessonWorkedExamplesButton => 'Worked examples';

  @override
  String get lessonPracticeButton => 'Practise';

  @override
  String get lessonStudioLinkButton => 'Open activity';

  @override
  String get lessonCompletedLabel => 'Lesson completed';

  @override
  String lessonStepLabel(int number) {
    return 'Step $number';
  }

  @override
  String get lessonAnswerLabel => 'Answer';

  @override
  String get lessonFinishAndPractise => 'Finish lesson and practise';

  @override
  String get lessonBackToLesson => 'Back to lesson';

  @override
  String get lessonPracticeTitle => 'Lesson practice';

  @override
  String lessonPracticeProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get lessonPracticeCheck => 'Check answer';

  @override
  String get lessonPracticeNext => 'Next question';

  @override
  String get lessonPracticeSeeResults => 'See results';

  @override
  String get lessonAnswerCorrect => 'Correct';

  @override
  String lessonAnswerIncorrect(String answer) {
    return 'Not quite. The correct answer is $answer.';
  }

  @override
  String get lessonOptionCorrect => 'Correct answer';

  @override
  String get lessonOptionYourAnswer => 'Your answer';

  @override
  String get lessonExplanationHeading => 'How to work it out';

  @override
  String get lessonPracticeUnavailable =>
      'Practice for this lesson is not available right now.';

  @override
  String get lessonResultsTitle => 'Results';

  @override
  String lessonResultsScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get lessonEvidenceHeading => 'Evidence by objective';

  @override
  String get lessonEvidenceNotAssessed => 'Not assessed yet';

  @override
  String get lessonEvidenceAttempted => 'Started: not enough evidence yet';

  @override
  String get lessonEvidenceDeveloping => 'Developing';

  @override
  String get lessonEvidenceThresholdMet => 'Shown so far';

  @override
  String get lessonEvidenceReassessment => 'Needs another try';

  @override
  String lessonEvidenceCounts(int correct, int counted) {
    return 'Question types answered first time: $correct right out of $counted';
  }

  @override
  String lessonEvidenceThreshold(int groups, int recentCorrect, int window) {
    return 'The threshold is at least $groups different question types right first time, including at least one typed answer, and at least $recentCorrect of the last $window counted answers right. Repeats and near-identical questions only count once.';
  }

  @override
  String lessonPracticeObjective(String objective) {
    return 'Objective: $objective';
  }

  @override
  String get lessonTypedIntegerHint => 'Type a whole number';

  @override
  String get lessonTypedRatioHint => 'Type a ratio, for example 3:4';

  @override
  String get lessonTypedInvalidInteger =>
      'We can\'t read that as a number. Type a number, for example 12.';

  @override
  String get lessonTypedInvalidRatio =>
      'We can\'t read that as a ratio. Type two numbers with a colon between them, for example 3:4.';

  @override
  String get lessonTypedUnitNotAccepted =>
      'Type the number without a unit, for example 12.';

  @override
  String lessonAnswerNotSimplest(String answer) {
    return 'That ratio is equivalent, but it is not in its simplest form. The answer is $answer.';
  }

  @override
  String get lessonEvidenceNote =>
      'Based only on your practice answers, not on reading the lesson.';

  @override
  String lessonEvidenceThresholdRuleV3(
      int structures, int typed, int sessions, int recentCorrect, int window) {
    return 'To reach \"Shown so far\", you need:\n• at least $structures different kinds of question right\n• at least $typed answer typed in, not chosen from a list\n• answers from at least $sessions practice sessions\n• at least $recentCorrect of your last $window counted answers right\nA question counts only the first time you see it, and only if you answer it without help.';
  }

  @override
  String lessonEvidenceStructureCounts(int demonstrated, int attempted) {
    return 'Kinds of question answered correctly: $demonstrated of $attempted tried';
  }

  @override
  String get lessonEvidenceDetailNotAssessed =>
      'None of your answers count towards this yet.';

  @override
  String lessonEvidenceDetailAttempted(int attempted, int required) {
    return 'Your counted answers cover $attempted of the $required kinds of question needed.';
  }

  @override
  String get lessonEvidenceDetailDeveloping =>
      'Some kinds of question still need a correct first try.';

  @override
  String lessonEvidenceDetailThresholdMet(int structures, int sessions) {
    return 'You answered $structures different kinds of question correctly on your first try, across $sessions sessions. This is a check on your answers so far, not a final grade.';
  }

  @override
  String get lessonEvidenceDetailReassessment =>
      'A newer answer, or a changed question, means you need to show this again with new questions.';

  @override
  String get lessonEvidenceAvailableNow => 'New questions for this are ready.';

  @override
  String get lessonEvidenceAvailableNextSession =>
      'New questions for this will be ready next time you practise.';

  @override
  String get lessonEvidenceNoneRemaining =>
      'There are no new questions for this yet. You can still practise, but this status won\'t change until new questions are added.';

  @override
  String lessonEvidenceBankHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count earlier answers on practice questions are kept in your history. They don\'t count towards this objective.',
      one:
          '1 earlier answer on practice questions is kept in your history. It doesn\'t count towards this objective.',
    );
    return '$_temp0';
  }

  @override
  String get lessonEvidenceRatioFoundationsExcluded =>
      'Ratio Foundations activity is shown in Ratio Foundations and does not count here yet.';

  @override
  String get lessonEvidenceNoticeTitle =>
      'We\'ve updated how this lesson checks your progress.';

  @override
  String get lessonEvidenceNoticeBody =>
      'All your answers are kept. Some statuses have been worked out again under the new rules:';

  @override
  String lessonEvidenceNoticeChange(
      String objective, String before, String after) {
    return '$objective: was $before, now $after.';
  }

  @override
  String get lessonEvidenceNoticeWhy =>
      'Why: each kind of question now needs its own correct answer, and answers from other activities no longer count here.';

  @override
  String get lessonEvidenceNoticeWhatChanged => 'What changed?';

  @override
  String get lessonEvidenceNoticeChangeLogV3 =>
      'Each objective now needs different kinds of question, not just different questions.\nA question counts only the first time you see it, and only without help.\nAfter a wrong answer, a new question in a later session can count.\nRatio Foundations activity and the earlier bead questions no longer count here.';

  @override
  String get lessonEvidenceNoticeDismiss => 'Got it';

  @override
  String get lessonPracticeOnlySession =>
      'Practice session: these questions don\'t count towards any objective.';

  @override
  String get lessonPractiseAgain => 'Practise again';

  @override
  String get lessonUnavailable => 'This lesson is not available right now.';

  @override
  String get lessonTypedSignedIntegerHint =>
      'Type a whole number. It can be negative, for example −3, or 0.';

  @override
  String get lessonTypedInvalidSignedInteger =>
      'We can\'t read that as a number. Type digits, with a minus sign in front if the number is negative, for example −3.';

  @override
  String get lessonTypedMakeNegative => 'Make negative';

  @override
  String get lessonTypedMakePositive => 'Make positive';

  @override
  String get lessonObjectiveSupporting =>
      'Supporting idea: taught here, not assessed on its own.';

  @override
  String get lessonNoQuestionsYet =>
      'This lesson has no questions yet, so none of its objectives are assessed. Reading the lesson or using an activity does not count as evidence.';

  @override
  String get lessonHubCardReasonNoQuestions =>
      'Explanations and worked examples (no questions yet)';

  @override
  String get lessonFinishLesson => 'Finish lesson';

  @override
  String lessonTypedWrongVariable(String letter) {
    return 'This question uses the letter $letter. Type the number on its own, or $letter = and the number, for example $letter = −3.';
  }

  @override
  String get lessonTypedNoLetterNeeded =>
      'Type the number on its own, without a letter or an equals sign, for example −3.';

  @override
  String get homeResumeAction => 'Resume';

  @override
  String get homeResumeUnavailable =>
      'This saved session cannot be resumed. No new session was started.';

  @override
  String get homeResumeOnHold =>
      'This saved session includes a question that is being reviewed, so it can\'t be resumed right now. Your saved answers are kept and no new session was started.';

  @override
  String get practiceSaveExit => 'Save & Exit';

  @override
  String get practiceSaveExitBody =>
      'Your checked answers will be saved. You can resume this practice session from Home.';

  @override
  String get availabilityNavTutor => 'Tutor availability';

  @override
  String get availabilityHomeWhatsNewBody =>
      'Practice, interactive maths labs and saved-session resume are available. AI Tutor and Oxford Track are not yet available.';

  @override
  String get availabilityOnboardingTechBadge =>
      'Local practice and saved progress';

  @override
  String get availabilityHomePremiumRequired => 'Not yet available';

  @override
  String get availabilityHomeOxfordTrackSubtitle =>
      'Oxford Track is not yet available. No subscription unlocks it.';

  @override
  String get availabilityTopicsTrackOxfordSub =>
      'Not yet available. No subscription unlocks this track.';

  @override
  String get availabilityTopicsTrackGcseFoundationSub =>
      'A separate Foundation tier is not yet available. Practice offers a shared KS4 question pool.';

  @override
  String get availabilityTopicsTrackGcseHigherSub =>
      'A separate Higher tier is not yet available. Practice offers the same shared KS4 question pool.';

  @override
  String get availabilityTopicsPremiumComingSoon => 'Not yet available';

  @override
  String get availabilityTopicsPremiumLabel => 'NOT YET AVAILABLE';

  @override
  String get availabilityExamPacksCtaSubtitle =>
      'KS2-KS5 practice is available. GCSE tier-specific packs, Oxford Track and AI Tutor are not yet available.';

  @override
  String get availabilityExamPacksIntro =>
      'Choose an available stage practice pool. Separate GCSE tiers, Oxford Track and Tutor Credits are not yet available.';

  @override
  String get availabilityExamPackGcseSubtitle =>
      'Shared KS4 practice pool; not separated or calibrated by GCSE tier.';

  @override
  String get availabilityExamPackTutorCreditsSubtitle =>
      'Not yet available. Credits cannot unlock an AI Tutor.';

  @override
  String get availabilityExamPackTopUp => 'Not yet available';

  @override
  String get availabilityExamPackIncluded => 'Available';

  @override
  String get availabilityTutorCreditComingSoon =>
      'Tutor Credits are not yet available.';

  @override
  String get availabilityUpgradeBody =>
      'No subscription currently unlocks AI Tutor, Oxford Track or separate GCSE tiers. Existing stage practice remains available.';

  @override
  String get availabilityUpgradeTitle => 'Feature availability';

  @override
  String get availabilityExploreTutorConversationsBody =>
      'AI Tutor is not yet available.';

  @override
  String get availabilityTutorTitle => 'AI Tutor - not yet available';

  @override
  String get availabilityTutorBody =>
      'An AI mathematics tutor is not available in this app. The previous conversation screen used preset text, not verified answers. No tips or credits are consumed here. Use Practice, worked material where available, or ask your teacher for help.';

  @override
  String get availabilityGcseFoundationOption =>
      'Foundation option - shared KS4 pool';

  @override
  String get availabilityGcseHigherOption =>
      'Higher option - same shared KS4 pool';

  @override
  String get availabilitySharedPoolNotice =>
      'Both options use the same KS4 questions. They are not separate tier papers or exam-board-calibrated assessments.';

  @override
  String get availabilityExplorePracticeBody =>
      'Practice sessions for your chosen key stage and topics, with a suggested next step based on your recent answers.';

  @override
  String get availabilityOnboardingSupportingStatement =>
      'Practise at your level.\nSee your progress.';

  @override
  String get availabilityHelpTopicPracticeBullet => 'Topic practice history';
}

/// The translations for German, as used in Switzerland (`de_CH`).
class AppLocalizationsDeCh extends AppLocalizationsDe {
  AppLocalizationsDeCh() : super('de_CH');

  @override
  String get navHome => 'Startseite';

  @override
  String get navTopics => 'Themen';

  @override
  String get navPractice => 'Üben';

  @override
  String get navProfile => 'Profil';

  @override
  String get navTutor => 'Tutor';

  @override
  String get navHelp => 'Hilfe';

  @override
  String get topicsSearchHint => 'Themen suchen';

  @override
  String get topicsFilterAll => 'Alle';

  @override
  String get topicsFilterPractice => 'Üben';

  @override
  String get topicsFilterRecommended => 'Empfohlen';

  @override
  String get topicsFilterOxfordTrack => 'Oxford-Track';

  @override
  String get topicsFilterGcse => 'GCSE';

  @override
  String get topicsFilterMore => 'Mehr';

  @override
  String get topicsSelectTrack => 'Lernpfad wählen';

  @override
  String get topicsTrackStandard => 'Standard';

  @override
  String get topicsTrackStandardSub => 'Ausgewogener Lehrplan';

  @override
  String get topicsTrackGcseFoundation => 'GCSE Foundation';

  @override
  String get topicsTrackGcseFoundationSub => 'Grundlagen sicher beherrschen';

  @override
  String get topicsTrackGcseHigher => 'GCSE Higher';

  @override
  String get topicsTrackGcseHigherSub => 'Anspruchsvollere Inhalte';

  @override
  String get topicsTrackOxford => 'Oxford-Track';

  @override
  String get topicsTrackOxfordSub => 'Vertiefung und Herausforderung';

  @override
  String get topicsPremiumComingSoon => 'Premium-Funktion';

  @override
  String get topicsPremiumLabel => 'PREMIUM';

  @override
  String get practiceChooseMode => 'Übungsmodus wählen';

  @override
  String get practiceModeLabel => 'Modus';

  @override
  String get practiceQuestionsLabel => 'Fragen';

  @override
  String get practiceStartButton => 'Übung starten';

  @override
  String get practiceModeQuickStart => 'Schnellstart';

  @override
  String get practiceModeQuickStartSub =>
      'Direkt mit einer kurzen Übung beginnen';

  @override
  String get practiceModeTopicDrill => 'Thementraining';

  @override
  String get practiceModeTopicDrillSub => 'Ein Thema gezielt üben';

  @override
  String get practiceModeTimedChallenge => 'Zeit-Challenge';

  @override
  String get practiceModeTimedChallengeSub => 'Gegen die Uhr üben';

  @override
  String get practiceModeExamSimulator => 'Prüfungssimulator';

  @override
  String get practiceModeExamSimulatorSub =>
      'Eine Prüfungssituation simulieren';

  @override
  String practiceModeExamSimulatorSubFor(String examLabel) {
    return 'Probeprüfung im Stil von $examLabel';
  }

  @override
  String get practiceExamSimulatorSelectPrompt =>
      'Wähle eine Prüfung, um zu beginnen';

  @override
  String get practiceSelectExamLabel => 'PRÜFUNG WÄHLEN';

  @override
  String get practiceExamSwissGymnasium => 'Gymnasium (Schweiz)';

  @override
  String get practiceExamEntranceExamPrep =>
      'Vorbereitung auf Aufnahmeprüfungen';

  @override
  String get entranceExamHubTitle => 'Vorbereitung auf die Aufnahmepruefung';

  @override
  String get entranceExamHubIntro =>
      'Übung für Aufnahmeprüfungen englischer Privatschulen (Independent Schools), getrennt vom GCSE-Prüfungssimulator – konzipiert für die Altersgruppe 11+ und bewertet, indem du deinen eigenen Lösungsweg mit einer Musterlösung vergleichst, nicht per Multiple-Choice.';

  @override
  String get entranceExamDisclaimerHeading =>
      'Nicht verbunden mit einer Schule oder Pruefungsbehoerde';

  @override
  String get entranceExamAgeBandLabel => 'Altersgruppe';

  @override
  String get entranceExamDurationLabel => 'Dauer';

  @override
  String get entranceExamCalculatorLabel => 'Taschenrechner';

  @override
  String get entranceExamCalculatorNone => 'Nicht erlaubt';

  @override
  String get entranceExamCalculatorAllowed => 'Erlaubt';

  @override
  String get entranceExamCalculatorAllowedNonScientific =>
      'Erlaubt (nicht wissenschaftlich)';

  @override
  String entranceExamDurationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get entranceExamModePracticeBySkillTitle => 'Übung nach Themenbereich';

  @override
  String get entranceExamModePracticeBySkillSub =>
      'Bearbeite Aufgaben, die nach Themenbereich gruppiert sind, mit Loesungswegen zum Vergleichen.';

  @override
  String get entranceExamModeReviewMethodsTitle => 'Loesungswege ueberpruefen';

  @override
  String get entranceExamModeReviewMethodsSub =>
      'Sieh dir den vollstaendigen Loesungsweg jeder verfuegbaren Aufgabe noch einmal an — ohne Zeitlimit, ohne Bewertung.';

  @override
  String get entranceExamModeUntimedPaperTitle => 'Prüfung ohne Zeitlimit';

  @override
  String get entranceExamModeUntimedPaperSub =>
      'Bearbeite die vollständige Prüfung ohne Zeitlimit.';

  @override
  String get entranceExamModeTimedMockTitle =>
      'Zeitlich begrenzte Probepruefung';

  @override
  String get entranceExamModeTimedMockSub =>
      'Bearbeite die vollständige Prüfung unter echten Prüfungsbedingungen mit Zeitlimit.';

  @override
  String get entranceExamModeScholarshipChallengeTitle =>
      'Stipendium-Herausforderung';

  @override
  String get entranceExamModeScholarshipChallengeSub =>
      'Eine anspruchsvollere Prüfung für Kandidatinnen und Kandidaten auf Stipendiumsniveau.';

  @override
  String entranceExamModeLockedFullPaperReason(int declared, int authored) {
    return 'Wird freigeschaltet, sobald die vollständige Prüfung mit $declared Aufgaben bereit ist – bisher sind $authored verfasst.';
  }

  @override
  String get entranceExamModeLockedScholarshipReason =>
      'Dieses Paket ist auf Grundniveau — die Stipendium-Herausforderung braucht ein Paket auf Stipendiumsniveau.';

  @override
  String get entranceExamModeLockedBadge => 'Demnächst';

  @override
  String get entranceExamSkillPickerTitle => 'Themenbereich wählen';

  @override
  String entranceExamSkillQuestionCountLabel(int count) {
    return '$count Aufgaben verfügbar';
  }

  @override
  String get entranceExamSkillNumberFluency => 'Rechenfertigkeit';

  @override
  String get entranceExamSkillFractionsAndPercentages => 'Brüche & Prozente';

  @override
  String get entranceExamSkillRatioAndProportion => 'Verhältnis & Proportion';

  @override
  String get entranceExamSkillAlgebraicReasoning => 'Algebraisches Denken';

  @override
  String get entranceExamSkillShapeAndSpace => 'Form & Raum';

  @override
  String get entranceExamSkillDataAndLogic => 'Daten & Logik';

  @override
  String entranceExamQuestionOf(int current, int total) {
    return 'Aufgabe $current von $total';
  }

  @override
  String get entranceExamRevealMethodButton => 'Loesungsweg anzeigen';

  @override
  String get entranceExamMethodMarkPrompt =>
      'Vergleiche dies mit deinem eigenen Loesungsweg. Was passt am besten zu dem, was du geschrieben hast?';

  @override
  String get entranceExamMethodMarkCorrect =>
      'Richtig — vollstaendiger Loesungsweg gezeigt';

  @override
  String get entranceExamMethodMarkSlip => 'Loesungsweg richtig, ein Fehler';

  @override
  String get entranceExamMethodMarkPartial => 'Teilweise Begruendung';

  @override
  String get entranceExamMethodMarkUnsupported =>
      'Nur Antwort, kein Loesungsweg';

  @override
  String get entranceExamMethodMarkBlank => 'Ich habe das nicht versucht';

  @override
  String get entranceExamNextQuestionButton => 'Naechste Aufgabe';

  @override
  String get entranceExamSessionCompleteTitle => 'Übung abgeschlossen';

  @override
  String entranceExamSessionEstimatedMarks(String marks, int total) {
    return 'Geschaetzte Punkte: $marks / $total';
  }

  @override
  String get entranceExamSessionEstimatedMarksNote =>
      'Eine Schaetzung aus deiner eigenen Selbstbewertung, kein offizielles Bewertungsschema — siehe die Hinweise unter jeder Aufgabe.';

  @override
  String get entranceExamReviewTitle => 'Loesungswege ueberpruefen';

  @override
  String get entranceExamNoHandwritingNote =>
      'Diese App liest oder bewertet deinen handschriftlichen Loesungsweg niemals — du vergleichst ihn selbst mit dem gezeigten Loesungsweg.';

  @override
  String get practiceExit => 'Beenden';

  @override
  String practiceQuestionOf(int current) {
    return 'Frage $current';
  }

  @override
  String get practiceMixedReview => 'Gemischte Wiederholung';

  @override
  String get practiceExplanation => 'Erklärung';

  @override
  String get practiceCheckAnswer => 'Antwort prüfen';

  @override
  String get practiceNextQuestion => 'Nächste Frage';

  @override
  String get practiceFinishSession => 'Übung abschliessen';

  @override
  String get tutorBotName => 'TutorBot';

  @override
  String get tutorBotSubtitle =>
      'Tipps, Erklärungen und Schritt-für-Schritt-Begleitung.';

  @override
  String tutorFreeTipsLeft(int count) {
    return 'Kostenlose Tipps heute übrig: $count';
  }

  @override
  String get tutorChipExplain => 'Erkläre das';

  @override
  String get tutorChipHint => 'Gib mir einen Tipp';

  @override
  String get tutorChipSteps => 'Schritt für Schritt';

  @override
  String get tutorChipCheckMistake => 'Prüfe meinen Fehler';

  @override
  String get tutorInputHint => 'Frage den Tutor';

  @override
  String get tutorNeedMoreHelp => 'Brauchst du mehr Hilfe?';

  @override
  String get tutorUnlockDeeper =>
      'Tiefergehende Erklärungen – jetzt mit Premium freischalten.';

  @override
  String get tutorBuyCredits => 'Credits kaufen';

  @override
  String get tutorViewPacks => 'Pakete anzeigen';

  @override
  String get profileSettingsLabel => 'Einstellungen';

  @override
  String get profileAppearance => 'Darstellung';

  @override
  String get profileAppearanceSub => 'Passe das Erscheinungsbild an';

  @override
  String get profileAccessibility => 'Barrierefreiheit';

  @override
  String get profileAccessibilitySub => 'Bewegung und Textgrösse anpassen';

  @override
  String get profileSubscription => 'Abonnement';

  @override
  String get profileSubscriptionSub => 'Verwalte deinen Tarif';

  @override
  String get profileCurriculumSettings => 'Lehrplan';

  @override
  String get profileCurriculumSettingsSub => 'Wähle deinen Lernpfad';

  @override
  String get profilePrivacyData => 'Datenschutz und Daten';

  @override
  String get profilePrivacyDataSub => 'Verwalte deine lokalen Daten';

  @override
  String get profileSignOut => 'Abmelden';

  @override
  String get profileSignOutSub => 'Von diesem Gerät abmelden';

  @override
  String profileVersionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get profileCopyright => '© QuantumLab Intelligence';

  @override
  String get profileHeaderTitle => 'Profil';

  @override
  String get profileHeaderSubtitle => 'Einstellungen & Lernprofil.';

  @override
  String get profilePreferredDisplayName => 'Bevorzugter Anzeigename';

  @override
  String get profilePreferredDisplayNameNotSet => 'Nicht festgelegt';

  @override
  String get profileChangeDisplayName => 'Anzeigename ändern';

  @override
  String get profileGreetingPreview => 'Vorschau der Begrüssung';

  @override
  String get profileSwitchLearner => 'Lernende Person wechseln';

  @override
  String get profileDisplayNameDialogHint => 'z. B. Sam oder ein Spitzname';

  @override
  String get whoIsLearningTitle => 'Wer lernt heute?';

  @override
  String get whoIsLearningAddLearner => 'Lernende Person hinzufügen';

  @override
  String get whoIsLearningAddLearnerHint => 'Name der lernenden Person';

  @override
  String homeLearningAsLabel(String name) {
    return 'Lernt als: $name';
  }

  @override
  String get homeSwitchLearnerAction => 'Wechseln';

  @override
  String get helpHeaderTitle => 'Hilfe';

  @override
  String get helpHeaderSubtitle => 'Antworten und Unterstützung';

  @override
  String get helpFaqTitle => 'Häufig gestellte Fragen';

  @override
  String get helpFaq1Q => 'Wie starte ich eine Übung?';

  @override
  String get helpFaq1A =>
      'Wähle ein Thema oder einen Übungsmodus und tippe auf Übung starten.';

  @override
  String get helpFaq2Q => 'Wie funktioniert der Tutor?';

  @override
  String get helpFaq2A =>
      'Der Tutor bietet Tipps und Erklärungen für deine aktuelle Frage.';

  @override
  String get helpFaq3Q => 'Wo werden meine Daten gespeichert?';

  @override
  String get helpFaq3A =>
      'Derzeit unterstützt jede Installation ein Lernprofil. Learning Analytics und Fortschrittsberichte sind über Mehr oder Profil erreichbar.';

  @override
  String get helpFaq4Q => 'Wie kann ich die Sprache ändern?';

  @override
  String get helpFaq4A =>
      'Öffne dein Profil und wähle die Spracheinstellungen.';

  @override
  String get helpContactTitle => 'Kontakt';

  @override
  String get helpContactIntro => 'Brauchst du weitere Hilfe? Kontaktiere uns.';

  @override
  String get helpContactEmail => 'E-Mail-Support';

  @override
  String get helpPrivacyTitle => 'Datenschutz';

  @override
  String get helpPrivacyHeadline =>
      'Deine Daten bleiben unter deiner Kontrolle.';

  @override
  String get helpPrivacyBullet1 =>
      'Lokale Speicherung für Einstellungen und Fortschritt';

  @override
  String get helpPrivacyBullet2 =>
      'Keine Weitergabe deiner Daten ohne deine Zustimmung';

  @override
  String get helpPrivacyBullet3 => 'Learning Analytics verfügbar';

  @override
  String get helpPrivacyBullet4 => 'Elternwerkzeuge sind PIN-geschützt';

  @override
  String get helpTermsTitle => 'Nutzungsbedingungen';

  @override
  String get helpTermsBody =>
      'Kostenlos für Lernende und Eltern. Mit der Nutzung von Math Intelligence stimmst du unseren Nutzungsbedingungen zu. Für den Standardzugang ist keine Zahlung erforderlich.';

  @override
  String get helpParentalTitle => 'Learning Analytics';

  @override
  String get helpParentalHeadline =>
      'Fortschritt verstehen, Lernlücken erkennen und den nächsten Schritt unterstützen.';

  @override
  String get helpParentalBullet1 => 'Fortschrittsübersicht';

  @override
  String get helpParentalBullet2 => 'Themenbeherrschung';

  @override
  String get helpParentalBullet3 => 'Lerntrends';

  @override
  String get helpParentalBullet4 => 'Empfohlene Übungen';

  @override
  String get helpReportButton => 'Problem melden';

  @override
  String get helpFooter =>
      'Minimale Daten. Keine Werbung. Learning Analytics verfügbar.';

  @override
  String get swissChooseLanguage => 'Schweiz · Sprache wählen';

  @override
  String get tutorChipDeepExplanation => 'Ausführliche Erklärung';

  @override
  String get tutorChipStepByStep => 'Schrittweise Lösung';

  @override
  String get tutorChipMistakeAnalysis => 'Fehleranalyse';

  @override
  String get tutorCreditBadge => '1 Credit';

  @override
  String tutorCreditBalance(int count) {
    return '$count Credits';
  }

  @override
  String get tutorProLabel => 'Premium';

  @override
  String get tutorExhaustedTitle => 'Kostenlose Tipps aufgebraucht';

  @override
  String get tutorExhaustedBody =>
      'Kaufe Credits, um weitere Tutor-Unterstützung zu erhalten.';

  @override
  String get tutorCreditRequired => 'Credit erforderlich';

  @override
  String get tutorPracticeContextLabel => 'Übt';

  @override
  String get tutorContextHint => 'Hinweis';

  @override
  String get tutorContextExplain => 'Erklärung';

  @override
  String homeGreetingMorningNamed(String name) {
    return 'Guten Morgen, $name';
  }

  @override
  String get homeGreetingMorningDefault => 'Guten Morgen';

  @override
  String homeGreetingAfternoonNamed(String name) {
    return 'Guten Tag, $name';
  }

  @override
  String get homeGreetingAfternoonDefault => 'Guten Tag';

  @override
  String homeGreetingEveningNamed(String name) {
    return 'Guten Abend, $name';
  }

  @override
  String get homeGreetingEveningDefault => 'Guten Abend';

  @override
  String homeGreetingNightNamed(String name) {
    return 'Willkommen zurück, $name';
  }

  @override
  String get homeGreetingNightDefault => 'Willkommen zurück';

  @override
  String get homeStreakGoalMessage => '· Noch 10 Minuten bis zum Serienziel';

  @override
  String get homeSectionContinueLearning => 'Weiterlernen';

  @override
  String get homeViewAll => 'Alle anzeigen';

  @override
  String get homeSectionProgress => 'Fortschritt';

  @override
  String get homeStreakHeader => 'Serie';

  @override
  String get homeStreakFirstDay => 'Erster Tag deiner Serie';

  @override
  String get homeThisWeekHeader => 'Diese Woche';

  @override
  String get homeDaysActive => 'Aktive Tage';

  @override
  String get homeSectionAchievements => 'Erfolge';

  @override
  String get homeAchievementStreakTitle => 'Wöchentliche Serie erreicht!';

  @override
  String get homeAchievementStreakSubtitle => '7 Tage in Folge geübt';

  @override
  String get homeAchievementStreakLocked =>
      'Erreiche eine 7-Tage-Serie, um dies freizuschalten';

  @override
  String get homeSectionOxfordTrack => 'Oxford-Track';

  @override
  String get homePremiumRequired => 'PREMIUM ERFORDERLICH';

  @override
  String get homeOxfordTrackSubtitle =>
      'Vertiefung, anspruchsvolle Aufgaben & Wettbewerbsmathematik';

  @override
  String get homeSectionLearningPaths => 'Lernpfade';

  @override
  String get homeSectionExamPacks => 'Prüfungspakete';

  @override
  String get homeExamPacksSubtitle => 'Gezielte Prüfungsvorbereitung';

  @override
  String get homeViewExamPacks => 'Prüfungspakete ansehen';

  @override
  String get homeStartPracticeSession => 'Übungssession starten';

  @override
  String get onboardingWelcomeTitle =>
      'Mathematisches Denken entwickeln.\nPotenzial entfalten.';

  @override
  String get onboardingWelcomeSubtitle =>
      'Personalisiertes Lernen. Messbarer Fortschritt.';

  @override
  String get onboardingWhoLabel => 'WER NUTZT DIE APP?';

  @override
  String get onboardingStudentLabel => 'Ich bin Lernende oder Lernender';

  @override
  String get onboardingStudentSub =>
      'Übe Mathematik mit einem Lernweg, der auf dich ausgerichtet ist.';

  @override
  String get onboardingParentLabel => 'Ich unterstütze eine lernende Person';

  @override
  String get onboardingParentSub =>
      'Begleite jeden Schritt ihrer mathematischen Entwicklung.';

  @override
  String get onboardingTeacherLabel => 'Ich bin Lehrperson';

  @override
  String get onboardingTeacherSub =>
      'Verfolge den Fortschritt und weise deinen Lernenden Übungen zu.';

  @override
  String get onboardingSelectError => 'Bitte wähle eine Option';

  @override
  String get onboardingSignInPrompt => 'Hast du bereits ein Konto?';

  @override
  String get onboardingSignIn => 'Anmelden';

  @override
  String get onboardingGuestMode => 'Gastmodus';

  @override
  String get onboardingGuestModeSub =>
      'Probiere eine eingeschränkte Übungseinheit aus.';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get onboardingFooter =>
      'Minimale Daten. Keine Werbung. Learning Analytics verfügbar.';

  @override
  String get onboardingAccessibilityTitle => 'Angenehm lesbar gestalten';

  @override
  String get onboardingAccessibilitySub =>
      'Du kannst dies jederzeit in den Einstellungen ändern.';

  @override
  String get onboardingStageTitle =>
      'Auf welcher Stufe befindet sich der Schüler?';

  @override
  String get onboardingStageSub =>
      'Wir passen den Inhalt auf das richtige Niveau an';

  @override
  String get onboardingStageTitleParent => 'Niveau der lernenden Person wählen';

  @override
  String get onboardingStageSubParent =>
      'Wir passen die Inhalte an das aktuelle Niveau an.';

  @override
  String get onboardingStageCount => '4';

  @override
  String get onboardingStage1Label => 'KS2 (Year 3–6, England)';

  @override
  String get onboardingStage1Sub => 'Grundschulmathematik';

  @override
  String get onboardingStage2Label => 'KS3 (Year 7–9, England)';

  @override
  String get onboardingStage2Sub => 'Weiterführende Mathematik';

  @override
  String get onboardingStage3Label => 'KS4 GCSE (Year 10–11, England)';

  @override
  String get onboardingStage3Sub => 'Vorbereitung auf GCSE Mathematik';

  @override
  String get onboardingStage4Label => 'KS5 (Year 12–13, England)';

  @override
  String get onboardingStage4Sub => 'Höhere Mathematik';

  @override
  String get onboardingGoalTitle => 'Was ist das Ziel?';

  @override
  String get onboardingGoalSub => 'Wähle den Lernfokus';

  @override
  String get onboardingGoalTitleParent => 'Wie möchtest du unterstützen?';

  @override
  String get onboardingGoalSubParent =>
      'Wähle den passenden Unterstützungsschwerpunkt.';

  @override
  String get onboardingGoal1Label => 'Selbstvertrauen aufbauen';

  @override
  String get onboardingGoal1Sub =>
      'Ruhiges Üben ohne Druck, in deinem eigenen Tempo';

  @override
  String get onboardingGoal2Label => 'Schulmathematik verbessern';

  @override
  String get onboardingGoal2Sub =>
      'Alltägliche Themen aus dem Unterricht festigen';

  @override
  String get onboardingGoal3Label => 'Auf Prüfungen vorbereiten';

  @override
  String get onboardingGoal3Sub =>
      'Gezieltes GCSE-Training und Übungssets mit Zeitlimit';

  @override
  String get onboardingGoal4Label => 'Mich herausfordern';

  @override
  String get onboardingGoal4Sub =>
      'Anspruchsvolle Aufgaben und fortgeschrittene Probleme';

  @override
  String get onboardingParentGoal1Label =>
      'Mathematisches Selbstvertrauen stärken';

  @override
  String get onboardingParentGoal1Sub =>
      'Ruhiges, regelmässiges Üben im eigenen Tempo unterstützen.';

  @override
  String get onboardingParentGoal2Label => 'Lernlücken erkennen';

  @override
  String get onboardingParentGoal2Sub =>
      'Themen finden, die zusätzliche Aufmerksamkeit brauchen.';

  @override
  String get onboardingParentGoal3Label => 'Fortschritt über Zeit verfolgen';

  @override
  String get onboardingParentGoal3Sub =>
      'Entwicklung und Regelmässigkeit anhand abgeschlossener Übungen sehen.';

  @override
  String get onboardingParentGoal4Label => 'Prüfungsvorbereitung unterstützen';

  @override
  String get onboardingParentGoal4Sub =>
      'Revision und Übung für kommende Prüfungen begleiten.';

  @override
  String get onboardingGoalTitleTeacher =>
      'Wie möchtest du Math Intelligence nutzen?';

  @override
  String get onboardingGoalSubTeacher => 'Wähle den Fokus für deine Klasse.';

  @override
  String get onboardingTeacherGoal1Label => 'Fortschritt der Klasse verfolgen';

  @override
  String get onboardingTeacherGoal1Sub =>
      'Sieh, wie sich deine Lernenden über die Zeit entwickeln.';

  @override
  String get onboardingTeacherGoal2Label => 'Übungen zuweisen';

  @override
  String get onboardingTeacherGoal2Sub =>
      'Lege gezielte Übungssets für deine Lernenden fest.';

  @override
  String get onboardingTeacherGoal3Label => 'Prüfungsvorbereitung';

  @override
  String get onboardingTeacherGoal3Sub =>
      'Unterstütze die Prüfungsvorbereitung mit gezielten Übungssets.';

  @override
  String get onboardingTeacherGoal4Label => 'Lehrplan erkunden';

  @override
  String get onboardingTeacherGoal4Sub =>
      'Durchstöbere Themen und Musterlösungen, bevor du sie zuweist.';

  @override
  String get onboardingProfileTitle => 'Speichere deinen Fortschritt';

  @override
  String get onboardingProfileSub =>
      'Optional – du kannst dies jederzeit später in deinem Profil ändern.';

  @override
  String get onboardingDisplayNameLabel => 'Wie sollen wir dich nennen?';

  @override
  String get onboardingDisplayNameSub =>
      'Ein Spitzname reicht – das ist nur für deine Begrüssung.';

  @override
  String get onboardingDisplayNameHint => 'z. B. Alex';

  @override
  String get onboardingLearnerNameLabel =>
      'Wie sollen wir deine lernende Person nennen?';

  @override
  String get onboardingLearnerNameSub => 'Personalisiert die Maths Journey.';

  @override
  String get onboardingLearnerNameHint => 'z. B. Alex';

  @override
  String get onboardingRelationshipLabel =>
      'Deine Beziehung zur lernenden Person';

  @override
  String get onboardingRelationshipParent => 'Elternteil';

  @override
  String get onboardingRelationshipGuardian => 'Erziehungsberechtigte/r';

  @override
  String get onboardingRelationshipGrandparent => 'Grosselternteil';

  @override
  String get onboardingRelationshipTutor => 'Tutor/in';

  @override
  String get onboardingRelationshipOther => 'Anderes Familienmitglied';

  @override
  String get onboardingParentEmailLabel =>
      'E-Mail der unterstützenden Person (optional)';

  @override
  String get onboardingParentEmailHint => 'name@example.com';

  @override
  String get onboardingParentEmailSub =>
      'Wird zur Kontoklarheit lokal auf diesem Gerät gespeichert.';

  @override
  String get onboardingPrivacyNote =>
      'Profildaten bleiben lokal. Für diese Version wird keine Cloud-Synchronisierung versprochen.';

  @override
  String get onboardingStartLearning => 'Lernen beginnen';

  @override
  String get onboardingSkipEmail => 'Vorerst überspringen';

  @override
  String get appearanceLanguageTitle => 'Sprache';

  @override
  String get appearanceLanguageSub => 'App-Anzeigesprache';

  @override
  String get upgradeTitle => 'Premium freischalten';

  @override
  String get upgradeBody =>
      'Schalte Premium-Funktionen mit einem Abonnement frei.';

  @override
  String get upgradeViewPacks => 'Prüfungspakete ansehen';

  @override
  String get upgradeMaybeLater => 'Vielleicht später';

  @override
  String get termsTitle => 'Nutzungsbedingungen';

  @override
  String get termsSub => 'Bitte vor der Nutzung lesen';

  @override
  String get tutorCreditComingSoon => 'In Prüfungspaketen verfügbar.';

  @override
  String get upgradeWhatsIncluded => 'Das ist enthalten';

  @override
  String get upgradeBenefit1Title => 'Unbegrenzter KI-Tutor';

  @override
  String get upgradeBenefit1Sub =>
      'Stelle unbegrenzt Fragen, erhalte Schritt-für-Schritt-Erklärungen und persönliche Hinweise ohne Kreditlimit.';

  @override
  String get upgradeBenefit2Title => 'Track im Oxford-Stil';

  @override
  String get upgradeBenefit2Sub =>
      'Strukturierter Track im Oxford-Stil mit kuratierten Aufgabensets und geführtem Fortschritt von KS3 bis A-Level (englischer Lehrplan).';

  @override
  String get upgradeBenefit3Title => 'Learning Analytics';

  @override
  String get upgradeBenefit3Sub =>
      'Verfolge deinen Fortschritt mit detaillierten Leistungsdiagrammen, Schwächenerkennung und personalisierten Lernempfehlungen.';

  @override
  String get upgradeComingSoonLabel => 'In Premium enthalten';

  @override
  String get upgradeComingSoon1 => 'Monatliche & jährliche Abonnementpläne';

  @override
  String get upgradeComingSoon2 => 'Familienkonten mit mehreren Profilen';

  @override
  String get upgradeComingSoon3 =>
      'Tägliche Serien-Erinnerungen & Push-Benachrichtigungen';

  @override
  String get upgradeComingSoon4 => 'Erfolge und Meilensteinbelohnungen';

  @override
  String get upgradeJoinEarlyAccess => 'Jetzt vormerken';

  @override
  String get upgradeEarlyAccessSnackbar =>
      'Wir benachrichtigen dich, sobald Premium verfügbar ist.';

  @override
  String get profileAboutLabel => 'Über die App';

  @override
  String get profileReleaseNotes => 'Versionshinweise';

  @override
  String get tutorEmptyTitle => 'Noch keine Nachrichten';

  @override
  String get tutorEmptySubtitle =>
      'Stelle eine Frage zu einem beliebigen Thema und dein KI-Tutor hilft dir Schritt für Schritt.';

  @override
  String get homeStreakDays => '5 Tage in Folge';

  @override
  String get homeAchievementUnlocked => 'Freigeschaltet';

  @override
  String get homeBadgeLocked => 'Gesperrt';

  @override
  String get homeWhatsNewTitle => 'Neu in v1.0';

  @override
  String get homeWhatsNewBody =>
      'KI-Tutor, Oxford-Track und GCSE-Prüfungspakete sind jetzt verfügbar.';

  @override
  String get homeDailyGoalTitle => 'Tagesziel';

  @override
  String get homeDailyGoalSubtitle => 'Löse heute 15 Aufgaben';

  @override
  String homeDailyGoalProgress(int completed, int target) {
    return '$completed / $target abgeschlossen';
  }

  @override
  String get tutorHowItWorksTitle => 'So funktioniert der Tutor';

  @override
  String get tutorHowItWorksStep1Title => 'Stell eine Frage';

  @override
  String get tutorHowItWorksStep1Sub =>
      'Tippe eine Matheaufgabe ein oder wähle oben eine Schnellaktion.';

  @override
  String get tutorHowItWorksStep2Title =>
      'Schritt-für-Schritt-Antwort erhalten';

  @override
  String get tutorHowItWorksStep2Sub =>
      'Die KI erklärt die Lösung so, dass du jeden Schritt verstehst.';

  @override
  String get tutorHowItWorksStep3Title => 'Wende es an';

  @override
  String get tutorHowItWorksStep3Sub =>
      'Geh zur Übungsseite und wende das Gelernte an.';

  @override
  String get practiceSummaryTitle => 'Sitzung abgeschlossen';

  @override
  String practiceSummaryAccuracy(int percent) {
    return '$percent% Genauigkeit';
  }

  @override
  String practiceSummaryCorrect(int correct, int total) {
    return '$correct / $total richtig';
  }

  @override
  String get practiceSummaryEncouragement =>
      'Gut gemacht. Regelmässiges Üben bringt dauerhaften Fortschritt.';

  @override
  String get practiceSummaryClose => 'Zurück zur Übung';

  @override
  String get helpFeatureRequestButton => 'Funktion anfragen';

  @override
  String get helpFeatureRequestSnackbar =>
      'Funktionsanfragen kommen bald — danke für dein Interesse!';

  @override
  String get helpReportSnackbar =>
      'Danke für deine Meldung! Wir schauen es uns bald an.';

  @override
  String get mentalMathVaultTitle => 'Kopfrechnen-Tresor';

  @override
  String get mentalMathVaultSubtitle => 'Lerne starke Rechentricks';

  @override
  String get homeFormulaLibraryTitle => 'Formelsammlung';

  @override
  String get homeFormulaLibrarySubtitle =>
      'Schnellübersicht der wichtigsten Mathematikformeln';

  @override
  String get comingSoon => 'Demnächst';

  @override
  String get dailyBrainTeaser => 'Tägliches Zahlenrätsel';

  @override
  String get revealAnswer => 'Antwort zeigen';

  @override
  String get captainNumberFuel => 'Captain Numbers Energie';

  @override
  String get dailyMissionTitle => 'Captain Number braucht Energie!';

  @override
  String get dailyMissionSubtitle => 'Löse 5 Aufgaben für die heutige Mission.';

  @override
  String get workedExample => 'Gelöstes Beispiel';

  @override
  String get practiceExample => 'Übungsbeispiel';

  @override
  String get loading => 'Wird geladen...';

  @override
  String get practiceNoQuestions => 'Es sind keine Übungsaufgaben verfügbar.';

  @override
  String get practiceTopicDrillEmpty =>
      'Für dieses Thema gibt es auf dieser Stufe noch keine Aufgaben. Versuche ein anderes Thema oder eine andere Stufe.';

  @override
  String get practiceUnavailableTitle =>
      'Dieser Übungsbereich ist noch nicht verfügbar.';

  @override
  String get practiceUnavailableAction => 'Ein anderes Thema wählen';

  @override
  String get practiceEnglishContentNotice =>
      'Übungsfragen sind derzeit nur auf Englisch verfügbar.';

  @override
  String practiceTopicUnavailableForStage(
      String topic, String stage, String stages) {
    return '$topic ist für $stage noch nicht verfügbar – versuche $stages.';
  }

  @override
  String practiceTopicUnavailableEverywhere(String topic) {
    return '$topic ist noch in keiner Stufe zum Üben verfügbar.';
  }

  @override
  String get topicHubSubtitle =>
      'Sieh, was du mit diesem Thema wirklich tun kannst';

  @override
  String get topicHubStageLabel => 'Stufe';

  @override
  String get topicHubSectionPractise => 'Üben';

  @override
  String get topicHubSectionLearn => 'Lernen';

  @override
  String get topicHubSectionExplore => 'Entdecken';

  @override
  String topicHubNoActivities(String stage) {
    return 'Für dieses Thema gibt es bei $stage noch keine Aktivitäten.';
  }

  @override
  String get ratioFoundationsHubCardTitle =>
      'Grundlagen: Verhältnisse skalieren';

  @override
  String get ratioFoundationsHubCardReason =>
      'Gleichwertige Verhältnisse erkennen, dann geführt und selbstständig üben, beide Teile gleichmässig zu skalieren.';

  @override
  String get ratioFoundationsScreenTitle =>
      'Grundlagen: Verhältnisse skalieren';

  @override
  String get ratioFoundationsRungRecognise => 'Erkennen';

  @override
  String get ratioFoundationsRungGuided => 'Geführtes Üben';

  @override
  String get ratioFoundationsRungFluency => 'Automatisieren';

  @override
  String get ratioFoundationsShowHint => 'Tipp anzeigen';

  @override
  String get ratioFoundationsHideHint => 'Tipp ausblenden';

  @override
  String get ratioFoundationsCorrect => 'Richtig!';

  @override
  String get ratioFoundationsIncorrect => 'Nicht ganz';

  @override
  String get ratioFoundationsContinue => 'Weiter';

  @override
  String get ratioFoundationsNextItem => 'Nächste Aufgabe';

  @override
  String ratioFoundationsFluencyProgress(int correct, int target) {
    return 'Bisher $correct von $target Übungsaufgaben richtig';
  }

  @override
  String get ratioFoundationsCompletionTitle =>
      'Grundlagen zum Skalieren von Verhältnissen abgeschlossen.';

  @override
  String get ratioFoundationsCompletionBody =>
      'Weitere Lerneinheiten zu Verhältnissen folgen bald.';

  @override
  String get mascotGreeting => 'Bereit für neue Mathe-Energie?';

  @override
  String get mascotThinking => 'Nimm dir Zeit und denk gut nach!';

  @override
  String get mascotSuccess => 'Stark gerechnet! Energie hinzugefügt.';

  @override
  String get mascotEncouragement => 'Gut versucht. Die nächste schaffst du!';

  @override
  String get mascotLevelUp => 'Mission aufgeladen! Captain Number ist bereit!';

  @override
  String get homeTopicFractionsTitle => 'Brüche und Prozente';

  @override
  String get homeTopicFractionsSubtitle => 'Grundlagen und Umwandlungen';

  @override
  String get homeTopicAlgebraTitle => 'Algebra-Grundlagen';

  @override
  String get homeTopicAlgebraSubtitle => 'Gleichungen und Variablen';

  @override
  String get homeTopicStatisticsTitle => 'Statistik und Wahrscheinlichkeit';

  @override
  String get homeTopicStatisticsSubtitle => 'Daten und Zufall';

  @override
  String get homeLearningFractionsTitle => 'Brüche';

  @override
  String get homeLearningFractionsSubtitle => 'Brüche und Umwandlungen lernen';

  @override
  String get homeLearningStatisticsTitle => 'Statistik';

  @override
  String get homeLearningStatisticsSubtitle =>
      'Einführung in Daten und Wahrscheinlichkeit';

  @override
  String get topicsStandardSelected => 'Standardpfad ausgewählt.';

  @override
  String get topicsNoResults => 'Keine Themen gefunden';

  @override
  String get topicsClearFilters => 'Filter löschen';

  @override
  String get examPacksCtaSubtitle =>
      'Schalte GCSE Foundation, GCSE Higher, den Oxford-Track und Tutor-Guthaben frei.';

  @override
  String get examPacksIntro =>
      'Wähle ein Paket für gezieltes Üben und Tutor-Unterstützung.';

  @override
  String examPackSelected(String stage) {
    return '$stage ausgewählt';
  }

  @override
  String get examPackKs2Title => 'KS2 Mathematik';

  @override
  String get examPackKs3Title => 'KS3 Mathematik';

  @override
  String get examPackKs4Title => 'KS4 GCSE Mathematik';

  @override
  String get examPackKs5Title => 'KS5 Mathematik';

  @override
  String get examPackPrimarySubtitle => 'Übungen für die Primarstufe';

  @override
  String get examPackSecondarySubtitle => 'Übungen für die Sekundarstufe';

  @override
  String get examPackGcseSubtitle => 'GCSE-Vorbereitung';

  @override
  String get examPackAdvancedSubtitle => 'Fortgeschrittene Mathematikübungen';

  @override
  String get examPackTutorCreditsTitle => 'Tutor-Guthaben';

  @override
  String get examPackTutorCreditsSubtitle =>
      'Zusätzliche Hinweise, Erklärungen und Schritt-für-Schritt-Hilfe';

  @override
  String get examPackIncluded => 'Enthalten';

  @override
  String get examPackTopUp => 'Aufladen';

  @override
  String homeStreakCount(int days) {
    return '$days Tage in Folge';
  }

  @override
  String homeMilestone(int days) {
    return '$days-Tage-Meilenstein';
  }

  @override
  String get homeRewardsOn => 'Belohnungen an';

  @override
  String get homeRewardsOff => 'Belohnungen aus';

  @override
  String homeThemeToggleSemanticLabel(String mode) {
    return 'Theme: $mode. Theme wechseln';
  }

  @override
  String get homeBadgeFirstSession => 'Erste Übung';

  @override
  String get homeBadgeTenQuestions => '10 Aufgaben';

  @override
  String get homeBadgeAlgebraStarter => 'Algebra-Einstieg';

  @override
  String get homeContinueKs2Topic => 'Brüche';

  @override
  String get homeContinueKs2Subtopic => 'Gleichwertige Brüche';

  @override
  String get homeContinueKs3Topic => 'Algebra';

  @override
  String get homeContinueKs3Subtopic => 'Gleichungen lösen';

  @override
  String get homeContinueKs4Topic => 'GCSE-Mathematik';

  @override
  String get homeContinueKs4Subtopic => 'Quadratische Funktionen';

  @override
  String get homeContinueKs5Topic => 'Reine Mathematik';

  @override
  String get homeContinueKs5Subtopic => 'Differenzieren';

  @override
  String homeContinueSessionProgress(String stage, int answered, int total) {
    return '$stage-Übung läuft: $answered von $total Fragen beantwortet';
  }

  @override
  String get homeContinueNoSession => 'Keine Übungseinheit in Arbeit';

  @override
  String get quietStudyModeLabel => 'Ruhiger Lernmodus';

  @override
  String get quietStudyModeTooltip =>
      'Inspiriert von Nyepi, einer balinesischen Tradition der Reflexion, Stille und Konzentration.';

  @override
  String nextUp(String topic) {
    return 'Als Nächstes: $topic';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsParentToolsRewards =>
      'Learning Analytics und Belohnungsanimationen';

  @override
  String get enableParentTools => 'Learning Analytics aktivieren';

  @override
  String get parentToolsLocalOnly => 'Lokale Learning Analytics erlauben';

  @override
  String get unlockParentTools => 'Learning Analytics entsperren';

  @override
  String get parentToolsPinPrompt =>
      'Lokale 4-stellige PIN für Learning Analytics erstellen oder eingeben.';

  @override
  String get parentTeacherTools => 'Learning Analytics';

  @override
  String get createParentPin => 'Eltern-PIN erstellen';

  @override
  String get parentPinStorageNotice =>
      'Die 4-stellige PIN wird lokal als SHA-256-Hash gespeichert. Keine Daten verlassen dieses Gerät.';

  @override
  String get fourDigitPin => '4-stellige PIN';

  @override
  String get openCheatSheet => 'Merkblatt öffnen';

  @override
  String get unlockWithPremium => 'Mit Premium entsperren';

  @override
  String get rewardsAnimations => 'Belohnungsanimationen';

  @override
  String get rewardsAnimationsSubtitle =>
      'Feiern nach richtigen Antworten und Meilensteinen anzeigen';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get rewardsLabel => 'Belohnungen';

  @override
  String get premiumFeature => 'Premium-Funktion';

  @override
  String get includedInPremium => 'In Premium enthalten';

  @override
  String get availableInExamPacks => 'In Prüfungspaketen verfügbar';

  @override
  String get unlockWithSubscription => 'Mit Abonnement entsperren';

  @override
  String get enterParentPin => 'Eltern-PIN eingeben';

  @override
  String get resetParentPin => 'Eltern-PIN zurücksetzen';

  @override
  String get currentPin => 'Aktuelle PIN';

  @override
  String get resetLabel => 'Zurücksetzen';

  @override
  String get vaultLoadError => 'Das Archiv konnte nicht geladen werden.';

  @override
  String get pinMustBeFourDigits => 'Bitte genau 4 Ziffern eingeben.';

  @override
  String get pinIncorrect => 'Falsche PIN.';

  @override
  String get pinResetFailed => 'PIN-Zurücksetzung fehlgeschlagen.';

  @override
  String get navJourney => 'Journey';

  @override
  String get navMore => 'Mehr';

  @override
  String get interactiveStudiosTitle => 'Interaktive Studios';

  @override
  String get footballStudioDescription =>
      'Football Studio enthält Anwendungsaktivitäten zu Koordinaten, Verhältnis und Massstab, Winkeln, Weg-Zeit-Geschwindigkeit, Flächen und Algebra.';

  @override
  String get footballStudioChecking =>
      'Es wird geprüft, ob Football Studio installiert ist …';

  @override
  String get footballStudioInstalled =>
      'Football Studio ist installiert und bereit.';

  @override
  String get footballStudioUnavailable =>
      'Football Studio ist auf diesem Gerät nicht installiert.';

  @override
  String get footballStudioInstallNeeded =>
      'Installiere Football Studio separat, um diese Aktivitäten zu öffnen.';

  @override
  String get footballStudioOpen => 'Football Studio öffnen';

  @override
  String get footballStudioOpening => 'Football Studio wird geöffnet …';

  @override
  String get footballStudioCheckFailed =>
      'Es konnte nicht geprüft werden, ob Football Studio installiert ist.';

  @override
  String get footballStudioLaunchFailed =>
      'Football Studio ist installiert, aber Android konnte es nicht öffnen.';

  @override
  String get footballStudioTryAgain => 'Erneut öffnen';

  @override
  String get footballStudioCheckAgain => 'Erneut prüfen';

  @override
  String get footballStudioAndroidOnly =>
      'Football Studio ist als separate Android-App erhältlich.';

  @override
  String get footballStudioProgressOwnership =>
      'Erfolge und Fortschritt bleiben in V1 auf diesem Gerät in Football Studio. Unified Math Tutor liest oder teilt sie nicht.';

  @override
  String get navHideAction => 'Navigation ausblenden';

  @override
  String get navShowAction => 'Navigation einblenden';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get journeyTitle => 'Deine Journey';

  @override
  String get journeySubtitle =>
      'Serien, Erfolge und Meilensteine an einem Ort.';

  @override
  String get journeyTeaserSubtitle =>
      'Sieh dir deine Serie, Erfolge und Meilensteine an';

  @override
  String get practiceExitSessionTitle => 'Übung beenden?';

  @override
  String get practiceExitSessionBody =>
      'Dein aktueller Fortschritt wird möglicherweise nicht gespeichert.';

  @override
  String get onboardingDiscardTitle => 'Antworten verwerfen?';

  @override
  String get onboardingDiscardBody =>
      'Wenn du zurückgehst, wird gelöscht, was du in diesem Schritt eingegeben hast.';

  @override
  String get onboardingProductName => 'Math Intelligence';

  @override
  String get onboardingTechBadge =>
      'Unterstützt durch Adaptive Learning Intelligence';

  @override
  String get onboardingHeroStatement =>
      'Mathematisches Denken entwickeln.\nPotenzial entfalten.';

  @override
  String get onboardingSupportingStatement =>
      'Personalisiertes Lernen.\nMessbarer Fortschritt.';

  @override
  String get onboardingRoleClarification =>
      'Für Eltern, Erziehungsberechtigte, Lehrpersonen, Tutorinnen und Tutoren sowie Homeschooling-Familien.';

  @override
  String get onboardingCreateAccount => 'Konto erstellen';

  @override
  String get onboardingCreateAccountSub =>
      'Speichert Fortschritt, Maths-Journey-Daten und Erfolge auf diesem Gerät.';

  @override
  String get learningAnalyticsTitle => 'Learning Analytics';

  @override
  String get learningAnalyticsSummary =>
      'Fortschritt verstehen, Lernlücken erkennen und den nächsten Schritt unterstützen.';

  @override
  String get learningAnalyticsEmptyState =>
      'Schliesse eine Übungseinheit ab, um Learning Analytics aufzubauen.';

  @override
  String get exploreMathIntelligenceTitle => 'Math Intelligence entdecken';

  @override
  String get exploreHeaderSubtitle =>
      'Was Math Intelligence heute bietet – und was als Nächstes kommt.';

  @override
  String get exploreAvailableTodaySection => 'HEUTE VERFÜGBAR';

  @override
  String get exploreInAtelierSection => 'IM ATELIER';

  @override
  String get exploreInAtelierBadge => 'Im Atelier';

  @override
  String get exploreInDevelopmentNote =>
      'Diese Funktion befindet sich derzeit in der Entwicklung.';

  @override
  String get exploreRoadmapTitle => 'Entwicklungsphilosophie';

  @override
  String get exploreRoadmapBody =>
      'Math Intelligence ist so konzipiert, dass es sich stetig weiterentwickelt. Einige Funktionen sind bereits heute verfügbar. Andere befinden sich derzeit in Entwicklung und werden vor der Veröffentlichung getestet.';

  @override
  String get explorePersonalisedPracticeTitle => 'Personalisiertes Üben';

  @override
  String get explorePersonalisedPracticeBody =>
      'Adaptive Übungssitzungen, angepasst an dein gewähltes Niveau und deine Lernziele.';

  @override
  String get exploreTopicLearningTitle => 'Themenlernen';

  @override
  String get exploreTopicLearningBody =>
      'Konzentriere dich auf einzelne mathematische Themen.';

  @override
  String get exploreTimedChallengesTitle => 'Zeitchallenges';

  @override
  String get exploreTimedChallengesBody =>
      'Entwickle Tempo und Selbstvertrauen.';

  @override
  String get exploreExamSimulatorTitle => 'Prüfungssimulator';

  @override
  String get exploreExamSimulatorBody =>
      'Übe mit strukturierten Prüfungssitzungen.';

  @override
  String get exploreMathsJourneyTitle => 'Meine Maths Journey';

  @override
  String get exploreMathsJourneyBody =>
      'Verfolge deine Lernreise über die Zeit.';

  @override
  String get exploreLearningAnalyticsBody =>
      'Verfolge den Fortschritt und erkenne Entwicklungsmöglichkeiten.';

  @override
  String get exploreFormulaLibraryBody => 'Schnelle Referenz, auch offline.';

  @override
  String get explorePhotoUploadTitle => 'Foto-Aufgaben-Upload';

  @override
  String get explorePhotoUploadBody =>
      'Lade Arbeitsblätter, Lehrbuchseiten oder Prüfungsaufgaben hoch.';

  @override
  String get exploreMarkMyPaperTitle => 'Meine Arbeit bewerten lassen';

  @override
  String get exploreMarkMyPaperBody =>
      'Erhalte strukturiertes Feedback zu abgeschlossenen Arbeiten.';

  @override
  String get exploreExaminerIntelligenceTitle => 'Prüfer-Einblicke';

  @override
  String get exploreExaminerIntelligenceBody =>
      'Erfahre, wie Prüfer Punkte vergeben und häufige Fehler erkennen.';

  @override
  String get exploreAdaptiveStudyPlansTitle => 'Adaptive Lernpläne';

  @override
  String get exploreAdaptiveStudyPlansBody =>
      'Personalisierte Lernempfehlungen auf Basis deiner Lernreise.';

  @override
  String get exploreTutorConversationsTitle => 'Tutor-Gespräche';

  @override
  String get exploreTutorConversationsBody =>
      'Mathematische Begleitung in natürlicher Sprache.';

  @override
  String get journeyCardTitleDefault => 'Meine Maths Journey';

  @override
  String journeyCardTitleNamed(String name) {
    return '${name}s Maths Journey';
  }

  @override
  String get journeyCardCurrentFocusLabel => 'Aktueller Fokus';

  @override
  String get journeyCardGettingStarted => 'Los geht\'s';

  @override
  String get journeyCardCurrentStreakLabel => 'Aktuelle Serie';

  @override
  String get journeyCardStartStreakToday => 'Starte heute deine Serie';

  @override
  String journeyCardStreakDays(int days) {
    return '$days-Tage-Serie';
  }

  @override
  String get journeyCardNextMilestoneLabel => 'Nächster Meilenstein';

  @override
  String journeyCardDaysToMilestoneOne(int milestone) {
    return 'Noch 1 Tag bis zu deiner $milestone-Tage-Serie';
  }

  @override
  String journeyCardDaysToMilestoneMany(int days, int milestone) {
    return 'Noch $days Tage bis zu deiner $milestone-Tage-Serie';
  }

  @override
  String get journeyCardAllMilestonesReached =>
      'Du hast jeden Serien-Meilenstein erreicht!';

  @override
  String get journeyCardGoalConfidence => 'Du baust Selbstvertrauen auf';

  @override
  String get journeyCardGoalSchool => 'Du verbesserst deine Schulmathematik';

  @override
  String get journeyCardGoalExams => 'Du bereitest dich auf Prüfungen vor';

  @override
  String get journeyCardGoalChallenge => 'Du löst Herausforderungsaufgaben';

  @override
  String get journeyCardGoalParentGaps => 'Du findest Lernlücken';

  @override
  String get journeyCardGoalParentProgress =>
      'Du verfolgst den Fortschritt über die Zeit';

  @override
  String get journeyCardGoalParentGcse =>
      'Du bereitest dich auf die GCSE-Prüfung vor';

  @override
  String get journeyCardGoalTeacherMonitor =>
      'Du verfolgst den Fortschritt der Klasse';

  @override
  String get journeyCardGoalTeacherAssign => 'Du weist Übungen zu';

  @override
  String get journeyCardGoalTeacherExplore => 'Du erkundest den Lehrplan';

  @override
  String get mathStudioNavCardTitle => 'Math Studio';

  @override
  String get mathStudioNavCardSubtitle =>
      'Entdecke die Mathematik, die du schon kennst';

  @override
  String get mathStudioHubTitle => 'Math Studio';

  @override
  String get mathStudioHubTagline =>
      'Entdecke die Mathematik, die du dein ganzes Leben lang schon nutzt.';

  @override
  String get mathStudioBuildConfidenceTitle => 'Selbstvertrauen aufbauen';

  @override
  String get mathStudioBuildConfidenceSubtitle =>
      'Sanftes Üben ohne Zeitdruck, mit ausführlichen Erklärungen';

  @override
  String get mathStudioMentalMathsTitle => 'Kopfrechnen';

  @override
  String get mathStudioMentalMathsSubtitle =>
      'Tägliche Zahlenstrategien, ganz ohne Druck';

  @override
  String get mathStudioVisualMathsTitle => 'Visuelle Mathematik';

  @override
  String get mathStudioVisualMathsSubtitle =>
      'Mathematik durch bewegliche Modelle erleben';

  @override
  String get mathStudioDiscoveryTitle => 'Entdeckungsbibliothek';

  @override
  String get mathStudioDiscoverySubtitle =>
      'Mathematik aus dem echten Leben, Karte für Karte';

  @override
  String get mathStudioMathMagicTitle => 'Mathe & Magie';

  @override
  String get mathStudioMathMagicSubtitle =>
      'Raetsel, Muster und verblueffende mathematische Ueberraschungen';

  @override
  String get mathStudioMathMagicBody =>
      'Denksportaufgaben, Zahlentricks und mathematische Kuriositaeten';

  @override
  String get mathStudioMathMagicNumberTricksLabel => 'Zahlentricks';

  @override
  String get mathStudioMathMagicNumberTricksSubtitle =>
      'Verfolge Schritt für Schritt, wie ein Zahlentrick funktioniert';

  @override
  String get mathStudioMathMagicPatternsLabel => 'Muster';

  @override
  String get mathStudioMathMagicPatternsSubtitle =>
      'Lass ein Punktmuster wachsen und entdecke die Regel dahinter';

  @override
  String get mathStudioMathMagicMagicSquaresLabel => 'Magische Quadrate';

  @override
  String get mathStudioMathMagicMagicSquaresSubtitle =>
      'Ordne Zahlen so an, dass jede Linie die gleiche Summe ergibt';

  @override
  String get mathStudioMathMagicParityLabel => 'Gerade und ungerade';

  @override
  String get mathStudioMathMagicParitySubtitle =>
      'Erforsche, was beim Addieren gerader und ungerader Zahlen passiert';

  @override
  String get mathStudioSpatialIntelligenceTitle => 'Räumliches Denken';

  @override
  String get mathStudioSpatialIntelligenceSubtitle =>
      'Entwickle dein Gefühl für Form, Raum und Bewegung';

  @override
  String get mathStudioSpatialIntelligenceBody =>
      'Wuerfelnetze, Drehungen, Transformationen und Raumraetsel';

  @override
  String get mathStudioInDevelopmentBadge => 'In Entwicklung';

  @override
  String get mathStudioInDevelopmentNote =>
      'Dieser Bereich wird noch aufgebaut - schau bald wieder vorbei fuer neue Inhalte.';

  @override
  String get mathStudioSpatialCubeActivitiesLabel => 'Wuerfelaufgaben';

  @override
  String get mathStudioSpatialRotationsLabel => 'Drehungen';

  @override
  String get mathStudioSpatialTransformationsLabel => 'Transformationen';

  @override
  String get mathStudioSpatialPuzzlesLabel => 'Raumraetsel';

  @override
  String get mathStudioSpatialCubeNetsLabel => 'Wuerfelnetze';

  @override
  String get mathStudioSpatialCubeNetsSubtitle =>
      'Entscheide, welche Netze sich zu einem geschlossenen Würfel falten lassen';

  @override
  String get mathStudioSpatialRotationsSubtitle =>
      'Drehe eine Form um einen festen Punkt und beobachte, was sich ändert';

  @override
  String get mathStudioSpatialTransformationsSubtitle =>
      'Verschieben, spiegeln, drehen und vergrössern auf einem Koordinatengitter';

  @override
  String get mathStudioSpatialPuzzlesSubtitle =>
      'Kurze Raetsel zu Form, Raum und 3D-Denken';

  @override
  String get mathStudioFeaturedFormatsSectionLabel => 'Ausgewaehlte Formate';

  @override
  String get mathStudioRelatedLabsSectionLabel => 'Verwandte Labore';

  @override
  String get mathStudioSpatialLabsEntrySubtitle =>
      'Probiere Flight Path Lab und weitere praktische Werkzeuge für räumliches Denken aus';

  @override
  String get mathStudioDiscoveryEmptyCategory =>
      'Weitere Karten für diese Kategorie folgen bald.';

  @override
  String get mathStudioCategoryEverydayLife => 'Alltag';

  @override
  String get mathStudioCategoryShopping => 'Einkaufen';

  @override
  String get mathStudioCategoryCooking => 'Kochen';

  @override
  String get mathStudioCategorySports => 'Sport';

  @override
  String get mathStudioCategoryAviation => 'Luftfahrt';

  @override
  String get mathStudioCategoryTruckingLogistics => 'Transport & Logistik';

  @override
  String get mathStudioCategoryHealthcare => 'Gesundheitswesen';

  @override
  String get mathStudioCategoryEngineeringConstruction => 'Technik & Bauwesen';

  @override
  String get mathStudioCategoryArtDesign => 'Kunst & Design';

  @override
  String get mathStudioCategoryGaming => 'Gaming';

  @override
  String get mathStudioCategoryBusinessFinance => 'Wirtschaft & Finanzen';

  @override
  String get mathStudioCategoryArchitectureConstruction =>
      'Architektur & Bauwesen';

  @override
  String get mathStudioCategoryEnvironmentClimate => 'Umwelt & Klima';

  @override
  String get mathStudioCategoryComputingCryptography =>
      'Informatik & Kryptografie';

  @override
  String get mathStudioCategoryAll => 'Alle';

  @override
  String get mathStudioDifficultyFoundation => 'Grundlagen';

  @override
  String get mathStudioDifficultyIntermediate => 'Mittel';

  @override
  String get mathStudioDifficultyAdvanced => 'Fortgeschritten';

  @override
  String get mathStudioThinkLabel => 'Ueberlege in Ruhe';

  @override
  String get mathStudioRevealButton => 'Lösung anzeigen';

  @override
  String get mathStudioRevealedLabel => 'Ausführliche Lösung';

  @override
  String get mathStudioWhereYoullUseThisLabel => 'Wo du das brauchst';

  @override
  String get mathStudioFollowUpLabel => 'Probier es selbst';

  @override
  String get mathStudioFollowUpCheckButton => 'Antwort prüfen';

  @override
  String get mathStudioFollowUpCorrect => 'Gut gemacht — das stimmt.';

  @override
  String get mathStudioFollowUpTryAgain =>
      'Noch nicht ganz — schau dir die Schritte oben nochmal an.';

  @override
  String get mathStudioFollowUpAnswerLabel => 'Antwort';

  @override
  String get mathStudioExportButton => 'Drucken oder teilen';

  @override
  String get mathStudioExportChallengeOnly => 'Aufgabenblatt';

  @override
  String get mathStudioExportSolutionOnly => 'Loesungsblatt';

  @override
  String get mathStudioExportCombined => 'Aufgabe + Lösung';

  @override
  String get mathStudioExportIncludeNameLabel =>
      'Meinen Namen auf diesem Export anzeigen';

  @override
  String get mathStudioExportShareAction => 'Teilen';

  @override
  String get captainMathCurious =>
      'Hier gibt es etwas zu entdecken — schau mal.';

  @override
  String get captainMathEncouraging => 'Gut mitgedacht — weiter so.';

  @override
  String get captainMathCalm =>
      'Sieh mal, wie das mit etwas anderem zusammenhaengt.';

  @override
  String get captainMathCelebrating => 'Gut gemacht!';

  @override
  String get mentalMathsCategoryNumberBonds => 'Zahlenpaare';

  @override
  String get mentalMathsCategoryDecomposition => 'Zerlegen';

  @override
  String get mentalMathsCategoryCompensation => 'Ausgleichen';

  @override
  String get mentalMathsCategoryEstimation => 'Schaetzen';

  @override
  String get mentalMathsCategoryMultiplicationStrategies =>
      'Multiplikationsstrategien';

  @override
  String get mentalMathsCategoryDivisionStrategies => 'Divisionsstrategien';

  @override
  String get mentalMathsCategoryPercentages => 'Prozente';

  @override
  String get mentalMathsCategoryFractions => 'Brüche';

  @override
  String get mentalMathsCategoryPlaceValue => 'Stellenwert';

  @override
  String get mentalMathsCategoryPatternRecognition => 'Muster erkennen';

  @override
  String get mentalMathsTodaysChallenge => 'Heutige Aufgabe';

  @override
  String get mentalMathsUntimedNote =>
      'Kein Timer — nimm dir die Zeit, die du brauchst.';

  @override
  String buildConfidenceProgress(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get buildConfidenceContinueButton => 'Weiter';

  @override
  String get buildConfidenceCompletionTitle => 'Gut gemacht';

  @override
  String get buildConfidenceCompletionBody =>
      'Du hast die heutige Sitzung in deinem eigenen Tempo durchgearbeitet. Komm zurück, wann immer du bereit für die nächste bist.';

  @override
  String get buildConfidenceDoneButton => 'Fertig';

  @override
  String get visualMathsNumberLineTitle => 'Zahlenstrahl';

  @override
  String get visualMathsNumberLineSubtitle =>
      'Ziehe den Punkt, um Zahlen auf einem Strahl zu erkunden';

  @override
  String get visualMathsFractionBarsTitle => 'Bruchbalken';

  @override
  String get visualMathsFractionBarsSubtitle =>
      'Vergleiche Brueche als Balken, nebeneinander';

  @override
  String get visualMathsAbacusTitle => 'Animierter Abakus';

  @override
  String get visualMathsAbacusSubtitle =>
      'Sieh Stellenwert in Aktion, Perle für Perle';

  @override
  String get visualMathsPlaceValueTitle => 'Stellenwert-Explorer';

  @override
  String get visualMathsPlaceValueSubtitle =>
      'Zerlege Zahlen nach ihrem Stellenwert';

  @override
  String get visualMathsInteractiveBadge => 'Interaktiv';

  @override
  String get visualMathsPreviewBadge => 'Vorschau';

  @override
  String get visualMathsComingSoonNote =>
      'Interaktive Version folgt in einer zukuenftigen Version.';

  @override
  String get visualMathsTryAnotherExample => 'Anderes Beispiel probieren';

  @override
  String get numberLineExampleBasicWholeNumber =>
      'Eine ganze Zahl auf einem Strahl von 0 bis 10';

  @override
  String get numberLineExampleNegativeNumber =>
      'Eine negative Zahl auf einem Strahl von −10 bis 10';

  @override
  String get numberLineExampleSimpleFraction =>
      'Ein Bruch auf einem Strahl von 0 bis 1';

  @override
  String get numberLineExampleDecimal =>
      'Eine Dezimalzahl auf einem Strahl von 0 bis 5';

  @override
  String get fractionBarsCaption1 =>
      '1/2 ist genau die Haelfte des ganzen Balkens.';

  @override
  String get fractionBarsCaption2 =>
      '2/4 deckt dieselbe Länge wie 1/2 ab — äquivalente Brüche.';

  @override
  String get fractionBarsCaption3 =>
      '3/4 ist mehr als die Haelfte, weniger als das Ganze.';

  @override
  String get fractionBarsCaption4 =>
      '5/8 ist knapp mehr als die Haelfte des ganzen Balkens.';

  @override
  String get abacusCaption1 =>
      'Eine verschobene Perle in der Einerspalte steht fuer 1.';

  @override
  String get abacusCaption2 =>
      'Zehn Einer werden zu einer Perle in der Zehnerspalte umgruppiert.';

  @override
  String get abacusCaption3 =>
      'Eine Perle in der Hunderterspalte ist 100 Einer wert.';

  @override
  String get placeValueCaption1 =>
      '3742 zerlegt sich in 3 Tausender, 7 Hunderter, 4 Zehner, 2 Einer.';

  @override
  String get placeValueCaption2 => '6.4 zerlegt sich in 6 Einer und 4 Zehntel.';

  @override
  String get placeValueCaption3 =>
      '805 zerlegt sich in 8 Hunderter, 0 Zehner, 5 Einer — die 0 haelt die Zehnerstelle.';

  @override
  String get abacusColumnHundreds => 'Hunderter';

  @override
  String get abacusColumnTens => 'Zehner';

  @override
  String get abacusColumnOnes => 'Einer';

  @override
  String get mathStudioRecallCardsTitle => 'Merkkarten';

  @override
  String get mathStudioRecallCardsSubtitle =>
      'Schnelles Abrufen für die Fakten, die du behalten musst';

  @override
  String get recallCardsHubTitle => 'Merkkarten';

  @override
  String get recallCardsHubSubtitle =>
      'Kurzes, gezieltes Training für Formeln, Begriffe, Symbole und die Ideen dahinter';

  @override
  String get recallCardsQuickReviewTitle => 'Fünf-Karten-Schnellwiederholung';

  @override
  String get recallCardsQuickReviewSubtitle =>
      'Eine kurze tägliche Auswahl, für dich zusammengestellt';

  @override
  String get recallCardsReviewDueTitle => 'Faellige Wiederholung';

  @override
  String recallCardsReviewDueCount(int count) {
    return '$count zur Wiederholung faellig';
  }

  @override
  String get recallCardsReviewDueEmpty => 'Gerade nichts faellig — gut gemacht';

  @override
  String get recallCardsBrowseByTopicTitle => 'Nach Thema durchsuchen';

  @override
  String get recallCardsBrowseByTypeTitle => 'Nach Kartentyp durchsuchen';

  @override
  String get recallCardsTopicFilterGroupLabel => 'Thema';

  @override
  String get recallCardsTypeFilterGroupLabel => 'Kartentyp';

  @override
  String get recallCardsMoreChipLabel => 'Mehr';

  @override
  String get recallCardsMoreTopicsSheetTitle => 'Weitere Themen';

  @override
  String get recallCardsMoreTypesSheetTitle => 'Weitere Kartentypen';

  @override
  String get recallCardsClearFiltersButton => 'Filter zurücksetzen';

  @override
  String get recallCardsSearchTitle => 'Suche';

  @override
  String get recallCardsSearchHint => 'Formeln, Begriffe und Ideen suchen';

  @override
  String get recallCardsBookmarksTitle => 'Lesezeichen';

  @override
  String get recallCardsEmptyBookmarks =>
      'Noch keine Lesezeichen — tippe auf das Lesezeichen-Symbol einer Karte, um sie hier zu speichern';

  @override
  String get recallCardsNoResults => 'Keine Karten gefunden';

  @override
  String get recallCardsRevealButton => 'Antwort anzeigen';

  @override
  String get recallCardsRevealedLabel => 'Antwort';

  @override
  String get recallCardsExplainLabel => 'Warum das funktioniert';

  @override
  String get recallCardsCommonMistakeLabel => 'Haeufiger Fehler';

  @override
  String get recallCardsConnectLabel => 'Wo das verwendet wird';

  @override
  String get recallCardsRelatedDiscoveryLabel => 'Verwandte Entdeckerkarten';

  @override
  String get recallCardsRelatedPracticeLabel => 'Verwandte Übungen';

  @override
  String get recallCardsRelatedLabsLabel => 'Verwandte interaktive Labore';

  @override
  String get recallCardsLabComingSoon => 'Demnaechst verfuegbar';

  @override
  String get recallCardsRememberedButton => 'Das wusste ich noch';

  @override
  String get recallCardsNotYetButton => 'Noch nicht';

  @override
  String get recallCardsAskMeTomorrowButton => 'Morgen nochmal fragen';

  @override
  String get recallCardsBookmarkAdd => 'Diese Karte mit Lesezeichen versehen';

  @override
  String get recallCardsBookmarkRemove => 'Lesezeichen entfernen';

  @override
  String get recallCardsExportButton => 'Drucken oder teilen';

  @override
  String get recallCardsExportFiveCardSheet => 'Merkblatt (nur Fragen)';

  @override
  String get recallCardsExportAnswerSheet => 'Antwortblatt';

  @override
  String get recallCardsSessionComplete => 'Sitzung abgeschlossen';

  @override
  String get recallCardsSessionCompleteSubtitle =>
      'Gut gemacht — komm morgen für mehr wieder';

  @override
  String recallCardsCardOf(int current, int total) {
    return 'Karte $current von $total';
  }

  @override
  String get recallCardsStateNew => 'Neu';

  @override
  String get recallCardsStateLearning => 'Lernphase';

  @override
  String get recallCardsStateReviewDue => 'Wiederholung faellig';

  @override
  String get recallCardsStateMastered => 'Gemeistert';

  @override
  String get recallCardsTypeFormula => 'Formel';

  @override
  String get recallCardsTypeMeaning => 'Bedeutung';

  @override
  String get recallCardsTypeSymbol => 'Symbol';

  @override
  String get recallCardsTypeVocabulary => 'Fachbegriff';

  @override
  String get recallCardsTypeStrategy => 'Strategie';

  @override
  String get recallCardsTypeMisconception => 'Haeufiger Irrtum';

  @override
  String get recallCardsTypeVisual => 'Visuell';

  @override
  String get recallCardsTypeRealWorldConnection => 'Alltagsbezug';

  @override
  String get recallCardsTopicNumber => 'Zahlen';

  @override
  String get recallCardsTopicRatioAndProportion => 'Verhältnis & Proportion';

  @override
  String get recallCardsTopicAlgebra => 'Algebra';

  @override
  String get recallCardsTopicGeometryAndMeasures => 'Geometrie & Masse';

  @override
  String get recallCardsTopicStatistics => 'Statistik';

  @override
  String get recallCardsTopicProbability => 'Wahrscheinlichkeit';

  @override
  String get mathStudioInteractiveLabsTitle => 'Interaktive Labore';

  @override
  String get mathStudioInteractiveLabsSubtitle =>
      'Praktische Mathematik zum Anfassen, Veraendern und Testen';

  @override
  String get labsHubTitle => 'Interaktive Labore';

  @override
  String get labsHubSubtitle =>
      'Ein Konzept sehen, anfassen, veraendern und deine Vermutung testen';

  @override
  String get labsResetButton => 'Zurücksetzen';

  @override
  String get labsCheckButton => 'Pruefen';

  @override
  String get labsNextChallengeButton => 'Weiter';

  @override
  String get labsFeedbackCorrect => 'Gut gemacht — das stimmt.';

  @override
  String get labsFeedbackTryAgain => 'Noch nicht ganz — versuch es nochmal.';

  @override
  String get labsRelatedRecallCardsLabel => 'Verwandte Merkkarten';

  @override
  String get labsFractionBuilderTitle => 'Bruch-Baukasten';

  @override
  String get labsFractionBuilderSubtitle =>
      'Baue einen Bruch, indem du gleiche Teile fuellst';

  @override
  String get labsFractionBuilderConcept =>
      'Ein Bruch zählt gleiche Teile eines Ganzen. Tippe auf Segmente, um sie zu füllen und den Zielbruch zu erreichen.';

  @override
  String get labsFractionBuilderWhereUsed =>
      'Essen gerecht teilen, Rezepte lesen und Zutaten abmessen beruhen alle auf Bruechen eines Ganzen.';

  @override
  String labsFractionBuilderPrompt(int numerator, int denominator) {
    return 'Fuelle $numerator von $denominator Segmenten.';
  }

  @override
  String labsFractionBuilderFilledCount(int filled, int denominator) {
    return '$filled von $denominator gefüllt';
  }

  @override
  String get labsAlgebraBalanceTitle => 'Algebra-Waage';

  @override
  String get labsAlgebraBalanceSubtitle =>
      'Halte beide Seiten gleich, um x zu lösen';

  @override
  String get labsAlgebraBalanceConcept =>
      'Eine Gleichung bleibt nur wahr, wenn du auf beiden Seiten dasselbe tust. Vereinfache Schritt für Schritt, bis x allein steht.';

  @override
  String get labsAlgebraBalanceWhereUsed =>
      'Von einer Summe rueckwaerts zu einer unbekannten Menge zu rechnen nutzt genau dieses Gleichgewichtsprinzip.';

  @override
  String labsAlgebraBalanceEquationLabel(String equation) {
    return 'Gleichung: $equation';
  }

  @override
  String get labsAlgebraBalanceStep1Button => 'Konstante entfernen';

  @override
  String get labsAlgebraBalanceStep2Button => 'Durch Teilen x isolieren';

  @override
  String labsAlgebraBalanceSolvedFeedback(int x) {
    return 'Gelöst! x = $x';
  }

  @override
  String get labsNumberLineExplorerTitle => 'Zahlenstrahl-Entdecker';

  @override
  String get labsNumberLineExplorerSubtitle =>
      'Ziehe den Punkt auf einen Wert am Zahlenstrahl';

  @override
  String get labsNumberLineExplorerConcept =>
      'Die Position einer Zahl auf dem Zahlenstrahl entspricht ihrem Wert — auch bei negativen Zahlen und Dezimalzahlen.';

  @override
  String get labsNumberLineExplorerWhereUsed =>
      'Thermometer, Zeitstrahlen und Messskalen lesen beruht alles darauf, dass Position und Wert uebereinstimmen.';

  @override
  String labsNumberLineExplorerPrompt(String target) {
    return 'Ziehe den Punkt auf $target.';
  }

  @override
  String get labsFlightPathLabTitle => 'Flugbahn-Labor';

  @override
  String get labsFlightPathLabSubtitle =>
      'Stelle Kurs und Geschwindigkeit ein, um das Ziel zu erreichen';

  @override
  String get labsFlightPathLabConcept =>
      'Ein Kurs (Peilung) und eine Geschwindigkeit, über eine feste Zeit gehalten, legen genau fest, wo du landest — das verbindet Peilung mit Geschwindigkeit, Strecke und Zeit.';

  @override
  String get labsFlightPathLabWhereUsed =>
      'Piloten und Seefahrer nutzen Peilung und Geschwindigkeit gemeinsam, um ein Ziel anzusteuern.';

  @override
  String labsFlightPathLabPrompt(int bearing, int distance) {
    return 'Ziel: Peilung $bearing°, $distance km entfernt. Die Flugzeit ist fest bei 2 Stunden — waehle Kurs und Geschwindigkeit, um es zu erreichen.';
  }

  @override
  String get labsFlightPathLabRadarLabel =>
      'Eine Radaransicht mit dem Ziel und, nach einem Testflug, wo das Flugzeug gelandet ist.';

  @override
  String labsFlightPathLabSpeedLabel(int speed) {
    return 'Geschwindigkeit: $speed km/h';
  }

  @override
  String get labsFlightPathLabTestButton => 'Testflug';

  @override
  String get labsFlightPathLabResultSpotOn => 'Genau getroffen!';

  @override
  String get labsFlightPathLabResultClose =>
      'Nah dran — versuche eine kleine Anpassung.';

  @override
  String get labsFlightPathLabResultTryAgain =>
      'Passe Kurs oder Geschwindigkeit an.';

  @override
  String labsFlightPathLabResultDistance(int distance) {
    return 'Du bist $distance km vom Ziel entfernt gelandet.';
  }

  @override
  String get labsDataDetectiveTitle => 'Daten-Detektiv';

  @override
  String get labsDataDetectiveSubtitle =>
      'Sieh, wie ein Ausreisser einen Durchschnitt verändert';

  @override
  String get labsDataDetectiveConcept =>
      'Der Mittelwert wird viel stärker von einem Ausreisser angezogen als der Median. Entferne Werte und beobachte, wie sich jeder Durchschnitt sofort ändert.';

  @override
  String get labsDataDetectiveWhereUsed =>
      'Ein \'typisches\' Gehalt, einen Preis oder eine Punktzahl fair zu berichten bedeutet zu wissen, wann der Mittelwert irrefuehrend ist und der Median die bessere Zusammenfassung ist.';

  @override
  String get labsDataDetectiveAddValueButton => 'Typischen Wert hinzufügen';

  @override
  String get labsDataDetectivePredictionPrompt =>
      'Was ändert sich mehr, wenn der Ausreisser entfernt wird?';

  @override
  String get labsDataDetectivePredictMeanButton => 'Mittelwert';

  @override
  String get labsDataDetectivePredictMedianButton => 'Median';

  @override
  String get labsDataDetectiveRevealButton =>
      'Ausreisser entfernen & aufdecken';

  @override
  String get labsDataDetectiveCorrectPrediction => 'Richtig vorhergesagt!';

  @override
  String get labsDataDetectiveIncorrectPrediction =>
      'Nicht ganz — sieh dir die Verschiebung unten an.';

  @override
  String labsDataDetectiveShiftSummary(String meanShift, String medianShift) {
    return 'Der Mittelwert verschob sich um $meanShift, der Median um $medianShift.';
  }

  @override
  String get labsDataDetectiveMeanLabel => 'Mittelwert';

  @override
  String get labsDataDetectiveMedianLabel => 'Median';

  @override
  String get labsDataDetectiveRangeLabel => 'Spannweite';

  @override
  String get labsSpatialCubeLabTitle => 'Raumwuerfel-Labor';

  @override
  String get labsSpatialCubeLabSubtitle =>
      'Drehe, falte und erkunde einen beschrifteten Würfel';

  @override
  String get labsSpatialCubeLabIntro =>
      'Ziehe am Würfel, um ihn zu drehen. Beachte, wie die Flächen zueinander an derselben Stelle bleiben, egal wie du drehst.';

  @override
  String get labsSpatialCubeLabFreePlayCaption =>
      'Probier\'s aus: Ziehe am Würfel oder nutze die Schaltflächen unten.';

  @override
  String get labsSpatialCubeWhichFaceOppositeTitle =>
      'Welche Fläche liegt gegenüber?';

  @override
  String get labsSpatialCubeWhichFaceOppositeSubtitle =>
      'Sage die gegenüberliegende Fläche voraus und prüfe durch Drehen';

  @override
  String get labsSpatialCubeRotateToMatchTitle => 'Drehen zum Abgleichen';

  @override
  String get labsSpatialCubeRotateToMatchSubtitle =>
      'Drehe deinen Würfel, bis er zur Zielausrichtung passt';

  @override
  String get labsSpatialCubeHiddenFaceTitle => 'Versteckte Flaeche';

  @override
  String get labsSpatialCubeHiddenFaceSubtitle =>
      'Finde heraus, welche Beschriftung auf einer unsichtbaren Flaeche steht';

  @override
  String get labsSpatialCubeNetExplorerTitle => 'Wuerfelnetz-Entdecker';

  @override
  String get labsSpatialCubeNetExplorerSubtitle =>
      'Sage gegenueberliegende Flaechen auf einem flachen Netz voraus und falte es dann';

  @override
  String get labsEarlyMathsPlaygroundTitle => 'Fruehe Mathe-Spielwiese';

  @override
  String get labsEarlyMathsPlaygroundSubtitle =>
      'Ruhige, spielerische Aktivitäten zum Zählen, Teilen und zu ersten Brüchen für jüngere Lernende';

  @override
  String get earlyMathsPlaygroundIntro =>
      'Ein ruhiger, zeitlich unbegrenzter Bereich, in dem jüngere Lernende Zählen, faires Teilen und erste Brüche üben können — keine Punkte, keine Zeitlimits, kein Druck.';

  @override
  String get feedTheHungryPandaTitle => 'Fuettere den hungrigen Panda';

  @override
  String get feedTheHungryPandaSubtitle =>
      'Zaehle Aepfel einzeln ab, um den Panda zu fuettern';

  @override
  String get abacusPlayModeGuided => 'Geführt';

  @override
  String get abacusPlayModeFree => 'Frei erkunden';

  @override
  String get abacusPlayFreeTitle => 'Frei erkunden';

  @override
  String get abacusPlayFreeIntro =>
      'Schiebe Perlen über die Stange und bilde eine beliebige Zahl bis 999. Hier gibt es kein Ziel. Probiere einfach aus.';

  @override
  String get abacusPlayHowTo =>
      'Tippe auf eine Perle oder ziehe sie über die Stange, um sie zu zählen. Tippe auf eine gezählte Perle, um sie zurückzuschieben.';

  @override
  String get abacusPlayReset => 'Zurücksetzen';

  @override
  String get abacusPlayBuildTitle => 'Eine Zahl bilden';

  @override
  String get abacusPlayBuildTask =>
      'Bilde 34. Schiebe 3 Zehner und 4 Einer über die Stange.';

  @override
  String get abacusPlayBuildDone =>
      'Du hast 34 gebildet: 3 Zehner und 4 Einer.';

  @override
  String get abacusPlayBreakTitle => 'Eine Zahl zerlegen';

  @override
  String get abacusPlayBreakTask =>
      'Das ist 47. Schiebe die 7 Einer zurück, sodass nur die Zehner übrig bleiben.';

  @override
  String get abacusPlayBreakDone => '47 lässt sich in 40 und 7 zerlegen.';

  @override
  String get abacusPlayExchangeTitle =>
      'Zehn Einer gegen einen Zehner tauschen';

  @override
  String get abacusPlayExchangeTask =>
      'Das ist 29. Drücke +1, um eins dazuzugeben, und beobachte, was mit den Einern passiert.';

  @override
  String get abacusPlayExchangeDone =>
      '10 Einer gegen 1 Zehner getauscht, also 29 + 1 = 30.';

  @override
  String get abacusPlayNoteTenOnes => '10 Einer gegen 1 Zehner getauscht.';

  @override
  String get abacusPlayNoteTenTens => '10 Zehner gegen 1 Hunderter getauscht.';

  @override
  String get abacusPlayNoteTenOnesAndTens =>
      '10 Einer gegen 1 Zehner getauscht und 10 Zehner gegen 1 Hunderter.';

  @override
  String get abacusPlayNoteTenToOnes => '1 Zehner gegen 10 Einer getauscht.';

  @override
  String get abacusPlayNoteHundredToTens =>
      '1 Hunderter gegen 10 Zehner getauscht.';

  @override
  String get abacusPlayNoteHundredCascade =>
      '1 Hunderter gegen 10 Zehner getauscht und 1 Zehner gegen 10 Einer.';

  @override
  String get abacusPlayParentNote =>
      'Für Erwachsene: Jede Stange trägt bis zu neun Perlen. Die Zahlentafel zeigt dieselbe Zahl in Ziffern, und beide stimmen immer überein. Zehn Perlen auf einer Stange werden gegen eine Perle auf der Stange links davon getauscht. Lass dein Kind sagen, was sich verändert hat. Das ist ein anschauliches Bild des Stellenwerts, kein Test.';

  @override
  String get abacusBoardTitle => 'Zahlentafel';

  @override
  String get abacusBoardZero => '0: noch keine Perlen gezählt';

  @override
  String get abacusBoardAddOne => '1 dazu';

  @override
  String get abacusBoardSubtractOne => '1 weg';

  @override
  String get abacusBoardAddTen => '10 dazu';

  @override
  String get abacusBoardSubtractTen => '10 weg';

  @override
  String get abacusSpokenZero => '0. Noch keine Perlen gezählt.';

  @override
  String abacusPlayRodLabel(String name) {
    return '$name-Stange';
  }

  @override
  String abacusPlayRodValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Perlen gezählt',
      one: '1 Perle gezählt',
      zero: 'Keine Perlen gezählt',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartHundreds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hunderter',
      one: '1 Hunderter',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartTens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zehner',
      one: '1 Zehner',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartOnes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einer',
      one: '1 Einer',
    );
    return '$_temp0';
  }

  @override
  String abacusBoardEquationOne(int value, String a) {
    return '$value = $a';
  }

  @override
  String abacusBoardEquationTwo(int value, String a, String b) {
    return '$value = $a + $b';
  }

  @override
  String abacusBoardEquationThree(int value, String a, String b, String c) {
    return '$value = $a + $b + $c';
  }

  @override
  String abacusSpokenOne(int value, String a) {
    return '$value ist $a';
  }

  @override
  String abacusSpokenTwo(int value, String a, String b) {
    return '$value ist $a und $b';
  }

  @override
  String abacusSpokenThree(int value, String a, String b, String c) {
    return '$value ist $a, $b und $c';
  }

  @override
  String feedPandaInstruction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aepfeln',
      one: '1 Apfel',
    );
    return 'Fuettere den Panda mit $_temp0.';
  }

  @override
  String feedPandaWellDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Äpfel',
      one: '1 Apfel',
    );
    return 'Gut gemacht! Der Panda hat $_temp0 gegessen.';
  }

  @override
  String get feedPandaHowManyLeft => 'Wie viele Äpfel sind noch übrig?';

  @override
  String get feedPandaHasEnough =>
      'Der Panda hat genug. Lass uns zusammen zählen.';

  @override
  String get feedPandaReplayInstructionButton => 'Anweisung wiederholen';

  @override
  String get feedPandaNewRoundButton => 'Neue Runde';

  @override
  String feedPandaFruitSemanticLabel(int position, int total) {
    return 'Apfel $position von $total. Doppeltippen zum Auswaehlen.';
  }

  @override
  String get feedPandaSelectedSuffix => 'Ausgewählt.';

  @override
  String feedPandaPandaSemanticReady(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Noch $remaining Äpfel nötig',
      one: 'Noch 1 Apfel nötig',
    );
    return 'Füttere den Panda. $_temp0.';
  }

  @override
  String get feedPandaPandaSemanticFull =>
      'Der Panda hat für diese Runde genug.';

  @override
  String feedPandaAnswerChoiceSemanticLabel(int value) {
    return 'Antwort $value.';
  }

  @override
  String get feedPandaTryAgainMessage => 'Nicht ganz — versuch es nochmal!';

  @override
  String get feedPandaRoundCompleteMessage => 'Du hast super gezaehlt!';

  @override
  String feedPandaBasketSemanticLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Äpfel im Korb.',
      one: '1 Apfel im Korb.',
      zero: 'Der Korb ist leer.',
    );
    return '$_temp0';
  }

  @override
  String feedPandaBowlSemanticLabel(int given, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target Aepfeln',
      one: '1 Apfel',
    );
    return 'Der Panda hat $given von $_temp0.';
  }

  @override
  String get feedPandaDropZoneLabel => 'Gib dem Panda hier die Äpfel';

  @override
  String get feedPandaTapPandaHint =>
      'Apfel ausgewählt. Tippe jetzt auf den Panda, um ihn zu geben.';

  @override
  String get labsSpatialCubeWhichFaceOppositeMission =>
      'Schau dir den Würfel an und entscheide, welche Fläche der genannten gegenüberliegt.';

  @override
  String labsSpatialCubeWhichFaceOppositeQuestion(String faceLabel) {
    return 'Welche Fläche liegt $faceLabel gegenüber?';
  }

  @override
  String get labsSpatialCubeWhichFaceOppositeHintButton => 'Tipp';

  @override
  String get labsSpatialCubeWhichFaceOppositeHintText =>
      'Gegenueberliegende Flaechen teilen sich nie eine Kante — vorne/hinten, oben/unten und links/rechts sind immer die drei Paare.';

  @override
  String get labsSpatialCubeWhichFaceOppositeCorrect =>
      'Gut gedacht. Du hast die Beziehungen zwischen den Flaechen im Kopf behalten.';

  @override
  String get labsSpatialCubeWhichFaceOppositeIncorrect =>
      'Fast geschafft. Schau, welche Flaechen sich eine Kante teilen.';

  @override
  String get labsSpatialCubeWhichFaceOppositeWhereUsed =>
      'Kartons packen, Würfel lesen und mit 3D-Netzen arbeiten beruhen alle darauf, zu wissen, welche Flächen eines Würfels sich gegenüberliegen.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatToDo =>
      'Drehe den Würfel, wenn du möchtest, und wähle dann die Fläche, die deiner Meinung nach gegenüberliegt.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatToNotice =>
      'Beachte, dass gegenüberliegende Flächen nie nebeneinander sind, egal wie du den Würfel drehst.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatItMeans =>
      'Jeder Würfel hat genau drei Paare gegenüberliegender Flächen — vorne/hinten, oben/unten, links/rechts — und Drehen ändert nie, welche Flächen zusammengehören.';

  @override
  String labsSpatialCubeWhichFaceOppositeReveal(
      String correctLabel, String askedLabel) {
    return '$correctLabel liegt $askedLabel gegenüber.';
  }

  @override
  String get labsSpatialCubeRotateToMatchMission =>
      'Drehe deinen Würfel, bis er zur gezeigten Zielausrichtung passt.';

  @override
  String get labsSpatialCubeRotateToMatchTargetLabel => 'Zielausrichtung';

  @override
  String get labsSpatialCubeRotateToMatchYourCubeLabel => 'Dein Würfel';

  @override
  String get labsSpatialCubeRotateToMatchTestButton => 'Drehung prüfen';

  @override
  String get labsSpatialCubeRotateToMatchCorrect =>
      'Gut gemacht — das passt sehr gut.';

  @override
  String get labsSpatialCubeRotateToMatchIncorrect =>
      'Noch nicht ganz. Vergleiche, welche Flaeche vorne und welche oben ist.';

  @override
  String get labsSpatialCubeRotateToMatchWhereUsed =>
      'Die Ausrichtung eines Objekts an ein Diagramm anzupassen gehoert zum Lesen von technischen Zeichnungen und Montageanleitungen.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatToDo =>
      'Ziehe deinen Würfel, bis seine Flächen mit dem daneben gezeigten Ziel übereinstimmen, und prüfe dann deine Drehung.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatToNotice =>
      'Beachte, dass du keine pixelgenaue Übereinstimmung brauchst — es reicht, wenn dieselben Flächen vorne und oben sind.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatItMeans =>
      'Eine Ausrichtung wird vollstaendig dadurch beschrieben, welche Flaeche vorne und welche oben ist — diese beiden Angaben legen alles andere fest.';

  @override
  String get labsSpatialCubeHiddenFaceMission =>
      'Schau dir die drei sichtbaren Flaechen an und finde heraus, was auf der versteckten steht.';

  @override
  String labsSpatialCubeHiddenFaceQuestion(String direction) {
    return 'Welche Beschriftung steht auf der Flaeche $direction?';
  }

  @override
  String get labsSpatialCubeHiddenFaceHintButton => 'Tipp';

  @override
  String get labsSpatialCubeHiddenFaceHintText =>
      'Finde zuerst heraus, welche Flaechen du SEHEN kannst — die versteckte Flaeche ist eine der drei uebrigen.';

  @override
  String get labsSpatialCubeHiddenFaceCorrect =>
      'Gut gemacht. Du hast die versteckte Flaeche richtig vorausgesagt.';

  @override
  String get labsSpatialCubeHiddenFaceIncorrect =>
      'Guter Versuch. Drehe den Würfel zur Kontrolle und probiere dann die nächste Aufgabe.';

  @override
  String get labsSpatialCubeHiddenFaceWhereUsed =>
      'Isometrische Diagramme und technische Zeichnungen zu lesen bedeutet, über Flächen nachzudenken, die man nicht direkt sieht.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatToDo =>
      'Schau dir die drei sichtbaren Flächen an und wähle dann die Beschriftung, die deiner Meinung nach auf der genannten versteckten Fläche steht.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatToNotice =>
      'Beachte, dass aus diesem Blickwinkel immer nur drei Flaechen sichtbar sind — die anderen drei sind immer versteckt.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatItMeans =>
      'Ein Würfel zeigt aus einem Blickwinkel immer nur drei Flächen, daher bedeutet das Erschliessen einer versteckten Fläche, über den ganzen Würfel nachzudenken, nicht nur über das Sichtbare.';

  @override
  String get labsSpatialCubeNetExplorerMission =>
      'Schau dir das flache Netz an, sage voraus, welche Flaechen sich gegenueberliegen werden, und falte es dann zur Kontrolle.';

  @override
  String get labsSpatialCubeNetExplorerPredictPrompt =>
      'Welche zwei Quadrate werden deiner Meinung nach gegenueberliegen?';

  @override
  String get labsSpatialCubeNetExplorerFoldButton => 'Falten';

  @override
  String get labsSpatialCubeNetExplorerUnfoldButton => 'Entfalten';

  @override
  String get labsSpatialCubeNetExplorerNextNetButton => 'Nächstes Netz';

  @override
  String get labsSpatialCubeNetExplorerStepBackButton => 'Zurück';

  @override
  String get labsSpatialCubeNetExplorerStepForwardButton => 'Nächster Schritt';

  @override
  String get labsSpatialCubeNetExplorerWhereUsed =>
      'Verpackungsdesign und Blechbearbeitung beginnen beide mit einem flachen Netz, das sich zu einer fertigen 3D-Form faltet.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatToDo =>
      'Betrachte das flache Netz und drücke dann Falten, um zu sehen, ob es sich zu einem Würfel schliesst.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatToNotice =>
      'Beachte, dass nicht jede Anordnung von sechs Quadraten sich zu einem geschlossenen Würfel faltet — manche überlappen sich oder lassen eine Lücke.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatItMeans =>
      'Ein Netz ist eine 2D-Form, die sich entlang ihrer Kanten zu einem 3D-Koerper faltet — dasselbe Quadrat kann je nach Form des Netzes auf ganz unterschiedlichen Seiten des Wuerfels landen.';

  @override
  String get labsAircraftLandingLabTitle => 'Flugzeuglandungs-Labor';

  @override
  String get labsAircraftLandingLabSubtitle =>
      'Fliege den Sinkwinkel, die Distanz und die Geschwindigkeit, die ein Flugzeug sicher landen lassen';

  @override
  String get labsAircraftLandingLabIntro =>
      'Passe Sinkwinkel und Geschwindigkeit an und drücke dann Anflug testen, um zu sehen, wie das Flugzeug die Strecke fliegt und wo es aufsetzt.';

  @override
  String get labsAircraftLandingLabFreePlayCaption =>
      'Probier\'s aus: Ziehe an den Reglern und drücke dann Anflug testen.';

  @override
  String get labsAircraftLandingFindTheTimeTitle => 'Finde die Zeit';

  @override
  String get labsAircraftLandingFindTheTimeSubtitle =>
      'Finde heraus, wie lange der Flug zur Landebahn dauert';

  @override
  String get labsAircraftLandingDescentLineTitle => 'Folge der Sinkfluglinie';

  @override
  String get labsAircraftLandingDescentLineSubtitle =>
      'Passe deinen Sinkwinkel an eine Ziel-Gleitlinie an';

  @override
  String get labsAircraftLandingGlidePathTitle => 'Lande auf dem Gleitpfad';

  @override
  String get labsAircraftLandingGlidePathSubtitle =>
      'Wähle Winkel und Geschwindigkeit, um sicher auf der Landebahn zu landen';

  @override
  String get labsAircraftLandingVectorApproachTitle => 'Vektor-Anflug';

  @override
  String get labsAircraftLandingVectorApproachSubtitle =>
      'Passe horizontale und vertikale Geschwindigkeit an einen Ziel-Anflug an';

  @override
  String labsAircraftLandingDescentAngleLabel(int degrees) {
    return 'Sinkwinkel: $degrees°';
  }

  @override
  String labsAircraftLandingAirspeedLabel(int metresPerSecond) {
    return 'Fluggeschwindigkeit: $metresPerSecond m/s';
  }

  @override
  String get labsAircraftLandingTestApproachButton => 'Anflug testen';

  @override
  String labsAircraftLandingFindTheTimeDiagramLabel(
      int distanceM, int speedMps) {
    return 'Ein Flugzeug $distanceM Meter von der Landebahn entfernt, mit einer Geschwindigkeit von $speedMps Metern pro Sekunde.';
  }

  @override
  String labsAircraftLandingFindTheTimeSpeedLabel(int speedMps) {
    return 'Geschwindigkeit: $speedMps m/s';
  }

  @override
  String get labsAircraftLandingFindTheTimeQuestion =>
      'Wie lange dauert es, bis die Landebahn erreicht wird?';

  @override
  String get labsAircraftLandingFindTheTimeHintButton => 'Tipp';

  @override
  String get labsAircraftLandingFindTheTimeHintText =>
      'Zeit = Distanz ÷ Geschwindigkeit.';

  @override
  String get labsAircraftLandingFindTheTimeMission =>
      'Nutze die gezeigte Distanz und Geschwindigkeit, um herauszufinden, wie lange der Flug zur Landebahn dauert.';

  @override
  String get labsAircraftLandingFindTheTimeWhereUsed =>
      'Piloten und Fluglotsen schaetzen staendig die Zeit bis zur Landebahn aus Geschwindigkeit und Distanz, um sichere Landungen zu staffeln.';

  @override
  String get labsAircraftLandingFindTheTimeCorrect =>
      'Richtig — du hast die Zeit bis zur Landebahn gefunden.';

  @override
  String get labsAircraftLandingFindTheTimeIncorrect =>
      'Noch nicht ganz. Versuche, die Distanz durch die Geschwindigkeit zu teilen.';

  @override
  String labsAircraftLandingFindTheTimeReveal(int seconds) {
    return 'Die richtige Zeit ist $seconds Sekunden.';
  }

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatToDo =>
      'Lies die gezeigte Distanz und Geschwindigkeit ab und wähle dann die passende Zeit aus den Optionen.';

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatToNotice =>
      'Beachte, dass eine hoehere Geschwindigkeit bei gleicher Distanz immer eine kuerzere Zeit bedeutet.';

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatItMeans =>
      'Zeit, Distanz und Geschwindigkeit hängen immer über Zeit = Distanz ÷ Geschwindigkeit zusammen — dieselbe Beziehung gilt für jede Reise, nicht nur für Flüge.';

  @override
  String get labsAircraftLandingDescentLineTestButton => 'Meine Linie testen';

  @override
  String get labsAircraftLandingDescentLineMission =>
      'Passe deinen Sinkwinkel an, bis deine Linie mit der gestrichelten Ziellinie uebereinstimmt.';

  @override
  String get labsAircraftLandingDescentLineWhereUsed =>
      'Eine geforderte Steigung zu treffen kommt immer dann vor, wenn ein Weg, eine Rampe oder ein Rohr einer festen Neigung folgen muss.';

  @override
  String get labsAircraftLandingDescentLineCorrect =>
      'Gut gemacht — deine Linie stimmt mit dem Ziel-Gleitpfad ueberein.';

  @override
  String get labsAircraftLandingDescentLineIncorrect =>
      'Noch nicht. Vergleiche, wie steil deine Linie im Vergleich zur gestrichelten Ziellinie ist.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatToDo =>
      'Bewege den Sinkwinkel-Regler, bis deine durchgezogene Linie genau auf der gestrichelten Ziellinie liegt, und teste sie dann.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatToNotice =>
      'Beachte, dass ein steilerer Winkel die Linie schneller fallen lässt — eine grössere negative Steigung.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatItMeans =>
      'Der Sinkwinkel ist die Steigung der Linie: Hoehenaenderung geteilt durch zurueckgelegte Distanz, geschrieben als y = mx + c mit einem negativen m.';

  @override
  String get labsAircraftLandingGlidePathSafe =>
      'Sanfte Landung — genau auf der Landebahn.';

  @override
  String get labsAircraftLandingGlidePathTooSteep =>
      'Zu steil — das Flugzeug ist vor der Landebahn aufgesetzt.';

  @override
  String get labsAircraftLandingGlidePathTooShallow =>
      'Zu flach — das Flugzeug war hinter der Landebahn noch in der Luft.';

  @override
  String get labsAircraftLandingGlidePathMission =>
      'Wähle Winkel und Geschwindigkeit und teste dann deinen Anflug, um sicher auf der Landebahn zu landen.';

  @override
  String get labsAircraftLandingGlidePathWhereUsed =>
      'Jede echte Landung balanciert einen sicheren Sinkwinkel gegen Geschwindigkeit und Distanz, um genau an der richtigen Stelle aufzusetzen.';

  @override
  String labsAircraftLandingGlidePathTouchdownError(int metres) {
    return '$metres Meter von der Landebahnschwelle entfernt.';
  }

  @override
  String get labsAircraftLandingGlidePathHelpWhatToDo =>
      'Passe Winkel und Geschwindigkeit an und drücke dann Anflug testen, um zu sehen, wo das Flugzeug tatsächlich aufsetzt.';

  @override
  String get labsAircraftLandingGlidePathHelpWhatToNotice =>
      'Beachte, wie sich der Aufsetzpunkt ändert, wenn du den Winkel änderst, auch wenn die Geschwindigkeit gleich bleibt.';

  @override
  String get labsAircraftLandingGlidePathHelpWhatItMeans =>
      'tan(Winkel) = Höhe ÷ Distanz — genau dieses Verhältnis sorgt dafür, dass eine Landung genau auf der Landebahn aufsetzt statt zu kurz oder zu weit.';

  @override
  String labsAircraftLandingVectorHorizontalLabel(int metresPerSecond) {
    return 'Horizontale Geschwindigkeit: $metresPerSecond m/s';
  }

  @override
  String labsAircraftLandingVectorVerticalLabel(int metresPerSecond) {
    return 'Vertikale Geschwindigkeit: $metresPerSecond m/s';
  }

  @override
  String labsAircraftLandingVectorResultantLabel(int metresPerSecond) {
    return 'Kombinierte (resultierende) Geschwindigkeit: $metresPerSecond m/s';
  }

  @override
  String get labsAircraftLandingVectorApproachMission =>
      'Passe die horizontale und vertikale Geschwindigkeitskomponente an den Ziel-Anflug an.';

  @override
  String get labsAircraftLandingVectorApproachWhereUsed =>
      'Eine horizontale und eine vertikale Geschwindigkeit zu einem resultierenden Vektor zu kombinieren ist genau die Art, wie ein echter Flugpfad oder jede 2D-Bewegung mathematisch beschrieben wird.';

  @override
  String get labsAircraftLandingVectorApproachCorrect =>
      'Richtig — deine Komponenten stimmen mit dem Ziel-Anflug ueberein.';

  @override
  String get labsAircraftLandingVectorApproachIncorrect =>
      'Noch nicht. Vergleiche deine horizontale und vertikale Geschwindigkeit mit dem Ziel.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatToDo =>
      'Passe die Regler für horizontale und vertikale Geschwindigkeit an und teste dann deinen Anflug.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatToNotice =>
      'Beachte, wie sich die resultierende Geschwindigkeit und der Sinkflugpfad ändern, wenn du eine der beiden Komponenten anpasst.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatItMeans =>
      'Jede Geschwindigkeit lässt sich in eine horizontale und eine vertikale Komponente zerlegen und mit dem Satz des Pythagoras zur resultierenden Geschwindigkeit zusammensetzen.';

  @override
  String get labsTryAgainButton => 'Nochmal versuchen';

  @override
  String get labsHelpButton => 'Hilfe';

  @override
  String get labsNarrationReplayButton => 'Wiederholen';

  @override
  String get labsNarrationSectionLabel => 'CAPTAIN-MATH-ANSAGE';

  @override
  String get labsNarrationOnOffLabel => 'Ansage';

  @override
  String get labsNarrationTextOnlyLabel =>
      'Nur Text (keine gesprochene Ausgabe)';

  @override
  String get labsNarrationSpeedLabel => 'Geschwindigkeit';

  @override
  String get labsNarrationSpeedSlower => 'Langsamer';

  @override
  String get labsNarrationSpeedNormal => 'Normal';

  @override
  String get labsNarrationSpeedFaster => 'Schneller';

  @override
  String get labsHelpTitle => 'Hilfe';

  @override
  String get labsHelpWhatToDo => 'Was zu tun ist';

  @override
  String get labsHelpWhatToNotice => 'Worauf zu achten ist';

  @override
  String get labsHelpWhatItMeans => 'Was die Mathematik bedeutet';

  @override
  String get labsHelpWhereUsed => 'Wo das verwendet wird';

  @override
  String get labsFirstUseTitle => 'Bevor du startest';

  @override
  String get labsFirstUseGotItButton => 'Verstanden';

  @override
  String get labsGuidanceLevelLabel => 'Fuehrungsstufe';

  @override
  String get labsGuidanceExplorer => 'Entdecker';

  @override
  String get labsGuidanceBuilder => 'Baumeister';

  @override
  String get labsGuidanceNavigator => 'Navigator';

  @override
  String get labsDirectionAway => 'Von dir weg';

  @override
  String get labsDirectionRight => 'Rechts';

  @override
  String get labsDirectionToward => 'Zu dir hin';

  @override
  String get labsDirectionLeft => 'Links';

  @override
  String get labsFlightPathLabMission =>
      'Richte das Flugzeug auf das gelbe Ziel, dann drücke Testflug, um zu sehen, wo es landet.';

  @override
  String labsFlightPathLabHeadingLabel(String direction, int degrees) {
    return 'Richtung: $direction  •  Kurs: $degrees°';
  }

  @override
  String labsFlightPathLabHeadingNavigatorLabel(String bearing) {
    return 'Kurs: $bearing';
  }

  @override
  String get labsFlightPathLabHeadingHelper =>
      'Drehe das, um zu wählen, wohin das Flugzeug zeigt';

  @override
  String get labsFlightPathLabSpeedHelper =>
      'Wähle, wie weit das Flugzeug fliegen soll';

  @override
  String labsFlightPathLabTargetExplanation(int distance, String bearing) {
    return 'Die gelbe Markierung ist dein Ziel. Sie ist $distance km entfernt, auf einer Peilung von $bearing.';
  }

  @override
  String get labsFlightPathLabPredictionPrompt =>
      'Bevor du testest: landest du zu kurz, genau im Ziel oder darueber hinaus?';

  @override
  String get labsFlightPathLabPredictShort => 'Zu kurz';

  @override
  String get labsFlightPathLabPredictOnTarget => 'Im Ziel';

  @override
  String get labsFlightPathLabPredictOver => 'Darueber hinaus';

  @override
  String get labsFlightPathLabHelpWhatToDo =>
      'Stelle Kurs und Geschwindigkeit ein, mache wenn gefragt eine Vorhersage, dann drücke Testflug.';

  @override
  String get labsFlightPathLabHelpWhatToNotice =>
      'Achte darauf, wie weit vom Ziel das Flugzeug landet und in welche Richtung du anpassen musst.';

  @override
  String get labsFlightPathLabHelpWhatItMeans =>
      'Ein gleichbleibender Kurs und eine gleichbleibende Geschwindigkeit führen über eine feste Zeit immer zu genau einem Landepunkt — das ist Geschwindigkeit, Strecke und Zeit zusammen mit einer Richtung.';

  @override
  String get labsFlightPathLabFirstUseStep1 =>
      'Richte das Flugzeug auf das gelbe Ziel.';

  @override
  String get labsFlightPathLabFirstUseStep2 =>
      'Wähle, wie weit das Flugzeug fliegen soll.';

  @override
  String get labsFlightPathLabFirstUseStep3 =>
      'Druecke Testflug, um zu sehen, wo es landet.';

  @override
  String get labsDataDetectiveMission =>
      'Sage voraus, was mit Mittelwert und Median passiert, dann entferne den ungewoehnlichen Wert, um es herauszufinden.';

  @override
  String labsDataDetectiveOutlierExplanation(int outlier) {
    return 'Ein Wert, $outlier, sticht aus den anderen heraus — er ist viel hoeher oder tiefer als die uebrigen. Das nennt man einen Ausreisser.';
  }

  @override
  String labsDataDetectiveBeforeAfter(String meanBefore, String meanAfter,
      String medianBefore, String medianAfter) {
    return 'Mittelwert: $meanBefore → $meanAfter. Median: $medianBefore → $medianAfter.';
  }

  @override
  String get labsDataDetectiveHelpWhatToDo =>
      'Schau dir die Werte an, sage voraus, ob sich Mittelwert oder Median stärker ändert, dann entferne den Ausreisser, um die Antwort zu sehen.';

  @override
  String get labsDataDetectiveHelpWhatToNotice =>
      'Achte darauf, wie stark sich der Mittelwert im Vergleich zum Median verändert, sobald der Ausreisser weg ist.';

  @override
  String get labsDataDetectiveHelpWhatItMeans =>
      'Der Mittelwert nutzt jeden Wert, daher kann ihn ein extremer Wert stark verschieben. Der Median haengt nur von der mittleren Position ab, darum bewegt er sich kaum.';

  @override
  String get labsDataDetectiveFirstUseStep1 =>
      'Schau dir die Liste der Werte an — einer sticht heraus.';

  @override
  String get labsDataDetectiveFirstUseStep2 =>
      'Sage voraus, was sich stärker ändert: Mittelwert oder Median.';

  @override
  String get labsDataDetectiveFirstUseStep3 =>
      'Entferne den Ausreisser und decke die Antwort auf.';

  @override
  String get labsAlgebraBalanceMission =>
      'Halte beide Seiten im Gleichgewicht, bis x allein steht.';

  @override
  String labsAlgebraBalanceStep1RemoveButton(int value) {
    return 'Entferne $value von beiden Seiten';
  }

  @override
  String labsAlgebraBalanceStep1AddButton(int value) {
    return 'Addiere $value zu beiden Seiten';
  }

  @override
  String labsAlgebraBalanceStep2DivideButton(int value) {
    return 'Teile beide Seiten durch $value';
  }

  @override
  String get labsAlgebraBalanceHelpWhatToDo =>
      'Entferne zuerst die Zahl, dann teile, um x allein stehen zu lassen.';

  @override
  String get labsAlgebraBalanceHelpWhatToNotice =>
      'Achte darauf, dass sich beide Waagschalen immer gemeinsam und um den gleichen Betrag ändern — die Gleichung bleibt immer wahr.';

  @override
  String get labsAlgebraBalanceHelpWhatItMeans =>
      'Dieselbe Operation auf beiden Seiten einer Gleichung anzuwenden haelt sie im Gleichgewicht — so kannst du sicher bis auf x vereinfachen.';

  @override
  String get labsAlgebraBalanceFirstUseStep1 =>
      'Schau dir die Gleichung und die Waage darunter an.';

  @override
  String get labsAlgebraBalanceFirstUseStep2 =>
      'Nutze die Knöpfe, um beide Seiten gemeinsam zu vereinfachen.';

  @override
  String get labsAlgebraBalanceFirstUseStep3 =>
      'Mach weiter, bis x allein steht.';

  @override
  String labsFractionBuilderMission(int numerator, int denominator) {
    return 'Fuelle $numerator von $denominator gleichen Teilen.';
  }

  @override
  String get labsFractionBuilderTapGuidance =>
      'Tippe auf ein Segment, um es zu füllen, oder nochmal, um es zu leeren.';

  @override
  String labsFractionBuilderSymbolicResult(int numerator, int denominator) {
    return '$numerator/$denominator — $numerator gleiche(r) Teil(e) von $denominator gefüllt.';
  }

  @override
  String get labsFractionBuilderHelpWhatToDo =>
      'Tippe Segmente, bis die gefüllte Anzahl zum Bruch passt, dann drücke Prüfen.';

  @override
  String get labsFractionBuilderHelpWhatToNotice =>
      'Achte darauf, dass der Nenner die Gesamtzahl gleicher Teile ist und der Zähler, wie viele gefüllt sind.';

  @override
  String get labsFractionBuilderHelpWhatItMeans =>
      'Ein Bruch zählt gleiche Teile eines Ganzen — dieselbe Idee, egal ob Balken, Pizza oder Messbecher.';

  @override
  String get labsFractionBuilderFirstUseStep1 =>
      'Schau, wie viele Teile zu füllen sind.';

  @override
  String get labsFractionBuilderFirstUseStep2 =>
      'Tippe Segmente, um sie zu füllen.';

  @override
  String get labsFractionBuilderFirstUseStep3 =>
      'Druecke Pruefen, um zu sehen, ob du den Bruch getroffen hast.';

  @override
  String labsNumberLineExplorerMission(String target) {
    return 'Bewege den Punkt auf $target.';
  }

  @override
  String labsNumberLineExplorerStartInstruction(String min) {
    return 'Starte bei $min und bewege den Punkt zum Ziel.';
  }

  @override
  String labsNumberLineExplorerMoveRight(String distance) {
    return 'Bewege $distance weiter nach rechts';
  }

  @override
  String labsNumberLineExplorerMoveLeft(String distance) {
    return 'Bewege $distance weiter nach links';
  }

  @override
  String get labsNumberLineExplorerIncreaseButton => 'Nach rechts';

  @override
  String get labsNumberLineExplorerDecreaseButton => 'Nach links';

  @override
  String get labsNumberLineExplorerHelpWhatToDo =>
      'Ziehe den Punkt, oder nutze die Pfeilknöpfe, um den Zielwert zu erreichen, dann drücke Prüfen.';

  @override
  String get labsNumberLineExplorerHelpWhatToNotice =>
      'Achte darauf, wie die Position des Punktes seinem Wert entspricht — weiter rechts ist eine groessere Zahl, weiter links eine kleinere.';

  @override
  String get labsNumberLineExplorerHelpWhatItMeans =>
      'Ein Zahlenstrahl zeigt jede Zahl der Reihe nach, in beiden Richtungen von null, einschliesslich negativer Zahlen und Dezimalzahlen.';

  @override
  String get labsNumberLineExplorerFirstUseStep1 =>
      'Schau, wo der Punkt startet.';

  @override
  String get labsNumberLineExplorerFirstUseStep2 =>
      'Ziehe den Punkt, oder nutze die Pfeilknoepfe, zum Ziel.';

  @override
  String get labsNumberLineExplorerFirstUseStep3 =>
      'Druecke Pruefen, um zu sehen, ob du es erreicht hast.';

  @override
  String labsMissionOf(int current, int total) {
    return 'Auftrag $current von $total';
  }

  @override
  String get labsDirectionUp => 'Hoch';

  @override
  String get labsDirectionUpRight => 'Hoch-rechts';

  @override
  String get labsDirectionDownRight => 'Runter-rechts';

  @override
  String get labsDirectionDown => 'Runter';

  @override
  String get labsDirectionDownLeft => 'Runter-links';

  @override
  String get labsDirectionUpLeft => 'Hoch-links';

  @override
  String get labsCompassNorth => 'Norden';

  @override
  String get labsCompassNortheast => 'Nordosten';

  @override
  String get labsCompassEast => 'Osten';

  @override
  String get labsCompassSoutheast => 'Suedosten';

  @override
  String get labsCompassSouth => 'Sueden';

  @override
  String get labsCompassSouthwest => 'Suedwesten';

  @override
  String get labsCompassWest => 'Westen';

  @override
  String get labsCompassNorthwest => 'Nordwesten';

  @override
  String labsFlightPathLabHeadingExplorerLabel(String direction, int degrees) {
    return 'Richtung: $direction ($degrees°)';
  }

  @override
  String labsFlightPathLabHeadingCompassLabel(String compass, String bearing) {
    return '$compass • Kurs: $bearing';
  }

  @override
  String get labsFlightPathLabTapTargetHint =>
      'Tipp: Tippe auf das Ziel, um automatisch zu zielen';

  @override
  String get labsFlightPathLabDragCue => 'Ziehe das Flugzeug, um es zu drehen';

  @override
  String get labsFlightPathLabNarrationIntroExplorer =>
      'Ziele mit dem Flugzeug auf das gelbe Ziel und drücke dann Testflug, um zu sehen, wo es landet.';

  @override
  String get labsFlightPathLabNarrationIntroBuilder =>
      'Wähle Kurs und Geschwindigkeit, sage die Landung voraus und teste dann deine Vorhersage.';

  @override
  String get labsFlightPathLabNarrationIntroNavigator =>
      'Wähle einen Kurs und eine Geschwindigkeit; die Verschiebung ergibt sich aus Kurs und Geschwindigkeit-mal-Zeit als ein einziger Vektor.';

  @override
  String get labsFlightPathLabNarrationResultNearMissExplorer =>
      'Ganz nah dran! Versuche eine etwas andere Geschwindigkeit oder Richtung und teste erneut.';

  @override
  String get labsFlightPathLabNarrationResultNearMissBuilder =>
      'Du bist nahe am Ziel gelandet. Prüfe, ob du etwas zu früh oder zu spät bist, und passe Geschwindigkeit oder Kurs leicht an.';

  @override
  String get labsFlightPathLabNarrationResultNearMissNavigator =>
      'Die resultierende Verschiebung liegt nahe am Zielvektor, aber nicht exakt — verfeinere Kurs und/oder Geschwindigkeit und teste erneut.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarExplorer =>
      'Gute Richtung! Aber das Flugzeug ist zu weit geflogen. Versuche eine langsamere Geschwindigkeit.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarBuilder =>
      'Der Kurs stimmt, aber du bist weiter geflogen als die Zielentfernung. Behalte die Richtung bei und verringere die Geschwindigkeit.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarNavigator =>
      'Der Kurs entspricht dem Zielvektor; der Betrag (Geschwindigkeit × Zeit) übersteigt ihn — verringere die Geschwindigkeit, um die Verschiebung zu verkürzen.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortExplorer =>
      'Gute Richtung! Aber das Flugzeug ist nicht weit genug geflogen. Versuche eine schnellere Geschwindigkeit.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortBuilder =>
      'Der Kurs stimmt, aber du bist nicht weit genug geflogen. Behalte die Richtung bei und erhöhe die Geschwindigkeit.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortNavigator =>
      'Der Kurs entspricht dem Zielvektor; der Betrag reicht nicht aus — erhöhe die Geschwindigkeit, um die Verschiebung zu verlängern.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceExplorer =>
      'Die Entfernung stimmt, aber das Flugzeug zeigt in die falsche Richtung. Drehe es zum gelben Ziel.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceBuilder =>
      'Du bist die richtige Entfernung geflogen, aber in die falsche Richtung. Passe den Kurs zum Zielpeilung an und behalte die Geschwindigkeit bei.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceNavigator =>
      'Der Betrag stimmt, aber die Peilung weicht ab — drehe den Kurs zur Zielpeilung, ohne die Geschwindigkeit zu ändern.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceExplorer =>
      'Das Flugzeug zeigt in die falsche Richtung und ist die falsche Entfernung geflogen. Ziele auf das Ziel und wähle dann eine Geschwindigkeit.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceBuilder =>
      'Sowohl Richtung als auch Entfernung müssen angepasst werden. Ziele erneut auf die Zielpeilung und wähle dann eine passende Geschwindigkeit.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceNavigator =>
      'Sowohl Peilung als auch Betrag weichen vom Zielvektor ab — korrigiere zuerst den Kurs, dann die Geschwindigkeit für die geforderte Entfernung.';

  @override
  String get labsFlightPathLabNarrationCompletionExplorer =>
      'Genau richtig! Du hast das Flugzeug ausgerichtet und die passende Geschwindigkeit gewählt, um genau im Ziel zu landen.';

  @override
  String get labsFlightPathLabNarrationCompletionBuilder =>
      'Genau richtig! Kurs und Geschwindigkeit auf ein Ziel abzustimmen ist genau so, wie echte Flugpläne erstellt werden.';

  @override
  String get labsFlightPathLabNarrationCompletionNavigator =>
      'Exakte Übereinstimmung: Der Verschiebungsvektor (Peilung und Betrag) entspricht dem Zielvektor — genau so funktionieren Flugplanung und Navigation in der Praxis.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedExplorer =>
      'Das ist derselbe Versuch wie zuvor. Ändere Richtung oder Geschwindigkeit, bevor du erneut testest.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedBuilder =>
      'Du hast genau denselben Kurs und dieselbe Geschwindigkeit erneut getestet. Ändere eines von beidem vor dem nächsten Test.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedNavigator =>
      'Kurs und Geschwindigkeit sind unverändert gegenüber dem letzten Versuch — verändere mindestens eine Variable, um neue Informationen zu gewinnen.';

  @override
  String get labsFlightPathLabNarrationHintInactivityExplorer =>
      'Noch da? Ziehe das Flugzeug oder bewege den Geschwindigkeitsregler.';

  @override
  String get labsFlightPathLabNarrationHintInactivityBuilder =>
      'Lass dir Zeit — ziehe das Flugzeug, um es auszurichten, oder passe die Geschwindigkeit an, wann immer du bereit bist.';

  @override
  String get labsFlightPathLabNarrationHintInactivityNavigator =>
      'Seit einiger Zeit keine Eingabe erfasst — passe Kurs oder Geschwindigkeit an, um fortzufahren.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongExplorer =>
      'Nicht ganz — überlege, ob du nach links oder rechts musst, und versuche es erneut.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongBuilder =>
      'Vergleiche deinen Wert mit dem Ziel: bewege dich um die Differenz darauf zu und prüfe erneut.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongNavigator =>
      'Der Wert weicht um mehr als einen Schritt vom Ziel ab — passe um den erforderlichen Schritt an und teste erneut.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseExplorer =>
      'Ganz nah dran! Nur ein kleiner Schritt entfernt — versuche es noch einmal.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseBuilder =>
      'Du bist einen Schritt vom Ziel entfernt. Passe um einen einzigen Schritt an und prüfe erneut.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseNavigator =>
      'Der Wert liegt innerhalb eines Schritts vom Ziel — eine einzige Anpassung sollte genügen.';

  @override
  String get labsNumberLineExplorerNarrationCompletionExplorer =>
      'Genau richtig! Du hast die exakte Position des Ziels auf der Linie gefunden.';

  @override
  String get labsNumberLineExplorerNarrationCompletionBuilder =>
      'Genau richtig! Einen Wert seiner Position zuzuordnen ist genau das, was eine Zahlenlinie darstellt.';

  @override
  String get labsNumberLineExplorerNarrationCompletionNavigator =>
      'Exakte Übereinstimmung: Die Position des Werts auf der Linie entspricht genau seinem Zahlenwert, einschliesslich Vorzeichen und Betrag.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedExplorer =>
      'Das ist derselbe Punkt wie zuvor — bewege ihn, bevor du erneut prüfst.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedBuilder =>
      'Du hast denselben Wert erneut geprüft. Bewege ihn um mindestens einen Schritt vor der nächsten Prüfung.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedNavigator =>
      'Der Wert ist unverändert gegenüber der letzten Prüfung — passe ihn vor dem erneuten Test an.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityExplorer =>
      'Noch da? Ziehe die Markierung oder nutze die Plus/Minus-Tasten.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityBuilder =>
      'Lass dir Zeit — ziehe die Markierung oder nutze die Plus/Minus-Tasten, wann immer du bereit bist.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityNavigator =>
      'Seit einiger Zeit keine Eingabe erfasst — passe den Wert an, um fortzufahren.';

  @override
  String get labsFractionBuilderNarrationResultWrongExplorer =>
      'Nicht die richtige Anzahl an Teilen — zähle die gefüllten Segmente und vergleiche mit dem Ziel.';

  @override
  String get labsFractionBuilderNarrationResultWrongBuilder =>
      'Vergleiche die gefüllten Segmente mit dem Zähler und füge eines hinzu oder entferne eines, um es anzupassen.';

  @override
  String get labsFractionBuilderNarrationResultWrongNavigator =>
      'Die Anzahl gefüllter Segmente muss genau dem Zähler entsprechen — passe um die Differenz an.';

  @override
  String get labsFractionBuilderNarrationCompletionExplorer =>
      'Genau das! Du hast genau die richtige Anzahl an Teilen gefüllt.';

  @override
  String get labsFractionBuilderNarrationCompletionBuilder =>
      'Genau das! Gefüllte Teile gegen einen Zähler zu zählen ist genau das, was ein Bruch darstellt.';

  @override
  String get labsFractionBuilderNarrationCompletionNavigator =>
      'Exakte Übereinstimmung: gefüllte Segmente entsprechen dem Zähler über dem gezeigten Nenner, passend zum definierenden Verhältnis des Bruchs.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedExplorer =>
      'Dieselbe Anzahl wie zuvor — ändere sie, bevor du erneut prüfst.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedBuilder =>
      'Du hast dieselbe gefüllte Anzahl erneut geprüft. Ändere sie vor der nächsten Prüfung.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedNavigator =>
      'Die gefüllte Anzahl ist unverändert gegenüber der letzten Prüfung — passe sie vor dem erneuten Test an.';

  @override
  String get labsFractionBuilderNarrationHintInactivityExplorer =>
      'Noch da? Tippe auf ein Segment, um es zu füllen oder zu leeren.';

  @override
  String get labsFractionBuilderNarrationHintInactivityBuilder =>
      'Lass dir Zeit — tippe auf Segmente, um die Anzahl anzupassen, wann immer du bereit bist.';

  @override
  String get labsFractionBuilderNarrationHintInactivityNavigator =>
      'Seit einiger Zeit keine Eingabe erfasst — tippe auf ein Segment, um fortzufahren.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepExplorer =>
      'Entferne zuerst die Zahl, dividiere dann, um x zu finden.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepBuilder =>
      'Entferne zuerst die Konstante von beiden Seiten, dividiere dann beide Seiten durch den Koeffizienten von x.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepNavigator =>
      'Wende zuerst die inverse additive Operation an, dann die inverse multiplikative Operation, um x zu isolieren.';

  @override
  String get labsAlgebraBalanceNarrationCompletionExplorer =>
      'Gelöst! Du hast den Wert von x gefunden.';

  @override
  String get labsAlgebraBalanceNarrationCompletionBuilder =>
      'Gelöst! Jede Gleichung dieser Form wird gelöst, indem man die Konstante entfernt und dann dividiert.';

  @override
  String get labsAlgebraBalanceNarrationCompletionNavigator =>
      'Gelöst: x wird durch inverse Operationen auf beiden Seiten isoliert, wobei die Gleichheit stets erhalten bleibt.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityExplorer =>
      'Noch da? Versuche die erste Schaltfläche, um die Zahl zu entfernen.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityBuilder =>
      'Lass dir Zeit — entferne die Konstante und dividiere dann, wann immer du bereit bist.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityNavigator =>
      'Seit einiger Zeit keine Eingabe erfasst — wende die nächste inverse Operation an, um fortzufahren.';

  @override
  String get labsDataDetectiveNarrationResultWrongExplorer =>
      'Nicht ganz — schau, wie stark sich jeder Durchschnitt verändert hat, und wähle erneut.';

  @override
  String get labsDataDetectiveNarrationResultWrongBuilder =>
      'Vergleiche, wie stark sich Mittelwert und Median jeweils verändert haben, und sage dann erneut voraus, welcher sich stärker verschoben hat.';

  @override
  String get labsDataDetectiveNarrationResultWrongNavigator =>
      'Überprüfe die berechneten Verschiebungen erneut: sage voraus, welche Kennzahl sich stärker verändert hat.';

  @override
  String get labsDataDetectiveNarrationCompletionExplorer =>
      'Richtig! Du hast erkannt, welchen Durchschnitt der Ausreisser am stärksten beeinflusst.';

  @override
  String get labsDataDetectiveNarrationCompletionBuilder =>
      'Richtig! Zu erkennen, welche Kennzahl ein Ausreisser am stärksten verzerrt, ist genau die Kernidee dieses Labors.';

  @override
  String get labsDataDetectiveNarrationCompletionNavigator =>
      'Richtig: Die Kennzahl mit der grösseren Verschiebung reagiert empfindlicher auf den Ausreisser, passend zur Empfindlichkeit des Mittelwerts gegenüber Extremwerten im Vergleich zum Median.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedExplorer =>
      'Dieselbe Vermutung wie zuvor — versuche die andere.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedBuilder =>
      'Du hast erneut dieselbe Kennzahl vorhergesagt. Erwäge die andere Option.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedNavigator =>
      'Dieselbe Vorhersage wurde wiederholt — überdenke sie anhand der berechneten Verschiebungswerte.';

  @override
  String get labsDataDetectiveNarrationHintInactivityExplorer =>
      'Noch da? Wähle Mittelwert oder Median und tippe dann auf Aufdecken.';

  @override
  String get labsDataDetectiveNarrationHintInactivityBuilder =>
      'Lass dir Zeit — wähle eine Vorhersage und tippe auf Aufdecken, wann immer du bereit bist.';

  @override
  String get labsDataDetectiveNarrationHintInactivityNavigator =>
      'Seit einiger Zeit keine Eingabe erfasst — wähle eine Vorhersage, um fortzufahren.';

  @override
  String get labsFractionBuilderNarrationIntro =>
      'Tippe auf Segmente, um den Bruch zu füllen, und prüfe dann deine Antwort.';

  @override
  String get labsNumberLineExplorerNarrationIntro =>
      'Bewege die Markierung zum Zielwert und prüfe dann deine Antwort.';

  @override
  String get labsAlgebraBalanceNarrationIntro =>
      'Nutze die Waage-Operationen, um x Schritt für Schritt zu isolieren.';

  @override
  String get labsDataDetectiveNarrationIntro =>
      'Sage voraus, welchen Durchschnitt der Ausreisser am stärksten beeinflusst, und decke dann die Antwort auf.';

  @override
  String get allieLabel => 'Allie';

  @override
  String get familyMathsEntryTitle => 'Familien-Mathe';

  @override
  String get familyMathsWelcomeTitle => 'Willkommen';

  @override
  String get familyMathsWelcomeBody =>
      'Deinem Kind bei Mathe zu helfen, braucht kein perfektes Wissen. Kleine Gespräche. Einfache Spiele. Neugier. Beständigkeit. Den Rest übernehmen wir.';

  @override
  String get familyMathsAllieIntro =>
      'Du musst dich nicht an jede Schulmethode erinnern. Wähle ein Thema. Ich schlage eine fünfminütige Aktivität vor, die deinem Kind hilft, mathematisch zu denken.';

  @override
  String get familyMathsPhilosophyTagline =>
      'Eltern müssen nicht zu Lehrpersonen werden.';

  @override
  String get familyMathsStartActivityButton => 'Familienaktivität starten';

  @override
  String get familyMathsBrowseTopicsButton => 'Themen durchsuchen';

  @override
  String get familyMathsLibraryTitle => 'Familienaktivitäten';

  @override
  String get familyMathsEmptyCategory =>
      'Noch keine Aktivitäten zu diesem Thema. Weitere sind unterwegs.';

  @override
  String familyActivityAgeRange(int min, int max) {
    return '$min-$max Jahre';
  }

  @override
  String familyActivityTimeRange(int min, int max) {
    return '$min-$max Min.';
  }

  @override
  String get familyActivityMaterialsLabel => 'Benötigtes Material';

  @override
  String get familyActivityWhatYourChildLearnsLabel => 'Was dein Kind lernt';

  @override
  String get familyActivityLetsExploreLabel => 'Gemeinsam entdecken';

  @override
  String get familyActivityQuestionsToAskLabel => 'Fragen zum Stellen';

  @override
  String get familyActivityMisconceptionsLabel => 'Häufige Missverständnisse';

  @override
  String get familyActivityTryTomorrowLabel => 'Morgen ausprobieren';

  @override
  String get familyActivityStudioConnectionLabel => 'Verbindung zum Studio';

  @override
  String get familyMathsCategoryNumberSense => 'Zahlverständnis';

  @override
  String get familyMathsCategoryAddition => 'Addition';

  @override
  String get familyMathsCategorySubtraction => 'Subtraktion';

  @override
  String get familyMathsCategoryMultiplication => 'Multiplikation';

  @override
  String get familyMathsCategoryDivision => 'Division';

  @override
  String get familyMathsCategoryFractions => 'Brüche';

  @override
  String get familyMathsCategoryDecimals => 'Dezimalzahlen';

  @override
  String get familyMathsCategoryRatio => 'Verhältnis';

  @override
  String get familyMathsCategoryPercentages => 'Prozente';

  @override
  String get familyMathsCategoryGeometry => 'Geometrie';

  @override
  String get familyMathsCategoryMeasurement => 'Messen';

  @override
  String get familyMathsCategoryAlgebra => 'Algebra';

  @override
  String get familyMathsCategoryPatterns => 'Muster';

  @override
  String get familyMathsCategoryLogic => 'Logik';

  @override
  String get familyMathsCategorySpatialReasoning => 'Räumliches Denken';

  @override
  String get familyMathsReassurance1 =>
      'Du musst die Antwort nicht sofort wissen.';

  @override
  String get familyMathsReassurance2 =>
      'Bitte dein Kind zu erklären, was ihm auffällt.';

  @override
  String get familyMathsReassurance3 =>
      'Eine falsche Antwort kann ein nützliches Gespräch auslösen.';

  @override
  String get familyMathsReassurance4 =>
      'Fünf konzentrierte Minuten reichen aus.';

  @override
  String get familyMathsReassurance5 =>
      'Lass dein Kind die Gegenstände auswählen.';

  @override
  String get familyMathsReassurance6 =>
      'Probiert eine andere Darstellung aus, wenn die erste nicht hilft.';

  @override
  String get onboardingFamilyRoleDetailTitle => 'Erzähl uns von deiner Familie';

  @override
  String get onboardingFamilyRoleDetailSub =>
      'Ein paar kurze Fragen, damit wir richtig helfen können.';

  @override
  String get onboardingFamilyLearnerNamesLabel =>
      'Name(n) der lernenden Person(en)';

  @override
  String get onboardingFamilyLearnerNamesSub =>
      'Füge mindestens einen Namen hinzu – weitere kannst du später ergänzen.';

  @override
  String get onboardingFamilyAddAnotherLearner =>
      'Weitere lernende Person hinzufügen';

  @override
  String get onboardingFamilyLearnerContextTitle => 'Wo steht dein Kind?';

  @override
  String get onboardingFamilyLearnerContextSub =>
      'So können wir passende Aktivitäten und Themen vorschlagen.';

  @override
  String get onboardingFamilyGoalTitle => 'Was führt dich hierher?';

  @override
  String get onboardingFamilyGoalSub =>
      'Wähle, was dir gerade am wichtigsten ist – du kannst das später ändern.';

  @override
  String get onboardingFamilyGoalHomework => 'Bei Hausaufgaben helfen';

  @override
  String get onboardingFamilyGoalUnderstandMethods =>
      'Heutige Lösungswege verstehen';

  @override
  String get onboardingFamilyGoalBuildConfidence => 'Selbstvertrauen aufbauen';

  @override
  String get onboardingFamilyGoalPractiseTogether => 'Gemeinsam üben';

  @override
  String get onboardingFamilyGoalPrepareExam => 'Auf eine Prüfung vorbereiten';

  @override
  String get onboardingFamilyGoalMonitorProgress => 'Fortschritt verfolgen';

  @override
  String get onboardingFamilyGoalSupportStruggling =>
      'Eine lernende Person unterstützen, der Mathematik schwerfällt';

  @override
  String get onboardingFamilyActivityLengthLabel =>
      'Bevorzugte Dauer der Aktivität';

  @override
  String get onboardingFamilyActivityLengthShort => 'ca. 10 Minuten';

  @override
  String get onboardingFamilyActivityLengthMedium => 'ca. 20 Minuten';

  @override
  String get onboardingFamilyActivityLengthLong => 'ca. 30 Minuten';

  @override
  String get onboardingFamilyPreferencesTitle => 'Fast geschafft';

  @override
  String get onboardingFamilyPreferencesSub =>
      'Noch ein paar optionale Extras, dann kann es losgehen.';

  @override
  String get onboardingFamilyAllieIntro =>
      'Du musst nicht gleich alles erklären.';

  @override
  String get onboardingFamilyNotificationsLabel => 'Sanfte Erinnerungen';

  @override
  String get onboardingFamilyNotificationsSub =>
      'Optional – gelegentliche Hinweise zu eurer Familienaktivität.';

  @override
  String get onboardingFamilyPinLabel => 'Eltern-PIN festlegen (optional)';

  @override
  String get onboardingFamilyPinSub =>
      'Schützt Familien-Mathe und Inhalte für Eltern auf einem gemeinsam genutzten Gerät. Du kannst die PIN stattdessen auch später in den Einstellungen festlegen.';

  @override
  String get onboardingFamilyFinishButton => 'Weiter zu Family Studio';

  @override
  String get recallTopicNumber => 'Zahlen';

  @override
  String get recallTopicRatioAndProportion =>
      'Verhältnisse und Proportionalität';

  @override
  String get recallTopicAlgebra => 'Algebra';

  @override
  String get recallTopicGeometryAndMeasures => 'Geometrie und Masse';

  @override
  String get recallTopicStatistics => 'Statistik';

  @override
  String get recallTopicProbability => 'Wahrscheinlichkeit';

  @override
  String get familyStudioHubTitle => 'Family Studio';

  @override
  String get familyStudioHubOpeningPromise =>
      'Eltern müssen nicht zu Lehrpersonen werden.';

  @override
  String get familyStudioHubSupportingCopy =>
      'Wähle ein Thema, eine kurze Aktivität oder ein Hausaufgabenziel. Math Intelligence hilft dir beim Einstieg.';

  @override
  String get familyStudioHubAllieMessage =>
      'Frag zuerst, was deinem Kind auffällt.';

  @override
  String get familyStudioProfileEntrySubtitle =>
      'Aktivitäten, Hausaufgabenhilfe und Fortschritt für deine Familie.';

  @override
  String get familyStudioPrimaryActionStartActivity =>
      'Familienaktivität starten';

  @override
  String get familyStudioPrimaryActionHomework => 'Bei Hausaufgaben helfen';

  @override
  String get familyStudioPrimaryActionLearning => 'Sehen, was mein Kind lernt';

  @override
  String get familyStudioPrimaryActionGuides => 'Elternratgeber ansehen';

  @override
  String get familyStudioSectionTodaysActivityTitle =>
      'Familienaktivität des Tages';

  @override
  String get familyStudioSectionTodaysActivitySubtitle =>
      'Ein fester Vorschlag für heute, aus Familien-Mathe.';

  @override
  String get familyStudioSectionHomeworkCompanionTitle =>
      'Hausaufgabenbegleiter';

  @override
  String get familyStudioSectionHomeworkCompanionSubtitle =>
      'Eine kurze, fest zusammengestellte Einheit für die heutigen Hausaufgaben.';

  @override
  String get familyStudioSectionLearningTitle => 'Was dein Kind lernt';

  @override
  String get familyStudioSectionLearningSubtitle => 'Letzte Übungsthemen.';

  @override
  String get familyStudioSectionExplainTitle => 'Diesen Lösungsweg erklären';

  @override
  String get familyStudioSectionExplainSubtitle => 'Öffne die Formelsammlung.';

  @override
  String get familyStudioSectionConversationStartersTitle =>
      'Gesprächsanstösse';

  @override
  String get familyStudioSectionConversationStartersSubtitle =>
      'Fragen für die gemeinsame Arbeit.';

  @override
  String get familyStudioSectionParentRecallCardsTitle => 'Eltern-Merkkarten';

  @override
  String get familyStudioSectionParentRecallCardsSubtitle =>
      'Warmherzige, praktische Tipps — keine Pruefungsfragen.';

  @override
  String get familyStudioSectionFractionsRatioTitle =>
      'Brüche und Verhältnisse';

  @override
  String get familyStudioSectionFractionsRatioSubtitle =>
      'Familien-Mathe-Aktivitäten zu diesem Thema.';

  @override
  String get familyStudioSectionMentalMathsTitle => 'Gemeinsam Kopfrechnen';

  @override
  String get familyStudioSectionMentalMathsSubtitle =>
      'Schnelle Zahlenaufgaben zu zweit.';

  @override
  String get familyStudioSectionCubeSpatialTitle =>
      'Würfel und räumliches Denken';

  @override
  String get familyStudioSectionCubeSpatialSubtitle =>
      'Gemeinsam bauen und betrachten.';

  @override
  String get familyStudioSectionProgressTitle => 'Fortschritt auf einen Blick';

  @override
  String get familyStudioSectionProgressSubtitle =>
      'Bearbeitete Themen, Stärken und Bereiche zum Wiederholen.';

  @override
  String get familyStudioSectionTutorToolsTitle =>
      'Werkzeuge für Tutorinnen und Tutoren';

  @override
  String get familyStudioSectionTutorToolsSubtitle =>
      'Lernende Person wählen, Übungen zuweisen, Notiz hinzufügen.';

  @override
  String get familyStudioPinReminderTitle => 'Family Studio schützen';

  @override
  String get familyStudioPinReminderBody =>
      'Erstelle eine Eltern-PIN, um Aufgaben, Berichte und Lerneinstellungen zu schützen.';

  @override
  String get familyStudioPinReminderSetPinButton => 'PIN festlegen';

  @override
  String get familyStudioPinReminderLaterButton => 'Später erinnern';

  @override
  String get familyStudioTodayStartButton => 'Diese Aktivität starten';

  @override
  String get familyStudioLearningNoDataYet =>
      'Noch keine Übungseinheiten – hier erscheinen bald die letzten Themen.';

  @override
  String get familyStudioLearningTopicSubtitle =>
      'Kürzlich beim Üben bearbeitet.';

  @override
  String get familyStudioConversationAllieMessage =>
      'Ein Fehler kann ein nützliches Gespräch eröffnen.';

  @override
  String get familyStudioHomeworkTopicLabel => 'Thema';

  @override
  String get familyStudioHomeworkTimeLabel => 'Verfügbare Zeit';

  @override
  String familyStudioHomeworkMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get familyStudioHomeworkHelpTypeLabel => 'Gewünschte Unterstützung';

  @override
  String get familyStudioHomeworkHelpUnderstandMethod =>
      'Den Lösungsweg verstehen';

  @override
  String get familyStudioHomeworkHelpPractiseTogether => 'Gemeinsam üben';

  @override
  String get familyStudioHomeworkHelpReviewMistakes => 'Fehler besprechen';

  @override
  String get familyStudioHomeworkHelpPrepareTomorrow =>
      'Auf morgen vorbereiten';

  @override
  String get familyStudioHomeworkHelpBuildConfidence =>
      'Selbstvertrauen aufbauen';

  @override
  String get familyStudioHomeworkGenerateButton => 'Einheit erstellen';

  @override
  String get familyStudioHomeworkEmptySession =>
      'Für diese Kombination gibt es noch keinen Vorschlag – versuche ein anderes Thema oder eine andere Zeit.';

  @override
  String get familyStudioProgressRecentTopics => 'Kürzlich bearbeitete Themen';

  @override
  String get familyStudioProgressActivitiesCompleted =>
      'Abgeschlossene Aktivitäten';

  @override
  String get familyStudioProgressAreasToRevisit => 'Bereiche zum Wiederholen';

  @override
  String get familyStudioProgressSuggestedActivity =>
      'Vorgeschlagene Familienaktivität';

  @override
  String get familyStudioProgressNoDataYet =>
      'Noch nicht genug Daten – das füllt sich, sobald deine Familie die App nutzt.';

  @override
  String get familyStudioTutorChooseLearnerLabel => 'Lernende Person wählen';

  @override
  String get familyStudioTutorAssignLabel => 'Zuweisen';

  @override
  String get familyStudioTutorAssignPractice => 'Übungen zuweisen';

  @override
  String get familyStudioTutorAssignRecallCards => 'Merkkarten zuweisen';

  @override
  String familyStudioTutorCompletionLabel(int count) {
    return 'Bisher $count abgeschlossene interaktive Labore';
  }

  @override
  String get familyStudioTutorNotesLabel => 'Notizen';

  @override
  String get familyStudioTutorNotesHint =>
      'Eine kurze Notiz für das nächste Mal';

  @override
  String get appearanceThemeTitle => 'Darstellung';

  @override
  String get appearanceThemeSub =>
      'Wähle, wie Math Intelligence aussieht – passend zu deinem Gerät, oder wähle Dunkel oder Hell.';

  @override
  String get appearanceThemeSystem => 'System';

  @override
  String get appearanceThemeDark => 'Dunkel';

  @override
  String get appearanceThemeLight => 'Hell';

  @override
  String get appearanceAccessibilityHeading => 'BARRIEREFREIHEIT';

  @override
  String get appearanceReadingSizeTitle => 'Textgrösse';

  @override
  String get appearanceReadingSizeSub =>
      'Textgrösse Klein, Standard oder Gross';

  @override
  String get appearanceTouchTargetsTitle => 'Tippflächen 44 px';

  @override
  String get appearanceTouchTargetsSub => 'Ergonomische Bedienelemente';

  @override
  String get appearanceTypographyTitle => 'Klare Typografie';

  @override
  String get appearanceTypographySub => 'Gut lesbare Schrift in allen Grössen';

  @override
  String get appearanceResetOnboardingHeading => 'EINFÜHRUNG ZURÜCKSETZEN';

  @override
  String get appearanceResetOnboardingSub =>
      'Setzt die App-Einführung zurück, damit du die Ersteinrichtung erneut durchlaufen kannst.';

  @override
  String get numberSenseLabTitle => 'Zahlensinn-Labor';

  @override
  String get numberSenseModeGuided => 'Geführt';

  @override
  String get numberSenseModeFreeExplore => 'Frei erkunden';

  @override
  String get numberSenseExampleEquivalenceTitle =>
      'Einen gleichwertigen Bruch bilden';

  @override
  String get numberSenseExampleEquivalenceTask =>
      'Zeige ein Halbes mit gleichen Teilen.';

  @override
  String get numberSenseExamplePlacementTitle => 'Einen Bruch platzieren';

  @override
  String get numberSenseExamplePlacementTask =>
      'Setze drei Achtel auf den Zahlenstrahl.';

  @override
  String get numberSenseExampleComparisonTitle => 'Brüche vergleichen';

  @override
  String get numberSenseExampleComparisonTask =>
      'Wähle, wie sich diese Brüche zueinander verhalten.';

  @override
  String numberSenseTarget(String fraction) {
    return 'Ziel: $fraction';
  }

  @override
  String get numberSenseCompareLessThan => 'Kleiner als';

  @override
  String get numberSenseCompareEqualTo => 'Gleich';

  @override
  String get numberSenseCompareGreaterThan => 'Grösser als';

  @override
  String get numberSenseComplete => 'Gefunden!';

  @override
  String get numberSenseReset => 'Zurücksetzen';

  @override
  String get numberSenseLabDescription =>
      'Stammbrüche bilden, platzieren und vergleichen.';

  @override
  String get appearanceResetOnboardingButton => 'Einführung zurücksetzen';

  @override
  String get numberSenseFreeExploreInstruction =>
      'Wähle ein Modell und tippe dann auf gleiche Teile oder tippe auf einen Punkt bzw. ziehe ihn, um Brüche zu erkunden.';

  @override
  String get numberSenseClearExplore => 'Leeren';

  @override
  String get numberSenseScopeStatement =>
      'Dieses Einstiegsmodell Ganzes–Teil unterstützt nur 2, 3, 4, 6 oder 8 gleiche Teile. Hundertstel werden auf dem Präzisionsstrahl unterstützt; andere, nicht unterstützte Nenner brauchen einen Präzisions- oder vergrösserten Strahl.';

  @override
  String get numberSenseWholePartModel => 'Ganzes-Teil-Streifen';

  @override
  String get numberSensePrecisionLine => 'Präzisionsstrahl';

  @override
  String get numberSenseExampleHundredthsTitle => 'Ein Hundertstel finden';

  @override
  String get numberSenseExampleHundredthsTask =>
      'Finde ein Hundertstel auf dem vergrösserten Zahlenstrahl. Jeder Schritt ist ein Hundertstel.';

  @override
  String get numberSenseHundredthsExploreInstruction =>
      'Wähle ein Hundertstel von 0.00 bis 0.10. Tippe auf einen beschrifteten Punkt oder ziehe entlang des Strahls.';

  @override
  String get numberSenseHundredthsLineLabel =>
      'Vergrösserter Zahlenstrahl von 0.00 bis 0.10, in Hundertstel eingeteilt';

  @override
  String numberSenseHundredthsSelectionExplanation(
      String fraction, String decimal, int count) {
    return '$fraction bedeutet $decimal: $count von 100 gleichen Teilen.';
  }

  @override
  String numberSenseHundredthsIncorrectFeedback(String decimal) {
    return 'Du hast $decimal gewählt. Ein Hundertstel ist der nächste Strich nach 0.00: Wähle 0.01.';
  }

  @override
  String get numberSenseHundredthsZeroExplanation =>
      'Null steht am Anfang des Strahls.';

  @override
  String get numberSenseHundredthsZeroGuidedFeedback =>
      '0.00 ist null. Ein Hundertstel ist der erste Strich rechts davon: 0.01.';

  @override
  String numberSenseGuidedWrongAdjacent(
      String selected, String direction, String target) {
    return 'Nicht ganz. Du hast $selected gewählt. Geh einen Strich nach $direction, um $target zu erreichen.';
  }

  @override
  String numberSenseGuidedWrongGeneral(String selected, String target) {
    return 'Nicht ganz. Du hast $selected gewählt. Das Ziel ist $target. Ändere die eingefärbten gleichen Teile, um die Zielmenge zu zeigen.';
  }

  @override
  String numberSenseGuidedWrongPartition(String selected, String target) {
    return 'Nicht ganz. Du hast $selected gewählt. Das Ziel ist $target. Wähle gleiche Teile, mit denen sich der Zielbruch zeigen lässt.';
  }

  @override
  String numberSenseGuidedWrongEquivalenceWhole(
      String selected, String target) {
    return '$selected ist ein Ganzes, nicht $target. Färbe die Hälfte der gleichen Teile ein.';
  }

  @override
  String get numberSenseGuidedDirectionLeft => 'links';

  @override
  String get numberSenseGuidedDirectionRight => 'rechts';

  @override
  String get numberSenseEqualPartsLabel => 'Gleiche Teile';

  @override
  String get numberSenseCompareSharedLineLabel =>
      'Gemeinsamer Zahlenstrahl von null bis eins. Der Kreis markiert den linken Bruch, die Raute den rechten Bruch.';

  @override
  String get numberSenseCompareLeftMarkerSemantics =>
      'Markierung auf dem Zahlenstrahl für zwei Drittel, 2/3';

  @override
  String get numberSenseCompareRightMarkerSemantics =>
      'Markierung auf dem Zahlenstrahl für drei Viertel, 3/4';

  @override
  String numberSenseComparisonCorrectResultDynamic(
      String leftFraction, String relation, String rightFraction) {
    return 'Richtig: $leftFraction $relation $rightFraction.';
  }

  @override
  String numberSenseComparisonIncorrectResultDynamic(
      String leftFraction, String relationWords, String rightFraction) {
    return 'Nicht ganz. $leftFraction ist $relationWords $rightFraction.';
  }

  @override
  String numberSenseComparisonProofDynamic(
      int leftNumerator,
      int rightDenominator,
      int leftProduct,
      int rightNumerator,
      int leftDenominator,
      int rightProduct,
      String relation,
      String leftFraction,
      String rightFraction) {
    return '$leftNumerator × $rightDenominator = $leftProduct; $rightNumerator × $leftDenominator = $rightProduct; da $leftProduct $relation $rightProduct, gilt $leftFraction $relation $rightFraction.';
  }

  @override
  String get numberSenseCompareLessThanWords => 'kleiner als';

  @override
  String get numberSenseCompareEqualWords => 'gleich';

  @override
  String get numberSenseCompareGreaterThanWords => 'grösser als';

  @override
  String numberSenseCompareMarkerExplanation(
      String fraction, String decimal, int numerator, int denominator) {
    return '$fraction = $decimal – $numerator von $denominator gleichen Teilen';
  }

  @override
  String get numberSenseComparisonCorrectLabel => 'Richtig';

  @override
  String get numberSenseComparisonReviewLabel => 'Vergleich überprüfen';

  @override
  String numberSenseSkillProgress(int current, int total, String name) {
    return 'Fertigkeit $current von $total: $name';
  }

  @override
  String get numberSenseSkillPlaceFraction => 'Einen Bruch platzieren';

  @override
  String get numberSenseSkillMakeEquivalent =>
      'Einen gleichwertigen Bruch bilden';

  @override
  String get numberSenseSkillCompareFractions => 'Brüche vergleichen';

  @override
  String get numberSenseSkillFindOneHundredth => 'Ein Hundertstel finden';

  @override
  String get numberSensePractiseThis => 'Das üben';

  @override
  String get numberSenseNextSkill => 'Nächste Fertigkeit';

  @override
  String get numberSenseChooseSkill => 'Fertigkeit wählen';

  @override
  String get numberSenseChooseComparisonType => 'Art des Vergleichs wählen';

  @override
  String get numberSenseSkillSheetClose => 'Schliessen';

  @override
  String get numberSenseFocusSameDenominator => 'Gleicher Nenner';

  @override
  String get numberSenseFocusSameNumerator => 'Gleicher Zähler';

  @override
  String get numberSenseFocusEquivalent => 'Gleichwertige Brüche';

  @override
  String get numberSenseFocusCompareToHalf => 'Mit einem Halben vergleichen';

  @override
  String get numberSenseFocusMixed => 'Gemischtes Üben';

  @override
  String numberSenseComparisonExplanationEquivalent(
      String leftFraction, String rightFraction) {
    return '$leftFraction hat denselben Wert wie $rightFraction. Beide liegen an derselben Stelle auf dem Zahlenstrahl.';
  }

  @override
  String numberSenseComparisonExplanationSameDenominator(
      String unit,
      int largerCount,
      int smallerCount,
      String leftFraction,
      String relation,
      String rightFraction) {
    return 'Bei beiden Brüchen geht es um $unit. $largerCount $unit sind mehr als $smallerCount $unit, also gilt $leftFraction $relation $rightFraction.';
  }

  @override
  String numberSenseComparisonExplanationSameNumerator(
      int numerator,
      String largerUnit,
      String smallerUnit,
      String largerFraction,
      String relation,
      String smallerFraction) {
    return 'Beide Brüche zeigen $numerator Teile. $largerUnit sind grössere Stücke als $smallerUnit, also gilt $largerFraction $relation $smallerFraction.';
  }

  @override
  String numberSenseComparisonExplanationBenchmarkHalf(
      String halfEquivalent,
      String otherFraction,
      String unit,
      String direction,
      String leftFraction,
      String relation,
      String rightFraction) {
    return 'Ein Halbes ist $halfEquivalent. Da $otherFraction ein $unit $direction als $halfEquivalent ist, gilt $leftFraction $relation $rightFraction.';
  }

  @override
  String get numberSenseComparisonHalf => 'Halbes';

  @override
  String get numberSenseComparisonThird => 'Drittel';

  @override
  String get numberSenseComparisonFourth => 'Viertel';

  @override
  String get numberSenseComparisonSixth => 'Sechstel';

  @override
  String get numberSenseComparisonEighth => 'Achtel';

  @override
  String get numberSenseComparisonHalves => 'Halbe';

  @override
  String get numberSenseComparisonThirds => 'Drittel';

  @override
  String get numberSenseComparisonFourths => 'Viertel';

  @override
  String get numberSenseComparisonSixths => 'Sechstel';

  @override
  String get numberSenseComparisonEighths => 'Achtel';

  @override
  String get numberSenseComparisonCapHalves => 'Halbe';

  @override
  String get numberSenseComparisonCapThirds => 'Drittel';

  @override
  String get numberSenseComparisonCapFourths => 'Viertel';

  @override
  String get numberSenseComparisonCapSixths => 'Sechstel';

  @override
  String get numberSenseComparisonCapEighths => 'Achtel';

  @override
  String get numberSenseComparisonMore => 'mehr';

  @override
  String get numberSenseComparisonLess => 'weniger';

  @override
  String get numberSenseAnotherExample => 'Ein anderes Beispiel';

  @override
  String get numberSenseExamplePlacementTaskHalf =>
      'Setze ein Halbes auf den Zahlenstrahl.';

  @override
  String get numberSenseExamplePlacementTaskTwoThirds =>
      'Setze zwei Drittel auf den Zahlenstrahl.';

  @override
  String numberSenseExampleEquivalenceTaskParts(int count) {
    return 'Zeige ein Halbes mit $count gleichen Teilen.';
  }

  @override
  String numberSenseExampleHundredthsTitleCount(int count) {
    return '$count Hundertstel finden';
  }

  @override
  String numberSenseExampleHundredthsTaskCount(int count) {
    return 'Finde $count Hundertstel auf dem vergrösserten Zahlenstrahl. Jeder Schritt ist ein Hundertstel.';
  }

  @override
  String numberSenseHundredthsTargetEquationDynamic(
      String fraction, String decimal) {
    return '$fraction = $decimal';
  }

  @override
  String numberSenseHundredthsIncorrectFeedbackTarget(
      String decimal, int count, String target) {
    return 'Du hast $decimal gewählt. Zähle $count Striche rechts von 0.00, um $target zu erreichen.';
  }

  @override
  String numberSenseHundredthsZeroGuidedFeedbackTarget(
      int count, String target) {
    return '0.00 ist null. Zähle $count Striche nach rechts, um $target zu erreichen.';
  }

  @override
  String get pandaPortionsTitle => 'Panda Portions';

  @override
  String get pandaPortionsSubtitle =>
      'Teile einen Apfel gerecht und entdecke Brüche.';

  @override
  String get pandaPortionsMenuIntro =>
      'Wähle, wo du beginnen möchtest. Du kannst die Lektion jederzeit wechseln.';

  @override
  String get pandaPortionsGuidedPathTitle => 'Geführter Weg';

  @override
  String get pandaPortionsGuidedPathDescription =>
      'Gleiche Teile, dann Halbe, dann Viertel – Schritt für Schritt.';

  @override
  String get pandaPortionsPractiseHalvesTitle => 'Halbe üben';

  @override
  String get pandaPortionsPractiseHalvesDescription =>
      'Teile einen Apfel in 2 gleiche Teile.';

  @override
  String get pandaPortionsPractiseQuartersTitle => 'Viertel üben';

  @override
  String get pandaPortionsPractiseQuartersDescription =>
      'Teile einen Apfel in 4 gleiche Teile.';

  @override
  String pandaPortionsGuidedStep(int step, int total) {
    return 'Geführter Weg · Schritt $step von $total';
  }

  @override
  String get pandaPortionsLessonEqualPartsTitle => 'Gleiche Teile';

  @override
  String get pandaPortionsLessonEqualPartsPurpose =>
      'Finde den Apfel, der gerecht geteilt ist.';

  @override
  String get pandaPortionsLessonHalvesTitle => 'Halbe';

  @override
  String get pandaPortionsLessonHalvesPurpose =>
      'Gib dem Panda einen halben Apfel.';

  @override
  String get pandaPortionsLessonQuartersTitle => 'Viertel';

  @override
  String get pandaPortionsLessonQuartersPurpose =>
      'Gib dem Panda ein Viertel eines Apfels.';

  @override
  String get pandaPortionsPromptEqualParts =>
      'Auf welchem Teller ist ein Apfel in gleiche Teile geteilt?';

  @override
  String get pandaPortionsPromptHalves => 'Gib dem Panda ein Halbes.';

  @override
  String get pandaPortionsPromptQuarters => 'Gib dem Panda ein Viertel.';

  @override
  String get pandaPortionsTeachEqualParts =>
      'Brüche sind gleiche Teile eines Ganzen.';

  @override
  String get pandaPortionsSuccessEqualParts =>
      'Ja – alle Teile auf diesem Teller sind gleich gross.';

  @override
  String pandaPortionsSuccessFedPart(int parts, String fraction) {
    return 'Du hast dem Panda 1 von $parts gleichen Teilen gegeben: $fraction.';
  }

  @override
  String pandaPortionsSuccessAte(int parts, String fraction) {
    return 'Der Panda hat 1 von $parts gleichen Teilen gegessen. Das ist $fraction.';
  }

  @override
  String pandaPortionsRemainingLeft(String fraction) {
    return '$fraction des Apfels ist übrig.';
  }

  @override
  String get pandaPortionsMisconceptionUnequal =>
      'Diese Teile sind nicht gleich gross, also sind es keine Halben oder Viertel.';

  @override
  String get pandaPortionsIncorrectSelection =>
      'Versuch es noch einmal. Suche einen gleichen Teil des ganzen Apfels.';

  @override
  String get pandaPortionsHintEqualParts =>
      'Wenn gerecht geteilt wird, sind alle Teile gleich gross. Vergleiche die Teile auf jedem Teller.';

  @override
  String get pandaPortionsHintHalves =>
      'Halbe sind 2 gleiche Teile. Beide Teile eines ganzen Apfels sind gleich gross.';

  @override
  String get pandaPortionsHintQuarters =>
      'Viertel sind 4 gleiche Teile. Alle 4 Teile eines ganzen Apfels sind gleich gross.';

  @override
  String get pandaPortionsRetryEqualParts => 'Ein anderes Beispiel versuchen';

  @override
  String get pandaPortionsRetryHalves => 'Eine andere Hälfte versuchen';

  @override
  String get pandaPortionsRetryQuarters => 'Ein anderes Viertel versuchen';

  @override
  String get pandaPortionsSuggestTryHalves =>
      'Als Nächstes könntest du Halbe ausprobieren.';

  @override
  String get pandaPortionsSuggestTryQuarters =>
      'Als Nächstes könntest du Viertel ausprobieren.';

  @override
  String get pandaPortionsSuggestNewChallenge =>
      'Bereit für eine neue Herausforderung?';

  @override
  String get pandaPortionsWhatNext => 'Wie geht es weiter?';

  @override
  String get pandaPortionsNextLesson => 'Nächste Lektion';

  @override
  String get pandaPortionsKeepPractising => 'Weiter üben';

  @override
  String get pandaPortionsChooseLesson => 'Wähle eine Lektion';

  @override
  String get pandaPortionsResetApple => 'Apfel zurücksetzen';

  @override
  String get pandaPortionsShowHint => 'Zeig mir einen Tipp';

  @override
  String get pandaPortionsHideHint => 'Tipp ausblenden';

  @override
  String get pandaPortionsWholeApple => '1 ganzer Apfel';

  @override
  String pandaPortionsPlateLabel(String plate) {
    return 'Teller $plate';
  }

  @override
  String pandaPortionsPlateEqualSemantic(String plate, int parts) {
    return 'Teller $plate: ein Apfel, in $parts gleiche Teile geschnitten.';
  }

  @override
  String pandaPortionsPlateUnequalSemantic(String plate, int parts) {
    return 'Teller $plate: ein Apfel, in $parts Teile geschnitten, die nicht gleich gross sind.';
  }

  @override
  String pandaPortionsPieceEqualSemantic(
      String plate, int index, int parts, String fraction) {
    return 'Teller $plate, Stück $index von $parts. Ein gleicher Teil: $fraction des Apfels.';
  }

  @override
  String pandaPortionsPieceUnequalSemantic(String plate, int index, int parts) {
    return 'Teller $plate, Stück $index von $parts. Kein gleicher Teil.';
  }

  @override
  String pandaPortionsPlatePiecesSemantic(String plate, int parts) {
    return 'Teller $plate: ein Apfel, in $parts Stücke geschnitten.';
  }

  @override
  String pandaPortionsPlateLargerSmallerSemantic(String plate) {
    return 'Teller $plate: ein Apfel, in 2 Stücke geschnitten, ein grösseres und ein kleineres.';
  }

  @override
  String pandaPortionsPlateMixedSizesSemantic(String plate, int parts) {
    return 'Teller $plate: ein Apfel, in $parts Stücke geschnitten, einige grösser, einige kleiner.';
  }

  @override
  String pandaPortionsPieceSemantic(String plate, int index, int parts) {
    return 'Teller $plate, Stück $index von $parts.';
  }

  @override
  String get pandaPortionsPiecePicked =>
      'Stück ausgewählt. Tippe jetzt auf den Panda, um es ihm zu geben.';

  @override
  String get pandaPortionsFeedPanda => 'Gib dem Panda das Stück';

  @override
  String get pandaPortionsBowlEmpty => 'Die Schale des Pandas ist leer.';

  @override
  String pandaPortionsBowlHas(String fraction) {
    return 'In der Schale des Pandas ist $fraction des Apfels.';
  }

  @override
  String pandaPortionsStripLabel(int fed, int parts) {
    return 'Bruchstreifen: $fed von $parts gleichen Teilen dem Panda gegeben.';
  }

  @override
  String get pandaPortionsStripFed => 'gefüttert';

  @override
  String pandaPortionsChoosePlate(String plate) {
    return 'Teller $plate wählen';
  }

  @override
  String get labsAppliedMathsStudioTitle => 'Studio für angewandte Mathematik';

  @override
  String get labsAppliedMathsStudioSubtitle =>
      'Interaktive Erkundungen zu mathematischen Ideen, die du sehen, bewegen und ausprobieren kannst.';

  @override
  String get labsAppliedMathsStudioIntro =>
      'Wähle eine Erkundung, um eine mathematische Idee mit einem interaktiven Modell zu untersuchen.';

  @override
  String get labsBinomialVolumeLabTitle => 'Binomisches Volumen-Labor';

  @override
  String get labsBinomialVolumeLabSubtitle =>
      'Zieh einen Würfel auseinander, um die Terme von (a + b)³ zu sehen.';

  @override
  String get labsBinomialVolumeLabKind =>
      'Veranschaulichung der binomischen Entwicklung';

  @override
  String get labsBinomialIntro =>
      'Ein Würfel mit der Seitenlänge a + b lässt sich in kleinere Volumen zerlegen. Bewege den Regler, um die Teile auseinanderzuziehen.';

  @override
  String labsBinomialModelSemantic(int percent) {
    return 'Würfelmodell mit der Seitenlänge a + b, in acht Teile zerlegt. Zu $percent Prozent auseinandergezogen.';
  }

  @override
  String get labsBinomialModelHint =>
      'Mit den Pfeiltasten links und rechts wechselst du zwischen den Teilen.';

  @override
  String get labsBinomialExplosionLabel => 'Grad der Zerlegung';

  @override
  String labsBinomialExplosionValue(int percent) {
    return '$percent Prozent';
  }

  @override
  String get labsBinomialAssemble => 'Zusammensetzen';

  @override
  String get labsBinomialAssembleSemantic => 'Würfel zusammensetzen';

  @override
  String get labsBinomialPullApart => 'Auseinanderziehen';

  @override
  String get labsBinomialPullApartSemantic => 'Würfel auseinanderziehen';

  @override
  String get labsBinomialResetView => 'Ansicht zurücksetzen';

  @override
  String get labsBinomialResetViewSemantic => 'Würfelansicht zurücksetzen';

  @override
  String get labsBinomialPiecesHeading => 'Die Teile';

  @override
  String get labsBinomialSelectACubed => 'Block a hoch drei auswählen';

  @override
  String get labsBinomialSelectASquaredB => 'Ein Prisma a Quadrat b auswählen';

  @override
  String get labsBinomialSelectABSquared => 'Ein Prisma a b Quadrat auswählen';

  @override
  String get labsBinomialSelectBCubed => 'Block b hoch drei auswählen';

  @override
  String get labsBinomialOneCube => 'ein Würfel';

  @override
  String get labsBinomialThreePrisms => 'drei Prismen';

  @override
  String get labsBinomialExplainACubed =>
      'Dieser Würfel misst a × a × a, sein Volumen ist also a³. Es gibt genau einen solchen Würfel.';

  @override
  String get labsBinomialExplainASquaredB =>
      'Dieses Prisma misst a × a × b, sein Volumen ist also a²b. Es gibt drei solche Prismen.';

  @override
  String get labsBinomialExplainABSquared =>
      'Dieses Prisma misst a × b × b, sein Volumen ist also ab². Es gibt drei solche Prismen.';

  @override
  String get labsBinomialExplainBCubed =>
      'Dieser Würfel misst b × b × b, sein Volumen ist also b³. Es gibt genau einen solchen Würfel.';

  @override
  String labsBinomialExplainNumeric(int a, int b, int volume) {
    return 'Mit a = $a und b = $b hat jedes davon das Volumen $volume.';
  }

  @override
  String get labsBinomialSelectPrompt =>
      'Tippe auf ein Teil im Modell oder wähle eines aus der Liste, um sein Volumen zu sehen.';

  @override
  String get labsBinomialStepsHeading => 'Geführte Schritte';

  @override
  String get labsBinomialStepsNote =>
      'Wähle einen beliebigen Schritt, in beliebiger Reihenfolge.';

  @override
  String labsBinomialStepChip(int number) {
    return 'Schritt $number';
  }

  @override
  String labsBinomialStepChipSemantic(int number, String title) {
    return 'Schritt $number: $title';
  }

  @override
  String get labsBinomialStep1 => 'Finde den Würfel a³';

  @override
  String get labsBinomialStep2 => 'Finde die drei Prismen a²b';

  @override
  String get labsBinomialStep3 => 'Finde die drei Prismen ab²';

  @override
  String get labsBinomialStep4 => 'Finde den Würfel b³';

  @override
  String get labsBinomialStep5 => 'Zeige die vollständige Entwicklung';

  @override
  String get labsBinomialStepFound =>
      'Gefunden. Jedes passende Teil ist umrandet.';

  @override
  String get labsBinomialStepKeepLooking =>
      'Dieses Teil hat ein anderes Volumen. Such weiter nach dem Teil, um das es in diesem Schritt geht.';

  @override
  String get labsBinomialNextStep => 'Nächster Schritt';

  @override
  String get labsBinomialRevealBody =>
      'Jedes der acht Teile ist ein Term. Fasst man die Teile mit gleichem Volumen zusammen, ergibt sich:';

  @override
  String get labsBinomialDimensionsHeading => 'Seitenlängen';

  @override
  String get labsBinomialSideA => 'Länge a';

  @override
  String get labsBinomialSideB => 'Länge b';

  @override
  String get labsBinomialNumericCheckHeading => 'Zahlenprobe';

  @override
  String labsBinomialNumericCheckSpoken(int side, int aCubed, int aSquaredB,
      int aBSquared, int bCubed, int total) {
    return '$side hoch drei ist gleich $aCubed plus $aSquaredB plus $aBSquared plus $bCubed, also $total.';
  }

  @override
  String get labsBinomialLegendHeading => 'Legende';

  @override
  String get labsBinomialLegendBody =>
      'Jede Kante ist in eine Länge a und eine Länge b geteilt. Jedes Teil ist durch eine Beschriftung und ein Muster gekennzeichnet, nicht nur durch seine Farbe.';

  @override
  String get labsBinomialCompleteHeading =>
      'Du hast die ganze Entwicklung gesehen';

  @override
  String get labsBinomialCompleteBody =>
      'Egal welche Längen du wählst: Die acht Teile füllen immer denselben Würfel mit der Seite a + b.';

  @override
  String get labsBinomialExploreAgain => 'Noch einmal erkunden';

  @override
  String get labsBinomialChooseStep => 'Schritt wählen';

  @override
  String get labsBinomialBackToStudio =>
      'Zurück zum Studio für angewandte Mathematik';

  @override
  String get labsCreateAngleTitle => 'Erstelle den Winkel';

  @override
  String get labsCreateAngleCardSubtitle =>
      'Ziele mit einem Pass oder Schuss, um den Zielwinkel zu erzeugen.';

  @override
  String get labsCreateAngleCardKind => 'Angewandte Erkundung';

  @override
  String get labsCreateAngleIntro =>
      'Ziele den Pass. Zieh den runden Griff vom Ball weg, bis die gestrichelte Passlinie mit der durchgezogenen Grundlinie den Zielwinkel bildet. Prüfe dann deinen Winkel.';

  @override
  String get labsCreateAngleLegend =>
      'Durchgezogene Linie: Grundlinie · Gestrichelte Linie: deine Passrichtung';

  @override
  String get labsCreateAngleTargetsHeading => 'Wähle einen Zielwinkel';

  @override
  String labsCreateAngleDegrees(String angle) {
    return '$angle°';
  }

  @override
  String labsCreateAngleTargetChipSemantic(String target) {
    return 'Zielwinkel $target Grad';
  }

  @override
  String labsCreateAngleTargetChipMatchedSemantic(String target) {
    return 'Zielwinkel $target Grad, erzeugt';
  }

  @override
  String labsCreateAngleTargetReadout(String target) {
    return 'Ziel: $target°';
  }

  @override
  String labsCreateAngleCurrentReadout(String angle) {
    return 'Dein Winkel: $angle°';
  }

  @override
  String labsCreateAngleTargetSemantic(String target) {
    return 'Zielwinkel: $target Grad';
  }

  @override
  String labsCreateAngleCurrentSemantic(String angle) {
    return 'Dein Winkel: $angle Grad';
  }

  @override
  String get labsCreateAnglePitchSemantic =>
      'Fussballfeld. Die durchgezogene Grundlinie zeigt vom Ball nach rechts. Zieh den runden Griff oder benutze die Pfeiltasten, um die gestrichelte Passlinie zu drehen.';

  @override
  String labsCreateAnglePitchValue(String angle) {
    return '$angle Grad';
  }

  @override
  String get labsCreateAngleDecrease => 'Winkel verkleinern';

  @override
  String get labsCreateAngleIncrease => 'Winkel vergrössern';

  @override
  String get labsCreateAngleReset => 'Feld zurücksetzen';

  @override
  String get labsCreateAngleCheck => 'Winkel prüfen';

  @override
  String labsCreateAngleToleranceNote(String tolerance) {
    return 'Es passt, wenn du höchstens $tolerance° vom Ziel entfernt bist.';
  }

  @override
  String get labsCreateAngleKeyboardHint =>
      'Ziehen ist nicht nötig: Benutze die Knöpfe, oder wähle das Feld aus und drücke die Pfeiltasten links und rechts, um jeweils um ein Grad zu drehen.';

  @override
  String labsCreateAngleMatched(String target, String attempted) {
    return 'Du hast einen Winkel von $target° erzeugt. Deine Linie stand bei $attempted°, darum rastet sie jetzt genau auf $target° ein.';
  }

  @override
  String labsCreateAngleTurnWider(
      String attempted, String difference, String target) {
    return 'Dein Winkel beträgt $attempted°. Öffne die Linie um $difference° weiter, um $target° zu erreichen.';
  }

  @override
  String labsCreateAngleTurnNarrower(
      String attempted, String difference, String target) {
    return 'Dein Winkel beträgt $attempted°. Schliesse die Linie um $difference°, um $target° zu erreichen.';
  }

  @override
  String get labsCreateAngleExplain30 =>
      '30° ist ein schmaler Winkel: ein Drittel eines rechten Winkels.';

  @override
  String get labsCreateAngleExplain45 =>
      '45° ist genau ein halber rechter Winkel: der diagonale Pass.';

  @override
  String get labsCreateAngleExplain60 =>
      '60° sind zwei Drittel eines rechten Winkels, eine weitere Drehung als 45°.';

  @override
  String get labsCreateAngleExplain90 =>
      '90° ist ein rechter Winkel: eine Vierteldrehung, senkrecht zur Grundlinie.';

  @override
  String labsCreateAngleNextTarget(String target) {
    return 'Als Nächstes $target° versuchen';
  }

  @override
  String labsCreateAngleProgress(int count, int total) {
    return '$count von $total Zielwinkeln bei diesem Besuch erzeugt';
  }

  @override
  String get labsCreateAngleCompleteTitle => 'Alle vier Winkel erzeugt';

  @override
  String get labsCreateAngleCompleteBody =>
      'Du hast bei diesem Besuch 30°, 45°, 60° und 90° erzeugt. Erkunde noch einmal, wähle ein beliebiges Ziel oder kehre zum Studio für angewandte Mathematik zurück.';

  @override
  String get labsCreateAngleExploreAgain => 'Noch einmal erkunden';

  @override
  String get labsCreateAngleBackToStudio =>
      'Zurück zum Studio für angewandte Mathematik';

  @override
  String get labsCreateAngleSessionNote =>
      'Freiwillige Erkundung. Nichts wird gespeichert: Wenn du diese Seite verlässt, beginnt der nächste Besuch neu.';

  @override
  String get labsPitchCoordinatesTitle => 'Spielfeld-Koordinaten';

  @override
  String get labsPitchCoordinatesCardSubtitle =>
      'Finde und verschiebe Spieler mit Koordinaten auf einem Gitter.';

  @override
  String get labsPitchCoordinatesCardKind => 'Angewandtes Erkunden';

  @override
  String get labsPitchCoordinatesIntro =>
      'Jeder Spieler steht dort, wo sich zwei Gitterlinien kreuzen. Die erste Zahl sagt dir, wie viele Schritte nach rechts oder links vom Ursprung. Die zweite sagt dir, wie viele Schritte nach oben oder unten.';

  @override
  String get labsPitchCoordinatesChooseStart => 'Wo soll das Gitter beginnen?';

  @override
  String get labsPitchCoordinatesCornerStart => 'Beginn an der Ecke';

  @override
  String get labsPitchCoordinatesCornerStartHint =>
      'Der Ursprung ist die Eckfahne. Die Zahlen gehen nach rechts und nach oben.';

  @override
  String get labsPitchCoordinatesCentreStart => 'Beginn in der Mitte';

  @override
  String get labsPitchCoordinatesCentreStartHint =>
      'Der Ursprung liegt in der Spielfeldmitte. Die Zahlen gehen nach rechts, links, oben und unten.';

  @override
  String get labsPitchCoordinatesPromptRead =>
      'Wo steht dieser Spieler? Gib seine Koordinaten ein.';

  @override
  String labsPitchCoordinatesPromptPlace(int x, int y) {
    return 'Stelle den Spieler auf ($x, $y).';
  }

  @override
  String labsPitchCoordinatesPromptTranslate(String move) {
    return 'Verschiebe den Spieler $move. Wo kommt er an?';
  }

  @override
  String get labsPitchCoordinatesPromptInverse =>
      'Welche Verschiebung bringt den Spieler vom Anfang zum Ende?';

  @override
  String labsPitchCoordinatesPromptTransfer(String move) {
    return 'Nur das Gitter: Verschiebe den Spieler $move. Wo kommt er an?';
  }

  @override
  String labsPitchCoordinatesMoveBoth(String h, String v) {
    return '$h und $v';
  }

  @override
  String labsPitchCoordinatesStepsRight(int n) {
    return '$n nach rechts';
  }

  @override
  String labsPitchCoordinatesStepsLeft(int n) {
    return '$n nach links';
  }

  @override
  String labsPitchCoordinatesStepsUp(int n) {
    return '$n nach oben';
  }

  @override
  String labsPitchCoordinatesStepsDown(int n) {
    return '$n nach unten';
  }

  @override
  String get labsPitchCoordinatesNoHorizontal =>
      'keine Schritte nach rechts oder links';

  @override
  String get labsPitchCoordinatesNoVertical =>
      'keine Schritte nach oben oder unten';

  @override
  String labsPitchCoordinatesSelectedWords(String h, String v) {
    return 'Ausgewählt: $h, $v.';
  }

  @override
  String get labsPitchCoordinatesFirstNumber => 'Erste Zahl';

  @override
  String get labsPitchCoordinatesSecondNumber => 'Zweite Zahl';

  @override
  String labsPitchCoordinatesYourPair(int x, int y) {
    return 'Deine Koordinaten: ($x, $y)';
  }

  @override
  String get labsPitchCoordinatesExploreGrid => 'Gitter erkunden';

  @override
  String get labsPitchCoordinatesStepperIncrease => 'Erhöhen';

  @override
  String get labsPitchCoordinatesStepperDecrease => 'Verringern';

  @override
  String get labsPitchCoordinatesConfirmSpot => 'Diese Stelle bestätigen';

  @override
  String get labsPitchCoordinatesConfirmNumbers => 'Diese Zahlen bestätigen';

  @override
  String get labsPitchCoordinatesConfirmMove => 'Diese Verschiebung bestätigen';

  @override
  String get labsPitchCoordinatesMoveRight => 'Einen Schritt nach rechts';

  @override
  String get labsPitchCoordinatesMoveLeft => 'Einen Schritt nach links';

  @override
  String get labsPitchCoordinatesMoveUp => 'Einen Schritt nach oben';

  @override
  String get labsPitchCoordinatesMoveDown => 'Einen Schritt nach unten';

  @override
  String get labsPitchCoordinatesEdgeRight =>
      'Keine weiteren Schritte nach rechts';

  @override
  String get labsPitchCoordinatesEdgeLeft =>
      'Keine weiteren Schritte nach links';

  @override
  String get labsPitchCoordinatesEdgeUp => 'Keine weiteren Schritte nach oben';

  @override
  String get labsPitchCoordinatesEdgeDown =>
      'Keine weiteren Schritte nach unten';

  @override
  String get labsPitchCoordinatesPickHorizontal => 'Rechts oder links';

  @override
  String get labsPitchCoordinatesPickVertical => 'Oben oder unten';

  @override
  String get labsPitchCoordinatesOptRight => 'Rechts';

  @override
  String get labsPitchCoordinatesOptLeft => 'Links';

  @override
  String get labsPitchCoordinatesOptUp => 'Oben';

  @override
  String get labsPitchCoordinatesOptDown => 'Unten';

  @override
  String get labsPitchCoordinatesOptNone => 'Keine Verschiebung';

  @override
  String get labsPitchCoordinatesSteps => 'Schritte';

  @override
  String get labsPitchCoordinatesPlayerUnanswered => 'Spieler';

  @override
  String labsPitchCoordinatesPlayerAnswered(String h, String v, int x, int y) {
    return 'Spieler bei $h, $v: Koordinaten $x, $y';
  }

  @override
  String labsPitchCoordinatesStartMarker(String h, String v) {
    return 'Anfang: $h, $v';
  }

  @override
  String labsPitchCoordinatesFinishMarker(String h, String v) {
    return 'Ende: $h, $v';
  }

  @override
  String get labsPitchCoordinatesSameColumn => 'Gleiche Spalte wie der Spieler';

  @override
  String get labsPitchCoordinatesSameRow => 'Gleiche Zeile wie der Spieler';

  @override
  String get labsPitchCoordinatesOnPlayer => 'Auf dem Spieler';

  @override
  String labsPitchCoordinatesAxisHorizontal(int lo, int hi) {
    return 'Waagrechter Zahlenstrahl, von $lo bis $hi';
  }

  @override
  String labsPitchCoordinatesAxisVertical(int lo, int hi) {
    return 'Senkrechter Zahlenstrahl, von $lo bis $hi';
  }

  @override
  String get labsPitchCoordinatesCorrect => 'Ja, das stimmt.';

  @override
  String get labsPitchCoordinatesFbGeneric =>
      'Noch nicht. Schau bei der ersten Zahl auf rechts oder links, dann bei der zweiten Zahl auf oben oder unten.';

  @override
  String get labsPitchCoordinatesFbOrderSwapped =>
      'Die Zahlen sind vertauscht. Die erste Zahl ist rechts oder links, die zweite oben oder unten.';

  @override
  String get labsPitchCoordinatesFbOriginCounted =>
      'Der Ursprung zählt als 0. Zähle von dort aus jeden Schritt entlang der Linien.';

  @override
  String get labsPitchCoordinatesFbStartNotMoved =>
      'Dort hat der Spieler angefangen. Mach jetzt die Verschiebung.';

  @override
  String get labsPitchCoordinatesFbHorizontalOnly =>
      'Du hast nach rechts oder links verschoben. Verschiebe jetzt auch nach oben oder unten.';

  @override
  String get labsPitchCoordinatesFbVerticalOnly =>
      'Du hast nach oben oder unten verschoben. Verschiebe jetzt auch nach rechts oder links.';

  @override
  String get labsPitchCoordinatesFbBothReversed =>
      'Beide Verschiebungen gingen in die Gegenrichtung. Rechts und oben machen die Zahlen grösser, links und unten kleiner.';

  @override
  String get labsPitchCoordinatesFbHorizontalReversed =>
      'Schau dir die Verschiebung nach rechts oder links an: Rechts macht die erste Zahl grösser, links kleiner.';

  @override
  String get labsPitchCoordinatesFbVerticalReversed =>
      'Schau dir die Verschiebung nach oben oder unten an: Oben macht die zweite Zahl grösser, unten kleiner.';

  @override
  String get labsPitchCoordinatesFbMovesSwapped =>
      'Die beiden Verschiebungen wurden vertauscht. Die Verschiebung nach rechts oder links ändert die erste Zahl.';

  @override
  String get labsPitchCoordinatesFbGaveMove =>
      'Das ist die Verschiebung. Wo kommt der Spieler an?';

  @override
  String get labsPitchCoordinatesFbGaveFinish =>
      'Dort kommt der Spieler an. Welche Verschiebung bringt ihn dorthin?';

  @override
  String get labsPitchCoordinatesFbGaveStart =>
      'Dort hat der Spieler angefangen. Welche Verschiebung bringt ihn zum Ende?';

  @override
  String get labsPitchCoordinatesFbMoveReversed =>
      'Diese Verschiebung geht vom Ende zurück zum Anfang. Geh vom Anfang zum Ende.';

  @override
  String get labsPitchCoordinatesTryAgain => 'Nochmals versuchen';

  @override
  String get labsPitchCoordinatesShowMe => 'Zeig es mir';

  @override
  String get labsPitchCoordinatesNext => 'Weiter';

  @override
  String get labsPitchCoordinatesExploreAgain => 'Nochmals erkunden';

  @override
  String get labsFractionsOfASetTitle => 'Bruchteile einer Menge';

  @override
  String get labsFractionsOfASetCardSubtitle =>
      'Teile eine Sammlung in gleich grosse Gruppen, um einen Bruchteil davon zu finden.';

  @override
  String get labsFractionsOfASetCardKind => 'Zahlenmodell';

  @override
  String get labsFractionsOfASetIntro =>
      'Die untere Zahl sagt, wie viele gleich grosse Gruppen du bildest. Die obere Zahl sagt, wie viele Gruppen du nimmst.';

  @override
  String labsFractionsOfASetPromptFind(int total, String fraction) {
    return 'Was ist $fraction von diesen $total Plättchen?';
  }

  @override
  String labsFractionsOfASetPromptTransfer(int total, String fraction) {
    return '$fraction von $total = ?';
  }

  @override
  String labsFractionsOfASetPromptWhat(int total, int chosen) {
    return '$chosen von diesen $total Plättchen sind gewählt. Welcher Bruchteil der Sammlung ist das?';
  }

  @override
  String labsFractionsOfASetPromptCompare(
      int total, String fractionA, String fractionB) {
    return 'Was ist mehr: $fractionA von $total oder $fractionB von $total?';
  }

  @override
  String labsFractionsOfASetPromptEqual(int groups) {
    return 'Ist das eine faire Aufteilung in $groups gleich grosse Gruppen?';
  }

  @override
  String get labsFractionsOfASetPrediction => 'Deine Antwort';

  @override
  String get labsFractionsOfASetConfirmAnswer => 'Antwort bestätigen';

  @override
  String labsFractionsOfASetStepGroup(int groups) {
    return 'Bilde $groups gleich grosse Gruppen. Tippe auf eine Schale, um ein Plättchen hineinzulegen.';
  }

  @override
  String get labsFractionsOfASetDeal => 'In jede Schale eins legen';

  @override
  String labsFractionsOfASetTakeOneOutOfTray(int index) {
    return 'Eins aus Schale $index herausnehmen';
  }

  @override
  String get labsFractionsOfASetStartAgain => 'Neu beginnen';

  @override
  String labsFractionsOfASetLeftToPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Plättchen zu verteilen',
      one: 'Noch 1 Plättchen zu verteilen',
      zero: 'Alle Plättchen sind verteilt.',
    );
    return '$_temp0';
  }

  @override
  String get labsFractionsOfASetGroupsReady => 'Diese Gruppen sind fertig';

  @override
  String labsFractionsOfASetStepTake(int groups, int n) {
    return 'Nimm $n der $groups Gruppen. Tippe auf die Schalen, die du willst.';
  }

  @override
  String get labsFractionsOfASetTakeConfirm => 'Diese Gruppen nehmen';

  @override
  String labsFractionsOfASetTakeCount(int chosen, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nimm $n Schalen.',
      one: 'Nimm 1 Schale.',
    );
    return '$_temp0 Du hast $chosen gewählt.';
  }

  @override
  String labsFractionsOfASetTray(int groups, int count, int index) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Plättchen',
      one: '1 Plättchen',
      zero: 'leer',
    );
    return 'Schale $index von $groups: $_temp0';
  }

  @override
  String get labsFractionsOfASetChosen => 'gewählt';

  @override
  String get labsFractionsOfASetDifferent => 'anders';

  @override
  String labsFractionsOfASetCollection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sammlung: noch $count Plättchen zu verteilen',
      one: 'Sammlung: noch 1 Plättchen zu verteilen',
      zero: 'Sammlung: leer',
    );
    return '$_temp0';
  }

  @override
  String get labsFractionsOfASetTopNumber => 'Obere Zahl';

  @override
  String labsFractionsOfASetOutOfGroups(int groups) {
    return 'von $groups gleich grossen Gruppen';
  }

  @override
  String get labsFractionsOfASetSame => 'Sie sind gleich viel';

  @override
  String get labsFractionsOfASetYes => 'Ja, sie ist fair';

  @override
  String get labsFractionsOfASetNo => 'Nein, sie ist nicht fair';

  @override
  String labsFractionsOfASetRevealFind(int total, int answer, String fraction) {
    return '$fraction von $total ist $answer.';
  }

  @override
  String labsFractionsOfASetRevealSteps(
      int total, int groups, int n, int size, int answer) {
    return '$total ÷ $groups = $size, dann $n × $size = $answer';
  }

  @override
  String labsFractionsOfASetRevealWhat(
      int total, int chosen, int groups, int n, String fraction) {
    return '$chosen von $total sind $fraction: $n der $groups gleich grossen Gruppen.';
  }

  @override
  String labsFractionsOfASetRevealCompare(
      int total, int valueA, int valueB, String fractionA, String fractionB) {
    return '$fractionA von $total ist $valueA; $fractionB von $total ist $valueB.';
  }

  @override
  String labsFractionsOfASetRevealEqual(int groups, int size) {
    return '$groups Schalen mit je $size.';
  }

  @override
  String get labsFractionsOfASetCorrect => 'Ja, das stimmt.';

  @override
  String labsFractionsOfASetFbDivNum(int groups, int n) {
    return 'Die untere Zahl, $groups, sagt, wie viele gleich grosse Gruppen du bildest. Die obere Zahl, $n, sagt, wie viele davon du nimmst.';
  }

  @override
  String get labsFractionsOfASetFbTookN =>
      'Der Bruchteil bezieht sich auf die ganze Sammlung. Nimm also ganze Gruppen, nicht einzelne Plättchen.';

  @override
  String labsFractionsOfASetFbOneGroup(int n) {
    return 'Das ist eine Gruppe. Die obere Zahl sagt: Nimm $n Gruppen. Zähle sie alle.';
  }

  @override
  String labsFractionsOfASetFbOtherGroups(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'die $n Gruppen',
      one: 'die Gruppe',
    );
    return 'Das zählt die Gruppen, die du nicht genommen hast. Zähle nur $_temp0, die die obere Zahl verlangt.';
  }

  @override
  String get labsFractionsOfASetFbWhole =>
      'Das ist die ganze Sammlung. Der Bruchteil ist nur ein Teil davon.';

  @override
  String labsFractionsOfASetFbFindGeneric(int groups, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n davon',
      one: 'einer davon',
    );
    return 'Bilde $groups gleich grosse Gruppen und zähle dann die Plättchen in $_temp0.';
  }

  @override
  String get labsFractionsOfASetFbObjectCount =>
      'Das ist die Anzahl der gewählten Plättchen. Die obere Zahl zählt Gruppen, nicht Plättchen.';

  @override
  String get labsFractionsOfASetFbGroupSize =>
      'So viele Plättchen sind in einer Gruppe. Die obere Zahl zählt die gewählten Gruppen.';

  @override
  String get labsFractionsOfASetFbNotChosen =>
      'Das zählt die Gruppen, die nicht gewählt sind.';

  @override
  String labsFractionsOfASetFbWhatWhole(int groups) {
    return 'Das wären alle $groups Gruppen: die ganze Sammlung.';
  }

  @override
  String labsFractionsOfASetFbWhatGeneric(int groups) {
    return 'Teile die Plättchen in $groups gleich grosse Gruppen und zähle dann die gewählten Gruppen.';
  }

  @override
  String labsFractionsOfASetFbBiggerDenominator(
      int total, String fractionA, String fractionB) {
    return 'Mehr gleich grosse Gruppen heisst: Jede Gruppe ist kleiner. Darum ist $fractionB von $total weniger als $fractionA von $total.';
  }

  @override
  String get labsFractionsOfASetFbSame =>
      'Verschieden viele gleich grosse Gruppen ergeben verschieden grosse Gruppen. Darum ist es nicht gleich viel.';

  @override
  String get labsFractionsOfASetFbUnequalTrays =>
      'Einige Schalen haben verschieden viele Plättchen, also sind die Gruppen nicht gleich gross. Die Schalen, die abweichen, sind umrandet. «In jede Schale eins legen» teilt fair auf.';

  @override
  String get labsFractionsOfASetFbUnequalAccepted =>
      'Schau noch einmal: Zwei Schalen haben eine andere Anzahl. Sie sind umrandet. Gleich grosse Gruppen haben alle gleich viele.';

  @override
  String labsFractionsOfASetFbEqualRejected(int size) {
    return 'Jede Schale hat $size Plättchen, also sind diese Gruppen gleich gross.';
  }

  @override
  String get labsFractionsOfASetNext => 'Weiter';

  @override
  String get labsFractionsOfASetExploreAgain => 'Nochmals erkunden';

  @override
  String get labsFractionsOfASetBack => 'Zurück';

  @override
  String get labsFractionsOfASetStepperIncrease => 'Erhöhen';

  @override
  String get labsFractionsOfASetStepperDecrease => 'Verringern';

  @override
  String labsFractionsOfASetHalves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Halbe',
      one: 'ein Halb',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetThirds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Drittel',
      one: 'ein Drittel',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetQuarters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Viertel',
      one: 'ein Viertel',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetFifths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fünftel',
      one: 'ein Fünftel',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetSixths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sechstel',
      one: 'ein Sechstel',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetEighths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Achtel',
      one: 'ein Achtel',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetTenths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zehntel',
      one: 'ein Zehntel',
    );
    return '$_temp0';
  }

  @override
  String get earlyMathsEntryIntro =>
      'Wähle einen angenehmen Einstieg. Das Alter ist nur ein Vorschlag, keine Stufe. Es gibt keinen Test, und du kannst jederzeit wechseln.';

  @override
  String get earlyMathsLaneChooserLabel => 'Einstieg wählen';

  @override
  String get earlyMathsLanePlayTitle => 'Mathe spielerisch entdecken';

  @override
  String get earlyMathsLanePlayAges => 'Typisches Alter: 4–5 Jahre';

  @override
  String get earlyMathsLaneKs1Title =>
      'Mathe-Grundlagen KS1 (Lehrplan England)';

  @override
  String get earlyMathsLaneKs1Ages =>
      'Typisches Alter: 5–7 Jahre · Year 1–2 (England)';

  @override
  String get earlyMathsLaneNotSureTitle => 'Ich bin nicht sicher';

  @override
  String get earlyMathsLaneNotSureSubtitle =>
      'Kein Test nötig. Wir schlagen einen sanften ersten Schritt vor.';

  @override
  String get earlyMathsLaneSwitchNote =>
      'Beim Wechseln geht nichts verloren, was dein Kind schon gemacht hat.';

  @override
  String get earlyMathsActivitiesHeading => 'Aktivitäten zum Ausprobieren';

  @override
  String get earlyMathsNotSureHeading => 'Ein sanfter erster Schritt';

  @override
  String get earlyMathsNotSureBody =>
      'Es gibt keine richtige oder falsche Wahl. Probiere diese eine kleine Aktivität aus und schau, wie sie sich anfühlt. Oben kannst du jederzeit einen anderen Einstieg wählen.';

  @override
  String get earlyMathsPandaScope =>
      'Zähle 1 bis 3 Äpfel von 5 ab und sage dann, wie viele übrig bleiben.';

  @override
  String get earlyMathsAbacusTitle => 'Abakus';

  @override
  String get earlyMathsAbacusScope =>
      'Ein interaktives Stellenwert-Werkzeug: Tippe auf die Perlen oder ziehe sie, um Hunderter, Zehner und Einer zu erkunden.';

  @override
  String get earlyMathsParentHeading => 'Für Erwachsene';

  @override
  String get earlyMathsParentCardTitle => 'Aktivitäten mit Eltern';

  @override
  String get earlyMathsParentCardSubtitle =>
      'Kurze Aktivitäten zum gemeinsamen Ausprobieren. Öffnet sich mit deiner Eltern-PIN.';

  @override
  String earlyMathsParentTitlesLine(String titles) {
    return 'Enthält: $titles';
  }

  @override
  String get accessibilitySettingsSubtitle =>
      'Für mehr Komfort und Lesbarkeit anpassen';

  @override
  String get accessibilityReadingSizeSubtitle => 'Angenehme Textgrösse wählen';

  @override
  String get accessibilityReadingSizeSmall => 'Klein';

  @override
  String get accessibilityReadingSizeDefault => 'Standard';

  @override
  String get accessibilityReadingSizeLarge => 'Gross';

  @override
  String get accessibilityReduceMotionTitle => 'Bewegung reduzieren';

  @override
  String get accessibilityReduceMotionSubtitle =>
      'Animationen und Übergänge minimieren';

  @override
  String get accessibilityQuietStudyModeSubtitle =>
      'Inspiriert von Nyepi, einer balinesischen Tradition der Reflexion, Stille und Konzentration – reduziert Captain Math und Tonhinweise';

  @override
  String get accessibilitySoundCuesTitle => 'Tonhinweise';

  @override
  String get accessibilitySoundCuesSubtitle =>
      'Kurze, optionale Töne für Aktionen in den interaktiven Laboren';

  @override
  String onboardingTimeEstimateSeconds(int seconds) {
    return '~$seconds Sekunden';
  }

  @override
  String get lessonEvidenceNotAssessed => 'Noch nicht beurteilt';

  @override
  String get lessonEvidenceAttempted => 'Begonnen: noch nicht genug Nachweise';

  @override
  String get lessonEvidenceDeveloping => 'Im Aufbau';

  @override
  String get lessonEvidenceThresholdMet => 'Bisher gezeigt';

  @override
  String get lessonEvidenceReassessment => 'Braucht einen neuen Versuch';

  @override
  String get lessonTypedUnitNotAccepted =>
      'Tippe die Zahl ohne Einheit, zum Beispiel 12.';

  @override
  String lessonEvidenceThresholdRuleV3(
      int structures, int typed, int sessions, int recentCorrect, int window) {
    return 'Für «Bisher gezeigt» brauchst du:\n• mindestens $structures verschiedene Aufgabenarten richtig\n• mindestens $typed getippte Antwort, nicht aus einer Liste gewählt\n• Antworten aus mindestens $sessions Übungssitzungen\n• mindestens $recentCorrect deiner letzten $window gezählten Antworten richtig\nEine Aufgabe zählt nur beim ersten Mal und nur, wenn du sie ohne Hilfe beantwortest.';
  }

  @override
  String lessonEvidenceStructureCounts(int demonstrated, int attempted) {
    return 'Richtig gelöste Aufgabenarten: $demonstrated von $attempted versucht';
  }

  @override
  String get lessonEvidenceDetailNotAssessed =>
      'Noch keine deiner Antworten zählt dafür.';

  @override
  String lessonEvidenceDetailAttempted(int attempted, int required) {
    return 'Deine gezählten Antworten decken $attempted der $required nötigen Aufgabenarten ab.';
  }

  @override
  String get lessonEvidenceDetailDeveloping =>
      'Einige Aufgabenarten brauchen noch einen richtigen ersten Versuch.';

  @override
  String lessonEvidenceDetailThresholdMet(int structures, int sessions) {
    return 'Du hast $structures verschiedene Aufgabenarten beim ersten Versuch richtig gelöst, in $sessions Übungssitzungen. Das ist eine Überprüfung deiner bisherigen Antworten, keine Schlussnote.';
  }

  @override
  String get lessonEvidenceDetailReassessment =>
      'Wegen einer neueren Antwort oder einer geänderten Aufgabe musst du das mit neuen Aufgaben noch einmal zeigen.';

  @override
  String get lessonEvidenceAvailableNow => 'Neue Aufgaben dazu sind bereit.';

  @override
  String get lessonEvidenceAvailableNextSession =>
      'Neue Aufgaben dazu gibt es, wenn du das nächste Mal übst.';

  @override
  String get lessonEvidenceNoneRemaining =>
      'Dazu gibt es noch keine neuen Aufgaben. Du kannst trotzdem üben, aber dieser Stand ändert sich erst, wenn neue Aufgaben dazukommen.';

  @override
  String lessonEvidenceBankHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frühere Antworten auf Übungsaufgaben bleiben in deinem Verlauf gespeichert. Sie zählen nicht für dieses Lernziel.',
      one:
          '1 frühere Antwort auf Übungsaufgaben bleibt in deinem Verlauf gespeichert. Sie zählt nicht für dieses Lernziel.',
    );
    return '$_temp0';
  }

  @override
  String get lessonEvidenceRatioFoundationsExcluded =>
      'Aktivitäten in Ratio Foundations werden dort angezeigt und zählen hier noch nicht.';

  @override
  String get lessonEvidenceNoticeTitle =>
      'Wir haben geändert, wie diese Lektion deinen Fortschritt überprüft.';

  @override
  String get lessonEvidenceNoticeBody =>
      'Alle deine Antworten bleiben gespeichert. Einige Stände wurden nach den neuen Regeln neu berechnet:';

  @override
  String lessonEvidenceNoticeChange(
      String objective, String before, String after) {
    return '$objective: vorher $before, jetzt $after.';
  }

  @override
  String get lessonEvidenceNoticeWhy =>
      'Warum: Jede Aufgabenart braucht jetzt eine eigene richtige Antwort, und Antworten aus anderen Aktivitäten zählen hier nicht mehr.';

  @override
  String get lessonEvidenceNoticeWhatChanged => 'Was hat sich geändert?';

  @override
  String get lessonEvidenceNoticeChangeLogV3 =>
      'Jedes Lernziel braucht jetzt verschiedene Aufgabenarten, nicht nur verschiedene Aufgaben.\nEine Aufgabe zählt nur beim ersten Mal und nur ohne Hilfe.\nNach einer falschen Antwort kann eine neue Aufgabe in einer späteren Übungssitzung zählen.\nAktivitäten in Ratio Foundations und die früheren Perlen-Aufgaben zählen hier nicht mehr.';

  @override
  String get lessonEvidenceNoticeDismiss => 'Verstanden';

  @override
  String get lessonPracticeOnlySession =>
      'Übungssitzung: Diese Aufgaben zählen für kein Lernziel.';

  @override
  String get lessonTypedSignedIntegerHint =>
      'Gib eine ganze Zahl ein. Sie kann negativ sein, zum Beispiel −3, oder 0.';

  @override
  String get lessonTypedInvalidSignedInteger =>
      'Das können wir nicht als Zahl lesen. Gib Ziffern ein, bei einer negativen Zahl mit einem Minuszeichen davor, zum Beispiel −3.';

  @override
  String get lessonTypedMakeNegative => 'Negativ machen';

  @override
  String get lessonTypedMakePositive => 'Positiv machen';

  @override
  String get lessonObjectiveSupporting =>
      'Unterstützende Idee: wird hier erklärt, aber nicht einzeln beurteilt.';

  @override
  String get lessonNoQuestionsYet =>
      'Diese Lektion hat noch keine Aufgaben, deshalb wird noch kein Lernziel beurteilt. Die Lektion zu lesen oder eine Aktivität zu nutzen, zählt nicht als Nachweis.';

  @override
  String get lessonHubCardReasonNoQuestions =>
      'Erklärungen und Musterbeispiele (noch keine Aufgaben)';

  @override
  String get lessonFinishLesson => 'Lektion abschliessen';

  @override
  String lessonTypedWrongVariable(String letter) {
    return 'In dieser Frage steht der Buchstabe $letter. Gib nur die Zahl ein oder $letter = und die Zahl, zum Beispiel $letter = −3.';
  }

  @override
  String get lessonTypedNoLetterNeeded =>
      'Gib nur die Zahl ein, ohne Buchstaben und ohne Gleichheitszeichen, zum Beispiel −3.';

  @override
  String get homeResumeOnHold =>
      'This saved session includes a question that is being reviewed, so it can\'t be resumed right now. Your saved answers are kept and no new session was started.';

  @override
  String get availabilityNavTutor => 'Tutor availability';

  @override
  String get availabilityHomeWhatsNewBody =>
      'Practice, interactive maths labs and saved-session resume are available. AI Tutor and Oxford Track are not yet available.';

  @override
  String get availabilityOnboardingTechBadge =>
      'Local practice and saved progress';

  @override
  String get availabilityHomePremiumRequired => 'Not yet available';

  @override
  String get availabilityHomeOxfordTrackSubtitle =>
      'Oxford Track is not yet available. No subscription unlocks it.';

  @override
  String get availabilityTopicsTrackOxfordSub =>
      'Not yet available. No subscription unlocks this track.';

  @override
  String get availabilityTopicsTrackGcseFoundationSub =>
      'A separate Foundation tier is not yet available. Practice offers a shared KS4 question pool.';

  @override
  String get availabilityTopicsTrackGcseHigherSub =>
      'A separate Higher tier is not yet available. Practice offers the same shared KS4 question pool.';

  @override
  String get availabilityTopicsPremiumComingSoon => 'Not yet available';

  @override
  String get availabilityTopicsPremiumLabel => 'NOT YET AVAILABLE';

  @override
  String get availabilityExamPacksCtaSubtitle =>
      'KS2-KS5 practice is available. GCSE tier-specific packs, Oxford Track and AI Tutor are not yet available.';

  @override
  String get availabilityExamPacksIntro =>
      'Choose an available stage practice pool. Separate GCSE tiers, Oxford Track and Tutor Credits are not yet available.';

  @override
  String get availabilityExamPackGcseSubtitle =>
      'Shared KS4 practice pool; not separated or calibrated by GCSE tier.';

  @override
  String get availabilityExamPackTutorCreditsSubtitle =>
      'Not yet available. Credits cannot unlock an AI Tutor.';

  @override
  String get availabilityExamPackTopUp => 'Not yet available';

  @override
  String get availabilityExamPackIncluded => 'Available';

  @override
  String get availabilityTutorCreditComingSoon =>
      'Tutor Credits are not yet available.';

  @override
  String get availabilityUpgradeBody =>
      'No subscription currently unlocks AI Tutor, Oxford Track or separate GCSE tiers. Existing stage practice remains available.';

  @override
  String get availabilityUpgradeTitle => 'Feature availability';

  @override
  String get availabilityExploreTutorConversationsBody =>
      'AI Tutor is not yet available.';

  @override
  String get availabilityTutorTitle => 'AI Tutor - not yet available';

  @override
  String get availabilityTutorBody =>
      'An AI mathematics tutor is not available in this app. The previous conversation screen used preset text, not verified answers. No tips or credits are consumed here. Use Practice, worked material where available, or ask your teacher for help.';

  @override
  String get availabilityGcseFoundationOption =>
      'Foundation option - shared KS4 pool';

  @override
  String get availabilityGcseHigherOption =>
      'Higher option - same shared KS4 pool';

  @override
  String get availabilitySharedPoolNotice =>
      'Both options use the same KS4 questions. They are not separate tier papers or exam-board-calibrated assessments.';

  @override
  String get availabilityExplorePracticeBody =>
      'Practice sessions for your chosen key stage and topics, with a suggested next step based on your recent answers.';

  @override
  String get availabilityOnboardingSupportingStatement =>
      'Practise at your level.\nSee your progress.';

  @override
  String get availabilityHelpTopicPracticeBullet => 'Topic practice history';
}
