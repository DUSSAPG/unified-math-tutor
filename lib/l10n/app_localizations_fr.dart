// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
      'Chaque installation prend actuellement en charge un seul profil apprenant. Learning Analytics et les rapports de progression sont accessibles depuis Plus ou Profil.';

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
  String get helpPrivacyBullet3 => 'Learning Analytics disponible';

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
      'Comprendre les progrès, repérer les lacunes et soutenir la prochaine étape.';

  @override
  String get helpParentalBullet1 => 'Vue d\'ensemble des progrès';

  @override
  String get helpParentalBullet2 => 'Maîtrise des sujets';

  @override
  String get helpParentalBullet3 => 'Tendances d\'apprentissage';

  @override
  String get helpParentalBullet4 => 'Pratique recommandée';

  @override
  String get helpReportButton => 'Report a Problem';

  @override
  String get helpFooter =>
      'Données minimales. Pas de publicité. Learning Analytics disponible.';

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
      'Développe ta pensée mathématique.\nLibère ton potentiel.';

  @override
  String get onboardingWelcomeSubtitle =>
      'Apprentissage personnalisé. Progrès mesurables.';

  @override
  String get onboardingWhoLabel => 'WHO IS USING THE APP?';

  @override
  String get onboardingStudentLabel => 'Je suis un apprenant';

  @override
  String get onboardingStudentSub =>
      'Entraîne-toi en mathématiques avec un parcours conçu autour de toi.';

  @override
  String get onboardingParentLabel => 'J’accompagne un apprenant';

  @override
  String get onboardingParentSub =>
      'Soutiens chaque étape de son développement en mathématiques.';

  @override
  String get onboardingTeacherLabel => 'Je suis enseignant';

  @override
  String get onboardingTeacherSub =>
      'Suis la progression de ta classe et propose des exercices à tes élèves.';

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
      'Données minimales. Pas de publicité. Learning Analytics disponible.';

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
  String get onboardingStageTitleParent => 'Choisis le niveau de l\'apprenant';

  @override
  String get onboardingStageSubParent =>
      'Le contenu sera adapté à son niveau actuel.';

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
  String get onboardingGoalTitleParent => 'Comment veux-tu l\'accompagner ?';

  @override
  String get onboardingGoalSubParent =>
      'Choisis l\'objectif de soutien pour cet apprenant.';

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
      'Renforcer la confiance en mathématiques';

  @override
  String get onboardingParentGoal1Sub =>
      'Soutenir une pratique régulière et sereine à son rythme.';

  @override
  String get onboardingParentGoal2Label => 'Repérer les lacunes';

  @override
  String get onboardingParentGoal2Sub =>
      'Identifier les notions à retravailler avant qu\'elles ne bloquent l\'apprentissage.';

  @override
  String get onboardingParentGoal3Label => 'Suivre les progrès dans le temps';

  @override
  String get onboardingParentGoal3Sub =>
      'Observer la progression et la régularité à partir des exercices terminés.';

  @override
  String get onboardingParentGoal4Label =>
      'Soutenir la préparation aux examens';

  @override
  String get onboardingParentGoal4Sub =>
      'Guider la révision et l\'entraînement avant les évaluations.';

  @override
  String get onboardingGoalTitleTeacher =>
      'Comment veux-tu utiliser Math Intelligence ?';

  @override
  String get onboardingGoalSubTeacher => 'Choisis l\'objectif pour ta classe.';

  @override
  String get onboardingTeacherGoal1Label => 'Suivre les progrès de la classe';

  @override
  String get onboardingTeacherGoal1Sub =>
      'Observe l\'évolution de tes élèves au fil du temps.';

  @override
  String get onboardingTeacherGoal2Label => 'Assigner des exercices';

  @override
  String get onboardingTeacherGoal2Sub =>
      'Définis des séries d\'exercices ciblés pour tes élèves.';

  @override
  String get onboardingTeacherGoal3Label => 'Préparer les examens';

  @override
  String get onboardingTeacherGoal3Sub =>
      'Soutiens la préparation aux examens avec des séries d\'exercices ciblés.';

  @override
  String get onboardingTeacherGoal4Label => 'Explorer le programme';

  @override
  String get onboardingTeacherGoal4Sub =>
      'Parcours les thèmes et les solutions détaillées avant de les assigner.';

  @override
  String get onboardingProfileTitle => 'Enregistre ta progression';

  @override
  String get onboardingProfileSub =>
      'Facultatif — tu peux toujours modifier cela plus tard dans ton profil.';

  @override
  String get onboardingDisplayNameLabel => 'Comment devons-nous t\'appeler ?';

  @override
  String get onboardingDisplayNameSub =>
      'Un surnom suffit — c\'est juste pour ton message de bienvenue.';

  @override
  String get onboardingDisplayNameHint => 'ex. Alex';

  @override
  String get onboardingLearnerNameLabel =>
      'Comment devons-nous appeler ton apprenant ?';

  @override
  String get onboardingLearnerNameSub => 'Personnalise son Maths Journey.';

  @override
  String get onboardingLearnerNameHint => 'e.g. Alex';

  @override
  String get onboardingRelationshipLabel => 'Ton lien avec l\'apprenant';

  @override
  String get onboardingRelationshipParent => 'Parent';

  @override
  String get onboardingRelationshipGuardian => 'Tuteur légal / Tutrice légale';

  @override
  String get onboardingRelationshipGrandparent => 'Grand-parent';

  @override
  String get onboardingRelationshipTutor => 'Répétiteur/répétitrice';

  @override
  String get onboardingRelationshipOther => 'Autre membre de la famille';

  @override
  String get onboardingParentEmailLabel =>
      'E-mail de l\'adulte accompagnant (facultatif)';

  @override
  String get onboardingParentEmailHint => 'name@example.com';

  @override
  String get onboardingParentEmailSub =>
      'Stocké localement sur cet appareil pour clarifier le compte.';

  @override
  String get onboardingPrivacyNote =>
      'Données de profil locales uniquement. Aucune synchronisation cloud n\'est promise pour cette version.';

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
      'Learning Analytics et animations de récompense';

  @override
  String get enableParentTools => 'Activer Learning Analytics';

  @override
  String get parentToolsLocalOnly =>
      'Autoriser Learning Analytics en local uniquement';

  @override
  String get unlockParentTools => 'Déverrouiller Learning Analytics';

  @override
  String get parentToolsPinPrompt =>
      'Crée ou saisis le PIN local à 4 chiffres pour Learning Analytics.';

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
  String get onboardingTechBadge =>
      'Propulsé par Adaptive Learning Intelligence';

  @override
  String get onboardingHeroStatement =>
      'Développe ta pensée mathématique.\nLibère ton potentiel.';

  @override
  String get onboardingSupportingStatement =>
      'Apprentissage personnalisé.\nProgrès mesurables.';

  @override
  String get onboardingRoleClarification =>
      'Pour les parents, tuteurs, enseignants, répétiteurs et familles en école à domicile.';

  @override
  String get onboardingCreateAccount => 'Créer un compte';

  @override
  String get onboardingCreateAccountSub =>
      'Enregistre la progression, le parcours Maths Journey et les réussites sur cet appareil.';

  @override
  String get learningAnalyticsTitle => 'Learning Analytics';

  @override
  String get learningAnalyticsSummary =>
      'Comprendre les progrès, repérer les lacunes et soutenir la prochaine étape.';

  @override
  String get learningAnalyticsEmptyState =>
      'Termine une séance d’entraînement pour commencer à créer Learning Analytics.';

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
  String get familyStudioSectionParentRecallCardsTitle =>
      'Cartes memo pour parents';

  @override
  String get familyStudioSectionParentRecallCardsSubtitle =>
      'Des astuces chaleureuses et pratiques — pas des questions d\'examen.';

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
  String get familyStudioPinReminderTitle => 'Protéger Family Studio';

  @override
  String get familyStudioPinReminderBody =>
      'Créez un code PIN parent pour protéger les devoirs, les rapports et les paramètres de l\'apprenant.';

  @override
  String get familyStudioPinReminderSetPinButton => 'Définir le code PIN';

  @override
  String get familyStudioPinReminderLaterButton => 'Me le rappeler plus tard';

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

/// The translations for French, as used in Switzerland (`fr_CH`).
class AppLocalizationsFrCh extends AppLocalizationsFr {
  AppLocalizationsFrCh() : super('fr_CH');

  @override
  String get navHome => 'Accueil';

  @override
  String get navTopics => 'Thèmes';

  @override
  String get navPractice => 'Entraînement';

  @override
  String get navProfile => 'Profil';

  @override
  String get navTutor => 'Tuteur';

  @override
  String get navHelp => 'Aide';

  @override
  String get topicsSearchHint => 'Rechercher des thèmes';

  @override
  String get topicsFilterAll => 'Tous';

  @override
  String get topicsFilterPractice => 'Entraînement';

  @override
  String get topicsFilterRecommended => 'Recommandés';

  @override
  String get topicsFilterOxfordTrack => 'Parcours Oxford';

  @override
  String get topicsFilterGcse => 'GCSE';

  @override
  String get topicsFilterMore => 'Plus';

  @override
  String get topicsSelectTrack => 'Choisir un parcours';

  @override
  String get topicsTrackStandard => 'Standard';

  @override
  String get topicsTrackStandardSub => 'Programme équilibré';

  @override
  String get topicsTrackGcseFoundation => 'GCSE Foundation';

  @override
  String get topicsTrackGcseFoundationSub => 'Maîtriser les fondamentaux';

  @override
  String get topicsTrackGcseHigher => 'GCSE Higher';

  @override
  String get topicsTrackGcseHigherSub => 'Contenus plus exigeants';

  @override
  String get topicsTrackOxford => 'Parcours Oxford';

  @override
  String get topicsTrackOxfordSub => 'Approfondissement et défi';

  @override
  String get topicsPremiumComingSoon => 'Fonction Premium';

  @override
  String get topicsPremiumLabel => 'PREMIUM';

  @override
  String get practiceChooseMode => 'Choisir un mode d\'entraînement';

  @override
  String get practiceModeLabel => 'Mode';

  @override
  String get practiceQuestionsLabel => 'Questions';

  @override
  String get practiceStartButton => 'Démarrer l\'entraînement';

  @override
  String get practiceModeQuickStart => 'Démarrage rapide';

  @override
  String get practiceModeQuickStartSub =>
      'Commencer directement avec un exercice court';

  @override
  String get practiceModeTopicDrill => 'Entraînement thématique';

  @override
  String get practiceModeTopicDrillSub => 'S\'entraîner sur un thème précis';

  @override
  String get practiceModeTimedChallenge => 'Défi chronométré';

  @override
  String get practiceModeTimedChallengeSub => 'S\'entraîner contre la montre';

  @override
  String get practiceModeExamSimulator => 'Simulateur d\'examen';

  @override
  String get practiceModeExamSimulatorSub =>
      'Simuler les conditions d\'un examen';

  @override
  String practiceModeExamSimulatorSubFor(String examLabel) {
    return 'Examen blanc de type $examLabel';
  }

  @override
  String get practiceExamSimulatorSelectPrompt =>
      'Choisis un examen pour commencer';

  @override
  String get practiceSelectExamLabel => 'CHOISIR UN EXAMEN';

  @override
  String get practiceExamEntranceExamPrep =>
      'Préparation aux examens d\'entrée';

  @override
  String get entranceExamHubTitle => 'Préparation à l\'examen d\'entrée';

  @override
  String get entranceExamHubIntro =>
      'Entraînement aux examens d\'entrée des écoles indépendantes anglaises (independent schools), distinct du simulateur d\'examen GCSE – conçu pour la tranche d\'âge 11+ et évalué en comparant ta propre démarche à une solution modèle, pas par choix multiple.';

  @override
  String get entranceExamDisclaimerHeading =>
      'Aucune affiliation avec une école ou un office d\'examen';

  @override
  String get entranceExamAgeBandLabel => 'Tranche d\'age';

  @override
  String get entranceExamDurationLabel => 'Duree';

  @override
  String get entranceExamCalculatorLabel => 'Calculatrice';

  @override
  String get entranceExamCalculatorNone => 'Non autorisee';

  @override
  String get entranceExamCalculatorAllowed => 'Autorisee';

  @override
  String get entranceExamCalculatorAllowedNonScientific =>
      'Autorisee (non scientifique)';

  @override
  String entranceExamDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get entranceExamModePracticeBySkillTitle =>
      'Entraînement par compétence';

  @override
  String get entranceExamModePracticeBySkillSub =>
      'Travaille des questions regroupees par competence, avec des demarches types pour te comparer.';

  @override
  String get entranceExamModeReviewMethodsTitle => 'Revoir les methodes';

  @override
  String get entranceExamModeReviewMethodsSub =>
      'Revois la démarche complète de chaque question disponible – sans chronomètre, sans notation.';

  @override
  String get entranceExamModeUntimedPaperTitle => 'Épreuve sans chronomètre';

  @override
  String get entranceExamModeUntimedPaperSub =>
      'Passe l\'epreuve complete sans limite de temps.';

  @override
  String get entranceExamModeTimedMockTitle => 'Examen blanc chronométré';

  @override
  String get entranceExamModeTimedMockSub =>
      'Passe l\'epreuve complete dans les conditions reelles de l\'examen, chronometree.';

  @override
  String get entranceExamModeScholarshipChallengeTitle =>
      'Defi bourse d\'etudes';

  @override
  String get entranceExamModeScholarshipChallengeSub =>
      'Une epreuve plus exigeante pour les candidats de niveau bourse d\'etudes.';

  @override
  String entranceExamModeLockedFullPaperReason(int declared, int authored) {
    return 'Se débloque une fois l\'épreuve complète de $declared questions prête – $authored rédigées pour l\'instant.';
  }

  @override
  String get entranceExamModeLockedScholarshipReason =>
      'Ce pack est de niveau Fondamental — le Defi bourse d\'etudes necessite un pack de niveau bourse d\'etudes.';

  @override
  String get entranceExamModeLockedBadge => 'Bientot disponible';

  @override
  String get entranceExamSkillPickerTitle => 'Choisis une competence';

  @override
  String entranceExamSkillQuestionCountLabel(int count) {
    return '$count questions disponibles';
  }

  @override
  String get entranceExamSkillNumberFluency => 'Aisance avec les nombres';

  @override
  String get entranceExamSkillFractionsAndPercentages =>
      'Fractions et pourcentages';

  @override
  String get entranceExamSkillRatioAndProportion => 'Rapports et proportions';

  @override
  String get entranceExamSkillAlgebraicReasoning => 'Raisonnement algebrique';

  @override
  String get entranceExamSkillShapeAndSpace => 'Formes et espace';

  @override
  String get entranceExamSkillDataAndLogic => 'Donnees et logique';

  @override
  String entranceExamQuestionOf(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String get entranceExamRevealMethodButton => 'Afficher la demarche';

  @override
  String get entranceExamMethodMarkPrompt =>
      'Compare cela a ta propre demarche. Qu\'est-ce qui correspond le mieux a ce que tu as ecrit ?';

  @override
  String get entranceExamMethodMarkCorrect =>
      'Correct — demarche complete montree';

  @override
  String get entranceExamMethodMarkSlip =>
      'Demarche correcte, une erreur d\'etourderie';

  @override
  String get entranceExamMethodMarkPartial => 'Raisonnement partiel';

  @override
  String get entranceExamMethodMarkUnsupported =>
      'Reponse seule, sans demarche';

  @override
  String get entranceExamMethodMarkBlank => 'Je n\'ai pas essayé';

  @override
  String get entranceExamNextQuestionButton => 'Question suivante';

  @override
  String get entranceExamSessionCompleteTitle => 'Entraînement terminé';

  @override
  String entranceExamSessionEstimatedMarks(String marks, int total) {
    return 'Points estimes : $marks / $total';
  }

  @override
  String get entranceExamSessionEstimatedMarksNote =>
      'Une estimation basee sur ta propre auto-evaluation, pas un bareme officiel — voir les indications sous chaque question.';

  @override
  String get entranceExamReviewTitle => 'Revoir les methodes';

  @override
  String get entranceExamNoHandwritingNote =>
      'Cette application ne lit ni ne note jamais ta demarche manuscrite — c\'est toi qui la compares a la demarche affichee.';

  @override
  String get practiceExit => 'Quitter';

  @override
  String practiceQuestionOf(int current) {
    return 'Question $current';
  }

  @override
  String get practiceMixedReview => 'Révision mixte';

  @override
  String get practiceExplanation => 'Explication';

  @override
  String get practiceCheckAnswer => 'Vérifier la réponse';

  @override
  String get practiceNextQuestion => 'Question suivante';

  @override
  String get practiceFinishSession => 'Terminer la session';

  @override
  String get tutorBotName => 'TutorBot';

  @override
  String get tutorBotSubtitle =>
      'Indices, explications et accompagnement étape par étape.';

  @override
  String tutorFreeTipsLeft(int count) {
    return 'Indices gratuits restants aujourd\'hui : $count';
  }

  @override
  String get tutorChipExplain => 'Explique-moi ça';

  @override
  String get tutorChipHint => 'Donne-moi un indice';

  @override
  String get tutorChipSteps => 'Étape par étape';

  @override
  String get tutorChipCheckMistake => 'Vérifie mon erreur';

  @override
  String get tutorInputHint => 'Interroge le tuteur';

  @override
  String get tutorNeedMoreHelp => 'Tu as besoin de plus d\'aide ?';

  @override
  String get tutorUnlockDeeper =>
      'Des explications plus approfondies — à débloquer avec Premium.';

  @override
  String get tutorBuyCredits => 'Acheter des crédits';

  @override
  String get tutorViewPacks => 'Voir les packs';

  @override
  String get profileSettingsLabel => 'Paramètres';

  @override
  String get profileAppearance => 'Apparence';

  @override
  String get profileAppearanceSub => 'Personnalise l\'interface';

  @override
  String get profileAccessibility => 'Accessibilité';

  @override
  String get profileAccessibilitySub =>
      'Ajuster les animations et la taille du texte';

  @override
  String get profileSubscription => 'Abonnement';

  @override
  String get profileSubscriptionSub => 'Gère ton forfait';

  @override
  String get profileCurriculumSettings => 'Programme';

  @override
  String get profileCurriculumSettingsSub =>
      'Choisis ton parcours d\'apprentissage';

  @override
  String get profilePrivacyData => 'Confidentialité et données';

  @override
  String get profilePrivacyDataSub => 'Gère tes données locales';

  @override
  String get profileSignOut => 'Se déconnecter';

  @override
  String get profileSignOutSub => 'Se déconnecter de cet appareil';

  @override
  String profileVersionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get profileCopyright => '© QuantumLab Intelligence';

  @override
  String get profileHeaderTitle => 'Profil';

  @override
  String get profileHeaderSubtitle => 'Paramètres et profil d\'apprentissage.';

  @override
  String get profilePreferredDisplayName => 'Nom d\'affichage préféré';

  @override
  String get profilePreferredDisplayNameNotSet => 'Non défini';

  @override
  String get profileChangeDisplayName => 'Modifier le nom d\'affichage';

  @override
  String get profileGreetingPreview => 'Aperçu du message d\'accueil';

  @override
  String get profileSwitchLearner => 'Changer d\'apprenant';

  @override
  String get profileDisplayNameDialogHint => 'ex. Sam ou un surnom';

  @override
  String get whoIsLearningTitle => 'Qui apprend aujourd\'hui ?';

  @override
  String get whoIsLearningAddLearner => 'Ajouter un apprenant';

  @override
  String get whoIsLearningAddLearnerHint => 'Nom de l\'apprenant';

  @override
  String homeLearningAsLabel(String name) {
    return 'Apprentissage en tant que : $name';
  }

  @override
  String get homeSwitchLearnerAction => 'Changer';

  @override
  String get helpHeaderTitle => 'Aide';

  @override
  String get helpHeaderSubtitle => 'Réponses et assistance';

  @override
  String get helpFaqTitle => 'Questions fréquentes';

  @override
  String get helpFaq1Q => 'Comment démarrer un entraînement ?';

  @override
  String get helpFaq1A =>
      'Choisis un thème ou un mode d\'entraînement, puis appuie sur Démarrer l\'entraînement.';

  @override
  String get helpFaq2Q => 'Comment fonctionne le tuteur ?';

  @override
  String get helpFaq2A =>
      'Le tuteur fournit des indices et des explications pour la question en cours.';

  @override
  String get helpFaq3Q => 'Où sont stockées mes données ?';

  @override
  String get helpFaq3A =>
      'Chaque installation prend actuellement en charge un seul profil apprenant. Learning Analytics et les rapports de progression sont accessibles depuis Plus ou Profil.';

  @override
  String get helpFaq4Q => 'Comment changer la langue ?';

  @override
  String get helpFaq4A =>
      'Ouvre ton profil et sélectionne les paramètres de langue.';

  @override
  String get helpContactTitle => 'Contact';

  @override
  String get helpContactIntro =>
      'Besoin d\'aide supplémentaire ? Contacte-nous.';

  @override
  String get helpContactEmail => 'Assistance par e-mail';

  @override
  String get helpPrivacyTitle => 'Confidentialité';

  @override
  String get helpPrivacyHeadline => 'Tes données restent sous ton contrôle.';

  @override
  String get helpPrivacyBullet1 =>
      'Stockage local pour les paramètres et la progression';

  @override
  String get helpPrivacyBullet2 =>
      'Aucun partage de tes données sans ton consentement';

  @override
  String get helpPrivacyBullet3 => 'Learning Analytics disponible';

  @override
  String get helpPrivacyBullet4 =>
      'Les outils parentaux sont protégés par un code PIN';

  @override
  String get helpTermsTitle => 'Conditions d\'utilisation';

  @override
  String get helpTermsBody =>
      'Gratuit pour les élèves et les parents. En utilisant Math Intelligence, tu acceptes nos conditions d\'utilisation. Aucun paiement n\'est requis pour l\'accès standard.';

  @override
  String get helpParentalTitle => 'Learning Analytics';

  @override
  String get helpParentalHeadline =>
      'Comprendre les progrès, repérer les lacunes et soutenir la prochaine étape.';

  @override
  String get helpParentalBullet1 => 'Vue d\'ensemble des progrès';

  @override
  String get helpParentalBullet2 => 'Maîtrise des sujets';

  @override
  String get helpParentalBullet3 => 'Tendances d\'apprentissage';

  @override
  String get helpParentalBullet4 => 'Pratique recommandée';

  @override
  String get helpReportButton => 'Signaler un problème';

  @override
  String get helpFooter =>
      'Données minimales. Pas de publicité. Learning Analytics disponible.';

  @override
  String get swissChooseLanguage => 'Suisse · Choisir la langue';

  @override
  String get tutorChipDeepExplanation => 'Explication approfondie';

  @override
  String get tutorChipStepByStep => 'Solution étape par étape';

  @override
  String get tutorChipMistakeAnalysis => 'Analyse des erreurs';

  @override
  String get tutorCreditBadge => '1 crédit';

  @override
  String tutorCreditBalance(int count) {
    return '$count crédits';
  }

  @override
  String get tutorProLabel => 'Premium';

  @override
  String get tutorExhaustedTitle => 'Indices gratuits épuisés';

  @override
  String get tutorExhaustedBody =>
      'Achète des crédits pour continuer à bénéficier de l\'aide du tuteur.';

  @override
  String get tutorCreditRequired => 'Crédit requis';

  @override
  String get tutorPracticeContextLabel => 'S\'entraîne';

  @override
  String get tutorContextHint => 'Indice';

  @override
  String get tutorContextExplain => 'Explication';

  @override
  String homeGreetingMorningNamed(String name) {
    return 'Bonjour, $name';
  }

  @override
  String get homeGreetingMorningDefault => 'Bonjour';

  @override
  String homeGreetingAfternoonNamed(String name) {
    return 'Bon après-midi, $name';
  }

  @override
  String get homeGreetingAfternoonDefault => 'Bon après-midi';

  @override
  String homeGreetingEveningNamed(String name) {
    return 'Bonsoir, $name';
  }

  @override
  String get homeGreetingEveningDefault => 'Bonsoir';

  @override
  String homeGreetingNightNamed(String name) {
    return 'Bon retour, $name';
  }

  @override
  String get homeGreetingNightDefault => 'Bon retour';

  @override
  String get homeStreakGoalMessage =>
      '· Encore 10 minutes pour atteindre ton objectif de série';

  @override
  String get homeSectionContinueLearning => 'Continuer à apprendre';

  @override
  String get homeViewAll => 'Tout afficher';

  @override
  String get homeSectionProgress => 'Progression';

  @override
  String get homeStreakHeader => 'Série';

  @override
  String get homeStreakFirstDay => 'Premier jour de ta série';

  @override
  String get homeThisWeekHeader => 'Cette semaine';

  @override
  String get homeDaysActive => 'Jours actifs';

  @override
  String get homeSectionAchievements => 'Succès';

  @override
  String get homeAchievementStreakTitle => 'Série hebdomadaire atteinte !';

  @override
  String get homeAchievementStreakSubtitle => '7 jours d\'affilée';

  @override
  String get homeAchievementStreakLocked =>
      'Atteignez une série de 7 jours pour débloquer ceci';

  @override
  String get homeSectionOxfordTrack => 'Parcours Oxford';

  @override
  String get homePremiumRequired => 'PREMIUM REQUIS';

  @override
  String get homeOxfordTrackSubtitle =>
      'Approfondissement, exercices exigeants et mathématiques de compétition';

  @override
  String get homeSectionLearningPaths => 'Parcours d\'apprentissage';

  @override
  String get homeSectionExamPacks => 'Packs d\'examens';

  @override
  String get homeExamPacksSubtitle => 'Préparation ciblée aux examens';

  @override
  String get homeViewExamPacks => 'Voir les packs d\'examens';

  @override
  String get homeStartPracticeSession => 'Démarrer une session d\'entraînement';

  @override
  String get onboardingWelcomeTitle =>
      'Développe ta pensée mathématique.\nLibère ton potentiel.';

  @override
  String get onboardingWelcomeSubtitle =>
      'Apprentissage personnalisé. Progrès mesurables.';

  @override
  String get onboardingWhoLabel => 'QUI UTILISE L\'APPLICATION ?';

  @override
  String get onboardingStudentLabel => 'Je suis un apprenant';

  @override
  String get onboardingStudentSub =>
      'Entraîne-toi en mathématiques avec un parcours conçu autour de toi.';

  @override
  String get onboardingParentLabel => 'J’accompagne un apprenant';

  @override
  String get onboardingParentSub =>
      'Soutiens chaque étape de son développement en mathématiques.';

  @override
  String get onboardingTeacherLabel => 'Je suis enseignant';

  @override
  String get onboardingTeacherSub =>
      'Suis la progression de ta classe et propose des exercices à tes élèves.';

  @override
  String get onboardingSelectError => 'Veuillez choisir une option';

  @override
  String get onboardingSignInPrompt => 'Tu as déjà un compte ?';

  @override
  String get onboardingSignIn => 'Se connecter';

  @override
  String get onboardingGuestMode => 'Mode invité';

  @override
  String get onboardingGuestModeSub =>
      'Essaie une séance d\'entraînement limitée.';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingFooter =>
      'Données minimales. Pas de publicité. Learning Analytics disponible.';

  @override
  String get onboardingAccessibilityTitle =>
      'Rends la lecture plus confortable';

  @override
  String get onboardingAccessibilitySub =>
      'Tu peux modifier cela à tout moment dans les paramètres.';

  @override
  String get onboardingStageTitle => 'À quel degré scolaire est l\'élève ?';

  @override
  String get onboardingStageSub => 'Nous adaptons le contenu au bon niveau';

  @override
  String get onboardingStageTitleParent => 'Choisis le niveau de l\'apprenant';

  @override
  String get onboardingStageSubParent =>
      'Le contenu sera adapté à son niveau actuel.';

  @override
  String get onboardingStageCount => '4';

  @override
  String get onboardingStage1Label => 'KS2 (Year 3–6, Angleterre)';

  @override
  String get onboardingStage1Sub => 'Mathématiques de base';

  @override
  String get onboardingStage2Label => 'KS3 (Year 7–9, Angleterre)';

  @override
  String get onboardingStage2Sub => 'Mathématiques approfondies';

  @override
  String get onboardingStage3Label => 'KS4 GCSE (Year 10–11, Angleterre)';

  @override
  String get onboardingStage3Sub => 'Préparation au GCSE de mathématiques';

  @override
  String get onboardingStage4Label => 'KS5 (Year 12–13, Angleterre)';

  @override
  String get onboardingStage4Sub => 'Mathématiques avancées';

  @override
  String get onboardingGoalTitle => 'Quel est l\'objectif ?';

  @override
  String get onboardingGoalSub => 'Choisis ton axe d\'apprentissage';

  @override
  String get onboardingGoalTitleParent => 'Comment veux-tu l\'accompagner ?';

  @override
  String get onboardingGoalSubParent =>
      'Choisis l\'objectif de soutien pour cet apprenant.';

  @override
  String get onboardingGoal1Label => 'Prendre confiance';

  @override
  String get onboardingGoal1Sub =>
      'Un entraînement régulier et serein, à ton rythme';

  @override
  String get onboardingGoal2Label => 'Progresser en maths à l\'école';

  @override
  String get onboardingGoal2Sub => 'Consolider les notions vues en classe';

  @override
  String get onboardingGoal3Label => 'Préparer des examens';

  @override
  String get onboardingGoal3Sub =>
      'Entraînement ciblé au GCSE et séries chronométrées';

  @override
  String get onboardingGoal4Label => 'Me lancer des défis';

  @override
  String get onboardingGoal4Sub => 'Défis exigeants et problèmes avancés';

  @override
  String get onboardingParentGoal1Label =>
      'Renforcer la confiance en mathématiques';

  @override
  String get onboardingParentGoal1Sub =>
      'Soutenir une pratique régulière et sereine à son rythme.';

  @override
  String get onboardingParentGoal2Label => 'Repérer les lacunes';

  @override
  String get onboardingParentGoal2Sub =>
      'Identifier les notions à retravailler avant qu\'elles ne bloquent l\'apprentissage.';

  @override
  String get onboardingParentGoal3Label => 'Suivre les progrès dans le temps';

  @override
  String get onboardingParentGoal3Sub =>
      'Observer la progression et la régularité à partir des exercices terminés.';

  @override
  String get onboardingParentGoal4Label =>
      'Soutenir la préparation aux examens';

  @override
  String get onboardingParentGoal4Sub =>
      'Guider la révision et l\'entraînement avant les évaluations.';

  @override
  String get onboardingGoalTitleTeacher =>
      'Comment veux-tu utiliser Math Intelligence ?';

  @override
  String get onboardingGoalSubTeacher => 'Choisis l\'objectif pour ta classe.';

  @override
  String get onboardingTeacherGoal1Label => 'Suivre les progrès de la classe';

  @override
  String get onboardingTeacherGoal1Sub =>
      'Observe l\'évolution de tes élèves au fil du temps.';

  @override
  String get onboardingTeacherGoal2Label => 'Assigner des exercices';

  @override
  String get onboardingTeacherGoal2Sub =>
      'Définis des séries d\'exercices ciblés pour tes élèves.';

  @override
  String get onboardingTeacherGoal3Label => 'Préparer les examens';

  @override
  String get onboardingTeacherGoal3Sub =>
      'Soutiens la préparation aux examens avec des séries d\'exercices ciblés.';

  @override
  String get onboardingTeacherGoal4Label => 'Explorer le programme';

  @override
  String get onboardingTeacherGoal4Sub =>
      'Parcours les thèmes et les solutions détaillées avant de les assigner.';

  @override
  String get onboardingProfileTitle => 'Enregistre ta progression';

  @override
  String get onboardingProfileSub =>
      'Facultatif — tu peux toujours modifier cela plus tard dans ton profil.';

  @override
  String get onboardingDisplayNameLabel => 'Comment devons-nous t\'appeler ?';

  @override
  String get onboardingDisplayNameSub =>
      'Un surnom suffit — c\'est juste pour ton message de bienvenue.';

  @override
  String get onboardingDisplayNameHint => 'ex. Alex';

  @override
  String get onboardingLearnerNameLabel =>
      'Comment devons-nous appeler ton apprenant ?';

  @override
  String get onboardingLearnerNameSub => 'Personnalise son Maths Journey.';

  @override
  String get onboardingLearnerNameHint => 'p. ex. Alex';

  @override
  String get onboardingRelationshipLabel => 'Ton lien avec l\'apprenant';

  @override
  String get onboardingRelationshipParent => 'Parent';

  @override
  String get onboardingRelationshipGuardian => 'Tuteur légal / Tutrice légale';

  @override
  String get onboardingRelationshipGrandparent => 'Grand-parent';

  @override
  String get onboardingRelationshipTutor => 'Répétiteur/répétitrice';

  @override
  String get onboardingRelationshipOther => 'Autre membre de la famille';

  @override
  String get onboardingParentEmailLabel =>
      'E-mail de l\'adulte accompagnant (facultatif)';

  @override
  String get onboardingParentEmailHint => 'name@example.com';

  @override
  String get onboardingParentEmailSub =>
      'Stocké localement sur cet appareil pour clarifier le compte.';

  @override
  String get onboardingPrivacyNote =>
      'Données de profil locales uniquement. Aucune synchronisation cloud n\'est promise pour cette version.';

  @override
  String get onboardingStartLearning => 'Commencer à apprendre';

  @override
  String get onboardingSkipEmail => 'Ignorer pour l\'instant';

  @override
  String get appearanceLanguageTitle => 'Langue';

  @override
  String get appearanceLanguageSub => 'Langue d\'affichage de l\'application';

  @override
  String get upgradeTitle => 'Activer Premium';

  @override
  String get upgradeBody =>
      'Déverrouille les fonctions Premium avec un abonnement.';

  @override
  String get upgradeViewPacks => 'Voir les packs d\'examens';

  @override
  String get upgradeMaybeLater => 'Peut-être plus tard';

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get termsSub => 'À lire avant utilisation';

  @override
  String get tutorCreditComingSoon => 'Disponible dans les packs d\'examens.';

  @override
  String get upgradeWhatsIncluded => 'Ce qui est inclus';

  @override
  String get upgradeBenefit1Title => 'Tuteur IA illimité';

  @override
  String get upgradeBenefit1Sub =>
      'Pose autant de questions que tu veux, reçois des explications étape par étape et des indices personnalisés — sans limite de crédits.';

  @override
  String get upgradeBenefit2Title => 'Parcours de style Oxford';

  @override
  String get upgradeBenefit2Sub =>
      'Parcours structuré de style Oxford, avec des séries d\'exercices sélectionnés et une progression guidée de KS3 à A-Level (programme anglais).';

  @override
  String get upgradeBenefit3Title => 'Learning Analytics';

  @override
  String get upgradeBenefit3Sub =>
      'Suis ta progression grâce à des graphiques de performance détaillés, la détection de tes points faibles et des recommandations d\'apprentissage personnalisées.';

  @override
  String get upgradeComingSoonLabel => 'Inclus dans Premium';

  @override
  String get upgradeComingSoon1 => 'Abonnements mensuels et annuels';

  @override
  String get upgradeComingSoon2 => 'Comptes familiaux avec plusieurs profils';

  @override
  String get upgradeComingSoon3 =>
      'Rappels de série quotidiens et notifications push';

  @override
  String get upgradeComingSoon4 => 'Succès et récompenses de jalons';

  @override
  String get upgradeJoinEarlyAccess => 'M\'inscrire maintenant';

  @override
  String get upgradeEarlyAccessSnackbar =>
      'Nous te préviendrons dès que Premium sera disponible.';

  @override
  String get profileAboutLabel => 'À propos de l\'application';

  @override
  String get profileReleaseNotes => 'Notes de version';

  @override
  String get tutorEmptyTitle => 'Aucun message pour l\'instant';

  @override
  String get tutorEmptySubtitle =>
      'Pose une question sur n\'importe quel sujet et ton tuteur IA t\'accompagnera étape par étape.';

  @override
  String get homeStreakDays => '5 jours d\'affilée';

  @override
  String get homeAchievementUnlocked => 'Débloqué';

  @override
  String get homeBadgeLocked => 'Verrouillé';

  @override
  String get homeWhatsNewTitle => 'Nouveau dans v1.0';

  @override
  String get homeWhatsNewBody =>
      'Le tuteur IA, le parcours Oxford et les packs d\'examens GCSE sont désormais disponibles.';

  @override
  String get homeDailyGoalTitle => 'Objectif du jour';

  @override
  String get homeDailyGoalSubtitle => 'Résous 15 exercices aujourd\'hui';

  @override
  String homeDailyGoalProgress(int completed, int target) {
    return '$completed / $target complétés';
  }

  @override
  String get tutorHowItWorksTitle => 'Comment fonctionne le tuteur';

  @override
  String get tutorHowItWorksStep1Title => 'Pose une question';

  @override
  String get tutorHowItWorksStep1Sub =>
      'Saisis un problème de maths ou sélectionne une action rapide en haut.';

  @override
  String get tutorHowItWorksStep2Title => 'Reçois une réponse étape par étape';

  @override
  String get tutorHowItWorksStep2Sub =>
      'L\'IA explique la solution pour que tu comprennes chaque étape.';

  @override
  String get tutorHowItWorksStep3Title => 'Mets-le en pratique';

  @override
  String get tutorHowItWorksStep3Sub =>
      'Va à la page d\'entraînement et applique ce que tu as appris.';

  @override
  String get practiceSummaryTitle => 'Session terminée';

  @override
  String practiceSummaryAccuracy(int percent) {
    return '$percent% de précision';
  }

  @override
  String practiceSummaryCorrect(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get practiceSummaryEncouragement =>
      'Bien joué. Un entraînement régulier apporte des progrès durables.';

  @override
  String get practiceSummaryClose => 'Retour à l\'entraînement';

  @override
  String get helpFeatureRequestButton => 'Suggérer une fonctionnalité';

  @override
  String get helpFeatureRequestSnackbar =>
      'Les suggestions de fonctionnalités arrivent bientôt — merci de ton intérêt !';

  @override
  String get helpReportSnackbar =>
      'Merci pour ton signalement ! Nous y jetterons un œil rapidement.';

  @override
  String get mentalMathVaultTitle => 'Coffre de calcul mental';

  @override
  String get mentalMathVaultSubtitle =>
      'Apprends de puissantes astuces de calcul';

  @override
  String get homeFormulaLibraryTitle => 'Formulaire';

  @override
  String get homeFormulaLibrarySubtitle =>
      'Aide-mémoire des principales formules mathématiques';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get dailyBrainTeaser => 'Énigme du jour';

  @override
  String get revealAnswer => 'Afficher la réponse';

  @override
  String get captainNumberFuel => 'Énergie de Captain Number';

  @override
  String get dailyMissionTitle => 'Captain Number a besoin d\'énergie !';

  @override
  String get dailyMissionSubtitle =>
      'Résous 5 questions pour la mission du jour.';

  @override
  String get workedExample => 'Exemple résolu';

  @override
  String get practiceExample => 'Exercice';

  @override
  String get loading => 'Chargement...';

  @override
  String get practiceNoQuestions =>
      'Aucune question d\'entraînement n\'est disponible.';

  @override
  String get practiceTopicDrillEmpty =>
      'Aucune question pour ce thème à ce niveau pour l\'instant. Essaie un autre thème ou un autre niveau.';

  @override
  String get practiceUnavailableTitle =>
      'Cette zone d\'entraînement n\'est pas encore disponible.';

  @override
  String get practiceUnavailableAction => 'Choisir un autre sujet';

  @override
  String get practiceEnglishContentNotice =>
      'Les questions d\'entraînement sont actuellement disponibles uniquement en anglais.';

  @override
  String practiceTopicUnavailableForStage(
      String topic, String stage, String stages) {
    return '$topic n\'est pas encore disponible pour $stage — essayez $stages.';
  }

  @override
  String practiceTopicUnavailableEverywhere(String topic) {
    return '$topic n\'est encore disponible pour aucun niveau.';
  }

  @override
  String get topicHubSubtitle =>
      'Découvrez ce que vous pouvez vraiment faire avec ce sujet';

  @override
  String get topicHubStageLabel => 'Niveau';

  @override
  String get topicHubSectionPractise => 'S\'entraîner';

  @override
  String get topicHubSectionLearn => 'Apprendre';

  @override
  String get topicHubSectionExplore => 'Explorer';

  @override
  String topicHubNoActivities(String stage) {
    return 'Aucune activité n\'est disponible pour ce sujet en $stage pour l\'instant.';
  }

  @override
  String get ratioFoundationsHubCardTitle =>
      'Bases : mise à l\'échelle des rapports';

  @override
  String get ratioFoundationsHubCardReason =>
      'Reconnaître des rapports équivalents, puis s\'entraîner, d\'abord guidé puis seul, à multiplier les deux termes par un même nombre.';

  @override
  String get ratioFoundationsScreenTitle =>
      'Bases : mise à l\'échelle des rapports';

  @override
  String get ratioFoundationsRungRecognise => 'Reconnaître';

  @override
  String get ratioFoundationsRungGuided => 'Entraînement guidé';

  @override
  String get ratioFoundationsRungFluency => 'Automatisation';

  @override
  String get ratioFoundationsShowHint => 'Afficher l\'indice';

  @override
  String get ratioFoundationsHideHint => 'Masquer l\'indice';

  @override
  String get ratioFoundationsCorrect => 'Correct !';

  @override
  String get ratioFoundationsIncorrect => 'Pas tout à fait';

  @override
  String get ratioFoundationsContinue => 'Continuer';

  @override
  String get ratioFoundationsNextItem => 'Exercice suivant';

  @override
  String ratioFoundationsFluencyProgress(int correct, int target) {
    return '$correct exercices d\'automatisation réussis sur $target jusqu\'ici';
  }

  @override
  String get ratioFoundationsCompletionTitle =>
      'Bases de la mise à l\'échelle des rapports terminées.';

  @override
  String get ratioFoundationsCompletionBody =>
      'D\'autres activités sur les rapports arrivent bientôt.';

  @override
  String get mascotGreeting =>
      'Prêt à faire le plein d\'énergie mathématique ?';

  @override
  String get mascotThinking => 'Prends ton temps et réfléchis bien !';

  @override
  String get mascotSuccess => 'Excellent calcul ! Énergie ajoutée.';

  @override
  String get mascotEncouragement => 'Bien essayé. La prochaine est pour toi !';

  @override
  String get mascotLevelUp => 'Mission alimentée ! Captain Number est prêt !';

  @override
  String get homeTopicFractionsTitle => 'Fractions et pourcentages';

  @override
  String get homeTopicFractionsSubtitle => 'Bases et conversions';

  @override
  String get homeTopicAlgebraTitle => 'Bases de l\'algèbre';

  @override
  String get homeTopicAlgebraSubtitle => 'Équations et variables';

  @override
  String get homeTopicStatisticsTitle => 'Statistiques et probabilités';

  @override
  String get homeTopicStatisticsSubtitle => 'Données et hasard';

  @override
  String get homeLearningFractionsTitle => 'Fractions';

  @override
  String get homeLearningFractionsSubtitle =>
      'Apprendre les fractions et les conversions';

  @override
  String get homeLearningStatisticsTitle => 'Statistiques';

  @override
  String get homeLearningStatisticsSubtitle =>
      'Introduction aux données et aux probabilités';

  @override
  String get topicsStandardSelected => 'Parcours standard sélectionné.';

  @override
  String get topicsNoResults => 'Aucun thème trouvé';

  @override
  String get topicsClearFilters => 'Effacer les filtres';

  @override
  String get examPacksCtaSubtitle =>
      'Débloque GCSE Foundation, GCSE Higher, le parcours Oxford et les crédits Tutor.';

  @override
  String get examPacksIntro =>
      'Choisis un pack pour un entraînement ciblé et l\'aide du Tutor.';

  @override
  String examPackSelected(String stage) {
    return '$stage sélectionné';
  }

  @override
  String get examPackKs2Title => 'Mathématiques KS2';

  @override
  String get examPackKs3Title => 'Mathématiques KS3';

  @override
  String get examPackKs4Title => 'Mathématiques KS4 GCSE';

  @override
  String get examPackKs5Title => 'Mathématiques KS5';

  @override
  String get examPackPrimarySubtitle => 'Entraînement de niveau primaire';

  @override
  String get examPackSecondarySubtitle => 'Entraînement de niveau secondaire';

  @override
  String get examPackGcseSubtitle => 'Préparation au GCSE';

  @override
  String get examPackAdvancedSubtitle => 'Entraînement avancé en mathématiques';

  @override
  String get examPackTutorCreditsTitle => 'Crédits Tutor';

  @override
  String get examPackTutorCreditsSubtitle =>
      'Indices, explications et aide pas à pas supplémentaires';

  @override
  String get examPackIncluded => 'Inclus';

  @override
  String get examPackTopUp => 'Recharge';

  @override
  String homeStreakCount(int days) {
    return 'Série de $days jours';
  }

  @override
  String homeMilestone(int days) {
    return 'Palier de $days jours';
  }

  @override
  String get homeRewardsOn => 'Récompenses activées';

  @override
  String get homeRewardsOff => 'Récompenses désactivées';

  @override
  String homeThemeToggleSemanticLabel(String mode) {
    return 'Thème : $mode. Changer de thème';
  }

  @override
  String get homeBadgeFirstSession => 'Première session';

  @override
  String get homeBadgeTenQuestions => '10 questions';

  @override
  String get homeBadgeAlgebraStarter => 'Début en algèbre';

  @override
  String get homeContinueKs2Topic => 'Fractions';

  @override
  String get homeContinueKs2Subtopic => 'Fractions équivalentes';

  @override
  String get homeContinueKs3Topic => 'Algèbre';

  @override
  String get homeContinueKs3Subtopic => 'Résolution d\'équations';

  @override
  String get homeContinueKs4Topic => 'Mathématiques GCSE';

  @override
  String get homeContinueKs4Subtopic => 'Fonctions quadratiques';

  @override
  String get homeContinueKs5Topic => 'Mathématiques pures';

  @override
  String get homeContinueKs5Subtopic => 'Dérivation';

  @override
  String homeContinueSessionProgress(String stage, int answered, int total) {
    return 'Entraînement $stage en cours : $answered questions répondues sur $total';
  }

  @override
  String get homeContinueNoSession => 'Aucune séance d\'entraînement en cours';

  @override
  String get quietStudyModeLabel => 'Mode d\'étude calme';

  @override
  String get quietStudyModeTooltip =>
      'Inspiré de Nyepi, une tradition balinaise de réflexion, de calme et de concentration.';

  @override
  String nextUp(String topic) {
    return 'À suivre : $topic';
  }

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsParentToolsRewards =>
      'Learning Analytics et animations de récompense';

  @override
  String get enableParentTools => 'Activer Learning Analytics';

  @override
  String get parentToolsLocalOnly =>
      'Autoriser Learning Analytics en local uniquement';

  @override
  String get unlockParentTools => 'Déverrouiller Learning Analytics';

  @override
  String get parentToolsPinPrompt =>
      'Crée ou saisis le PIN local à 4 chiffres pour Learning Analytics.';

  @override
  String get parentTeacherTools => 'Learning Analytics';

  @override
  String get createParentPin => 'Créer le code PIN parental';

  @override
  String get parentPinStorageNotice =>
      'Le code PIN à 4 chiffres est stocké localement sous forme de hachage SHA-256. Aucune donnée ne quitte cet appareil.';

  @override
  String get fourDigitPin => 'Code PIN à 4 chiffres';

  @override
  String get openCheatSheet => 'Ouvrir la fiche d\'aide';

  @override
  String get unlockWithPremium => 'Déverrouiller avec Premium';

  @override
  String get rewardsAnimations => 'Animations de récompense';

  @override
  String get rewardsAnimationsSubtitle =>
      'Afficher des célébrations après les bonnes réponses et les jalons';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get rewardsLabel => 'Récompenses';

  @override
  String get premiumFeature => 'Fonction Premium';

  @override
  String get includedInPremium => 'Inclus dans Premium';

  @override
  String get availableInExamPacks => 'Disponible dans les packs d\'examens';

  @override
  String get unlockWithSubscription => 'Déverrouiller avec un abonnement';

  @override
  String get enterParentPin => 'Entrer le code PIN parental';

  @override
  String get resetParentPin => 'Réinitialiser le code PIN parental';

  @override
  String get currentPin => 'Code PIN actuel';

  @override
  String get resetLabel => 'Réinitialiser';

  @override
  String get vaultLoadError => 'Le coffre n\'a pas pu être chargé.';

  @override
  String get pinMustBeFourDigits => 'Entrez exactement 4 chiffres.';

  @override
  String get pinIncorrect => 'Code PIN incorrect.';

  @override
  String get pinResetFailed => 'Échec de la réinitialisation du PIN.';

  @override
  String get navJourney => 'Journey';

  @override
  String get navMore => 'Plus';

  @override
  String get interactiveStudiosTitle => 'Studios interactifs';

  @override
  String get footballStudioDescription =>
      'Football Studio propose des activités d\'application sur les coordonnées, les rapports et les échelles, les angles, la relation distance-temps-vitesse, les aires et l\'algèbre.';

  @override
  String get footballStudioChecking =>
      'Vérification de l\'installation de Football Studio…';

  @override
  String get footballStudioInstalled =>
      'Football Studio est installé et prêt à s\'ouvrir.';

  @override
  String get footballStudioUnavailable =>
      'Football Studio n\'est pas installé sur cet appareil.';

  @override
  String get footballStudioInstallNeeded =>
      'Installe Football Studio séparément pour ouvrir ces activités.';

  @override
  String get footballStudioOpen => 'Ouvrir Football Studio';

  @override
  String get footballStudioOpening => 'Ouverture de Football Studio…';

  @override
  String get footballStudioCheckFailed =>
      'Impossible de vérifier si Football Studio est installé.';

  @override
  String get footballStudioLaunchFailed =>
      'Football Studio est installé, mais Android n\'a pas pu l\'ouvrir.';

  @override
  String get footballStudioTryAgain => 'Réessayer d\'ouvrir';

  @override
  String get footballStudioCheckAgain => 'Vérifier à nouveau';

  @override
  String get footballStudioAndroidOnly =>
      'Football Studio est disponible sous forme d\'application Android distincte.';

  @override
  String get footballStudioProgressOwnership =>
      'Dans la V1, les réussites et les progrès restent sur cet appareil, dans Football Studio. Unified Math Tutor ne les lit pas et ne les partage pas.';

  @override
  String get navHideAction => 'Masquer la navigation';

  @override
  String get navShowAction => 'Afficher la navigation';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get journeyTitle => 'Ton Journey';

  @override
  String get journeySubtitle =>
      'Séries, réussites et étapes clés au même endroit.';

  @override
  String get journeyTeaserSubtitle =>
      'Consulte ta série, tes réussites et tes étapes clés';

  @override
  String get practiceExitSessionTitle => 'Quitter la séance ?';

  @override
  String get practiceExitSessionBody =>
      'Ta progression actuelle risque de ne pas être enregistrée.';

  @override
  String get onboardingDiscardTitle => 'Supprimer tes réponses ?';

  @override
  String get onboardingDiscardBody =>
      'Si tu reviens en arrière, ce que tu as saisi à cette étape sera effacé.';

  @override
  String get onboardingProductName => 'Math Intelligence';

  @override
  String get onboardingTechBadge =>
      'Propulsé par Adaptive Learning Intelligence';

  @override
  String get onboardingHeroStatement =>
      'Développe ta pensée mathématique.\nLibère ton potentiel.';

  @override
  String get onboardingSupportingStatement =>
      'Apprentissage personnalisé.\nProgrès mesurables.';

  @override
  String get onboardingRoleClarification =>
      'Pour les parents, tuteurs, enseignants, répétiteurs et familles en école à domicile.';

  @override
  String get onboardingCreateAccount => 'Créer un compte';

  @override
  String get onboardingCreateAccountSub =>
      'Enregistre la progression, le parcours Maths Journey et les réussites sur cet appareil.';

  @override
  String get learningAnalyticsTitle => 'Learning Analytics';

  @override
  String get learningAnalyticsSummary =>
      'Comprendre les progrès, repérer les lacunes et soutenir la prochaine étape.';

  @override
  String get learningAnalyticsEmptyState =>
      'Termine une séance d’entraînement pour commencer à créer Learning Analytics.';

  @override
  String get exploreMathIntelligenceTitle => 'Découvrir Math Intelligence';

  @override
  String get exploreHeaderSubtitle =>
      'Ce que Math Intelligence propose aujourd\'hui, et ce qui arrive ensuite.';

  @override
  String get exploreAvailableTodaySection => 'DISPONIBLE AUJOURD\'HUI';

  @override
  String get exploreInAtelierSection => 'EN ATELIER';

  @override
  String get exploreInAtelierBadge => 'En atelier';

  @override
  String get exploreInDevelopmentNote =>
      'Cette fonctionnalité est actuellement en cours de développement.';

  @override
  String get exploreRoadmapTitle => 'Philosophie de développement';

  @override
  String get exploreRoadmapBody =>
      'Math Intelligence est conçu pour évoluer avec le temps. Certaines fonctionnalités sont disponibles dès aujourd\'hui. D\'autres sont en cours de développement et de test avant leur lancement.';

  @override
  String get explorePersonalisedPracticeTitle => 'Entraînement personnalisé';

  @override
  String get explorePersonalisedPracticeBody =>
      'Des sessions de questions adaptatives selon ton niveau et tes objectifs d\'apprentissage.';

  @override
  String get exploreTopicLearningTitle => 'Apprentissage par thème';

  @override
  String get exploreTopicLearningBody =>
      'Concentre-toi sur des thèmes mathématiques précis.';

  @override
  String get exploreTimedChallengesTitle => 'Défis chronométrés';

  @override
  String get exploreTimedChallengesBody =>
      'Développe ta rapidité et ta confiance.';

  @override
  String get exploreExamSimulatorTitle => 'Simulateur d\'examen';

  @override
  String get exploreExamSimulatorBody =>
      'Entraîne-toi avec des sessions d\'examen structurées.';

  @override
  String get exploreMathsJourneyTitle => 'Mon Maths Journey';

  @override
  String get exploreMathsJourneyBody =>
      'Suis ton parcours d\'apprentissage au fil du temps.';

  @override
  String get exploreLearningAnalyticsBody =>
      'Suis tes progrès et repère les axes d\'amélioration.';

  @override
  String get exploreFormulaLibraryBody => 'Référence rapide, même hors ligne.';

  @override
  String get explorePhotoUploadTitle => 'Envoi de questions en photo';

  @override
  String get explorePhotoUploadBody =>
      'Envoie des fiches d\'exercices, des pages de manuel ou des questions d\'examen.';

  @override
  String get exploreMarkMyPaperTitle => 'Corriger mon travail';

  @override
  String get exploreMarkMyPaperBody =>
      'Reçois un retour structuré sur ton travail terminé.';

  @override
  String get exploreExaminerIntelligenceTitle =>
      'Intelligence de l\'examinateur';

  @override
  String get exploreExaminerIntelligenceBody =>
      'Découvre comment les examinateurs attribuent les points et repère les erreurs fréquentes.';

  @override
  String get exploreAdaptiveStudyPlansTitle => 'Plans de révision adaptatifs';

  @override
  String get exploreAdaptiveStudyPlansBody =>
      'Des recommandations de travail personnalisées selon ton parcours d\'apprentissage.';

  @override
  String get exploreTutorConversationsTitle => 'Conversations avec le tuteur';

  @override
  String get exploreTutorConversationsBody =>
      'Un accompagnement mathématique en langage naturel.';

  @override
  String get journeyCardTitleDefault => 'Mon Maths Journey';

  @override
  String journeyCardTitleNamed(String name) {
    return 'Le Maths Journey de $name';
  }

  @override
  String get journeyCardCurrentFocusLabel => 'Objectif actuel';

  @override
  String get journeyCardGettingStarted => 'C\'est parti';

  @override
  String get journeyCardCurrentStreakLabel => 'Série actuelle';

  @override
  String get journeyCardStartStreakToday => 'Démarre ta série aujourd\'hui';

  @override
  String journeyCardStreakDays(int days) {
    return 'Série de $days jours';
  }

  @override
  String get journeyCardNextMilestoneLabel => 'Prochain palier';

  @override
  String journeyCardDaysToMilestoneOne(int milestone) {
    return 'Encore 1 jour avant ta série de $milestone jours';
  }

  @override
  String journeyCardDaysToMilestoneMany(int days, int milestone) {
    return 'Encore $days jours avant ta série de $milestone jours';
  }

  @override
  String get journeyCardAllMilestonesReached =>
      'Tu as atteint tous les paliers de série !';

  @override
  String get journeyCardGoalConfidence => 'Tu renforces ta confiance';

  @override
  String get journeyCardGoalSchool => 'Tu améliores tes maths scolaires';

  @override
  String get journeyCardGoalExams => 'Tu te prépares aux examens';

  @override
  String get journeyCardGoalChallenge => 'Tu relèves des défis';

  @override
  String get journeyCardGoalParentGaps => 'Tu repères des lacunes';

  @override
  String get journeyCardGoalParentProgress =>
      'Tu suis les progrès dans le temps';

  @override
  String get journeyCardGoalParentGcse => 'Tu te prépares au GCSE';

  @override
  String get journeyCardGoalTeacherMonitor =>
      'Tu suis les progrès de la classe';

  @override
  String get journeyCardGoalTeacherAssign => 'Tu assignes des exercices';

  @override
  String get journeyCardGoalTeacherExplore => 'Tu explores le programme';

  @override
  String get mathStudioNavCardTitle => 'Math Studio';

  @override
  String get mathStudioNavCardSubtitle =>
      'Découvre les maths que tu utilises déjà';

  @override
  String get mathStudioHubTitle => 'Math Studio';

  @override
  String get mathStudioHubTagline =>
      'Découvre les mathématiques que tu utilises depuis toujours.';

  @override
  String get mathStudioBuildConfidenceTitle => 'Renforcer la confiance';

  @override
  String get mathStudioBuildConfidenceSubtitle =>
      'Entraînement doux et sans chrono, avec des explications détaillées';

  @override
  String get mathStudioMentalMathsTitle => 'Calcul mental';

  @override
  String get mathStudioMentalMathsSubtitle =>
      'Strategies numeriques quotidiennes, sans pression';

  @override
  String get mathStudioVisualMathsTitle => 'Maths visuelles';

  @override
  String get mathStudioVisualMathsSubtitle =>
      'Vivre les maths a travers des modeles que tu peux manipuler';

  @override
  String get mathStudioDiscoveryTitle => 'Bibliotheque de decouvertes';

  @override
  String get mathStudioDiscoverySubtitle =>
      'Des maths bien reelles, une carte a la fois';

  @override
  String get mathStudioMathMagicTitle => 'Maths & Magie';

  @override
  String get mathStudioMathMagicSubtitle =>
      'Énigmes, motifs et surprises mathématiques ludiques';

  @override
  String get mathStudioMathMagicBody =>
      'Enigmes recreatives, tours de magie numeriques et curiosites mathematiques';

  @override
  String get mathStudioMathMagicNumberTricksLabel => 'Tours de nombres visuels';

  @override
  String get mathStudioMathMagicNumberTricksSubtitle =>
      'Suis un tour de nombres, etape par etape';

  @override
  String get mathStudioMathMagicPatternsLabel => 'Motifs';

  @override
  String get mathStudioMathMagicPatternsSubtitle =>
      'Fais grandir un motif de points et decouvre la regle qui se cache derriere';

  @override
  String get mathStudioMathMagicMagicSquaresLabel => 'Carres magiques';

  @override
  String get mathStudioMathMagicMagicSquaresSubtitle =>
      'Place les nombres pour que chaque ligne fasse le meme total';

  @override
  String get mathStudioMathMagicParityLabel => 'Parite';

  @override
  String get mathStudioMathMagicParitySubtitle =>
      'Explore ce qui se passe quand on additionne des nombres pairs et impairs';

  @override
  String get mathStudioSpatialIntelligenceTitle => 'Intelligence spatiale';

  @override
  String get mathStudioSpatialIntelligenceSubtitle =>
      'Développe ton sens de la forme, de l\'espace et du mouvement';

  @override
  String get mathStudioSpatialIntelligenceBody =>
      'Patrons de cubes, rotations, transformations et casse-tetes spatiaux';

  @override
  String get mathStudioInDevelopmentBadge => 'En développement';

  @override
  String get mathStudioInDevelopmentNote =>
      'Cette section est encore en construction - reviens bientot pour du nouveau contenu.';

  @override
  String get mathStudioSpatialCubeActivitiesLabel => 'Activites avec des cubes';

  @override
  String get mathStudioSpatialRotationsLabel => 'Rotations';

  @override
  String get mathStudioSpatialTransformationsLabel => 'Transformations';

  @override
  String get mathStudioSpatialPuzzlesLabel => 'Casse-tetes spatiaux';

  @override
  String get mathStudioSpatialCubeNetsLabel => 'Patrons de cube';

  @override
  String get mathStudioSpatialCubeNetsSubtitle =>
      'Determine quels patrons se replient en un cube ferme';

  @override
  String get mathStudioSpatialRotationsSubtitle =>
      'Fais tourner une forme autour d\'un point fixe et observe ce qui change';

  @override
  String get mathStudioSpatialTransformationsSubtitle =>
      'Translation, réflexion, rotation et agrandissement sur un quadrillage';

  @override
  String get mathStudioSpatialPuzzlesSubtitle =>
      'Courtes énigmes sur les formes, l\'espace et la pensée en 3D';

  @override
  String get mathStudioFeaturedFormatsSectionLabel => 'Formats à découvrir';

  @override
  String get mathStudioRelatedLabsSectionLabel => 'Laboratoires lies';

  @override
  String get mathStudioSpatialLabsEntrySubtitle =>
      'Essaie Flight Path Lab et d\'autres outils pratiques qui developpent le raisonnement spatial';

  @override
  String get mathStudioDiscoveryEmptyCategory =>
      'D\'autres cartes pour cette categorie arrivent bientot.';

  @override
  String get mathStudioCategoryEverydayLife => 'Vie quotidienne';

  @override
  String get mathStudioCategoryShopping => 'Achats';

  @override
  String get mathStudioCategoryCooking => 'Cuisine';

  @override
  String get mathStudioCategorySports => 'Sport';

  @override
  String get mathStudioCategoryAviation => 'Aviation';

  @override
  String get mathStudioCategoryTruckingLogistics => 'Transport et logistique';

  @override
  String get mathStudioCategoryHealthcare => 'Sante';

  @override
  String get mathStudioCategoryEngineeringConstruction =>
      'Ingenierie et construction';

  @override
  String get mathStudioCategoryArtDesign => 'Art et design';

  @override
  String get mathStudioCategoryGaming => 'Jeux video';

  @override
  String get mathStudioCategoryBusinessFinance => 'Commerce et finance';

  @override
  String get mathStudioCategoryArchitectureConstruction =>
      'Architecture et construction';

  @override
  String get mathStudioCategoryEnvironmentClimate => 'Environnement et climat';

  @override
  String get mathStudioCategoryComputingCryptography =>
      'Informatique et cryptographie';

  @override
  String get mathStudioCategoryAll => 'Tout';

  @override
  String get mathStudioDifficultyFoundation => 'Fondamental';

  @override
  String get mathStudioDifficultyIntermediate => 'Intermediaire';

  @override
  String get mathStudioDifficultyAdvanced => 'Avance';

  @override
  String get mathStudioThinkLabel => 'Reflechis a ton rythme';

  @override
  String get mathStudioRevealButton => 'Revele la solution';

  @override
  String get mathStudioRevealedLabel => 'Solution detaillee';

  @override
  String get mathStudioWhereYoullUseThisLabel => 'Ou tu utiliseras cela';

  @override
  String get mathStudioFollowUpLabel => 'A toi d\'essayer';

  @override
  String get mathStudioFollowUpCheckButton => 'Verifier ma reponse';

  @override
  String get mathStudioFollowUpCorrect => 'Bien joué – c\'est exact.';

  @override
  String get mathStudioFollowUpTryAgain =>
      'Pas tout à fait – revois les étapes ci-dessus.';

  @override
  String get mathStudioFollowUpAnswerLabel => 'Reponse';

  @override
  String get mathStudioExportButton => 'Imprimer ou partager';

  @override
  String get mathStudioExportChallengeOnly => 'Fiche defi';

  @override
  String get mathStudioExportSolutionOnly => 'Fiche solution';

  @override
  String get mathStudioExportCombined => 'Defi + solution';

  @override
  String get mathStudioExportIncludeNameLabel =>
      'Inclure mon nom sur cet export';

  @override
  String get mathStudioExportShareAction => 'Partager';

  @override
  String get captainMathCurious => 'Il y a une decouverte ici — regarde.';

  @override
  String get captainMathEncouraging => 'Bien pense — continue.';

  @override
  String get captainMathCalm => 'Remarque comment cela se relie a autre chose.';

  @override
  String get captainMathCelebrating => 'Bravo !';

  @override
  String get mentalMathsCategoryNumberBonds => 'Complements numeriques';

  @override
  String get mentalMathsCategoryDecomposition => 'Décomposition';

  @override
  String get mentalMathsCategoryCompensation => 'Compensation';

  @override
  String get mentalMathsCategoryEstimation => 'Estimation';

  @override
  String get mentalMathsCategoryMultiplicationStrategies =>
      'Strategies de multiplication';

  @override
  String get mentalMathsCategoryDivisionStrategies => 'Strategies de division';

  @override
  String get mentalMathsCategoryPercentages => 'Pourcentages';

  @override
  String get mentalMathsCategoryFractions => 'Fractions';

  @override
  String get mentalMathsCategoryPlaceValue => 'Valeur de position';

  @override
  String get mentalMathsCategoryPatternRecognition =>
      'Reconnaissance de motifs';

  @override
  String get mentalMathsTodaysChallenge => 'Le defi du jour';

  @override
  String get mentalMathsUntimedNote =>
      'Pas de chronomètre — prends le temps qu\'il te faut.';

  @override
  String buildConfidenceProgress(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String get buildConfidenceContinueButton => 'Continuer';

  @override
  String get buildConfidenceCompletionTitle => 'Bien joué';

  @override
  String get buildConfidenceCompletionBody =>
      'Tu as termine la session d\'aujourd\'hui a ton propre rythme. Reviens quand tu es pret pour la suivante.';

  @override
  String get buildConfidenceDoneButton => 'Termine';

  @override
  String get visualMathsNumberLineTitle => 'Droite numérique';

  @override
  String get visualMathsNumberLineSubtitle =>
      'Fais glisser le point pour explorer les nombres sur une droite';

  @override
  String get visualMathsFractionBarsTitle => 'Barres de fractions';

  @override
  String get visualMathsFractionBarsSubtitle =>
      'Compare des fractions sous forme de barres, cote a cote';

  @override
  String get visualMathsAbacusTitle => 'Boulier anime';

  @override
  String get visualMathsAbacusSubtitle =>
      'Vois la valeur de position en action, boule par boule';

  @override
  String get visualMathsPlaceValueTitle => 'Explorateur de valeur de position';

  @override
  String get visualMathsPlaceValueSubtitle =>
      'Decompose les nombres selon leur valeur de position';

  @override
  String get visualMathsInteractiveBadge => 'Interactif';

  @override
  String get visualMathsPreviewBadge => 'Aperçu';

  @override
  String get visualMathsComingSoonNote =>
      'Version interactive disponible dans une prochaine version.';

  @override
  String get visualMathsTryAnotherExample => 'Essayer un autre exemple';

  @override
  String get numberLineExampleBasicWholeNumber =>
      'Un nombre entier sur une droite de 0 a 10';

  @override
  String get numberLineExampleNegativeNumber =>
      'Un nombre negatif sur une droite de −10 a 10';

  @override
  String get numberLineExampleSimpleFraction =>
      'Une fraction sur une droite de 0 a 1';

  @override
  String get numberLineExampleDecimal =>
      'Un nombre decimal sur une droite de 0 a 5';

  @override
  String get fractionBarsCaption1 =>
      '1/2 est exactement la moitié de la barre entière.';

  @override
  String get fractionBarsCaption2 =>
      '2/4 couvre la même longueur que 1/2 — des fractions équivalentes.';

  @override
  String get fractionBarsCaption3 =>
      '3/4 est plus que la moitié, moins que le tout.';

  @override
  String get fractionBarsCaption4 =>
      '5/8 dépasse tout juste la moitié de la barre entière.';

  @override
  String get abacusCaption1 =>
      'Une boule deplacee dans la colonne des unites represente 1.';

  @override
  String get abacusCaption2 =>
      'Dix unites se regroupent en une boule dans la colonne des dizaines.';

  @override
  String get abacusCaption3 =>
      'Une boule dans la colonne des centaines vaut 100 unites.';

  @override
  String get placeValueCaption1 =>
      '3742 se decompose en 3 milliers, 7 centaines, 4 dizaines, 2 unites.';

  @override
  String get placeValueCaption2 =>
      '6.4 se décompose en 6 unités et 4 dixièmes.';

  @override
  String get placeValueCaption3 =>
      '805 se decompose en 8 centaines, 0 dizaine, 5 unites — le 0 occupe la position des dizaines.';

  @override
  String get abacusColumnHundreds => 'Centaines';

  @override
  String get abacusColumnTens => 'Dizaines';

  @override
  String get abacusColumnOnes => 'Unites';

  @override
  String get mathStudioRecallCardsTitle => 'Cartes memo';

  @override
  String get mathStudioRecallCardsSubtitle =>
      'Entrainement rapide pour les faits à retenir';

  @override
  String get recallCardsHubTitle => 'Cartes memo';

  @override
  String get recallCardsHubSubtitle =>
      'Entrainement court et cible pour les formules, le vocabulaire, les symboles et les idées qui les sous-tendent';

  @override
  String get recallCardsQuickReviewTitle => 'Revision rapide de cinq cartes';

  @override
  String get recallCardsQuickReviewSubtitle =>
      'Une courte sélection quotidienne, choisie pour toi';

  @override
  String get recallCardsReviewDueTitle => 'Revisions dues';

  @override
  String recallCardsReviewDueCount(int count) {
    return '$count a reviser';
  }

  @override
  String get recallCardsReviewDueEmpty =>
      'Rien a reviser pour le moment — bravo';

  @override
  String get recallCardsBrowseByTopicTitle => 'Parcourir par thème';

  @override
  String get recallCardsBrowseByTypeTitle => 'Parcourir par type de carte';

  @override
  String get recallCardsTopicFilterGroupLabel => 'Sujet';

  @override
  String get recallCardsTypeFilterGroupLabel => 'Type de carte';

  @override
  String get recallCardsMoreChipLabel => 'Plus';

  @override
  String get recallCardsMoreTopicsSheetTitle => 'Plus de sujets';

  @override
  String get recallCardsMoreTypesSheetTitle => 'Plus de types de cartes';

  @override
  String get recallCardsClearFiltersButton => 'Effacer les filtres';

  @override
  String get recallCardsSearchTitle => 'Recherche';

  @override
  String get recallCardsSearchHint =>
      'Rechercher des formules, des termes et des idées';

  @override
  String get recallCardsBookmarksTitle => 'Favoris';

  @override
  String get recallCardsEmptyBookmarks =>
      'Pas encore de favoris — appuie sur l\'icone favori d\'une carte pour l\'enregistrer ici';

  @override
  String get recallCardsNoResults => 'Aucune carte trouvee';

  @override
  String get recallCardsRevealButton => 'Reveler la reponse';

  @override
  String get recallCardsRevealedLabel => 'Reponse';

  @override
  String get recallCardsExplainLabel => 'Pourquoi ca marche';

  @override
  String get recallCardsCommonMistakeLabel => 'Erreur frequente';

  @override
  String get recallCardsConnectLabel => 'Ou c\'est utilise';

  @override
  String get recallCardsRelatedDiscoveryLabel => 'Cartes Decouverte associees';

  @override
  String get recallCardsRelatedPracticeLabel => 'Exercices associes';

  @override
  String get recallCardsRelatedLabsLabel => 'Laboratoires interactifs associes';

  @override
  String get recallCardsLabComingSoon => 'Bientot disponible';

  @override
  String get recallCardsRememberedButton => 'Je m\'en souvenais';

  @override
  String get recallCardsNotYetButton => 'Pas encore';

  @override
  String get recallCardsAskMeTomorrowButton => 'Redemande-moi demain';

  @override
  String get recallCardsBookmarkAdd => 'Ajouter cette carte aux favoris';

  @override
  String get recallCardsBookmarkRemove => 'Retirer des favoris';

  @override
  String get recallCardsExportButton => 'Imprimer ou partager';

  @override
  String get recallCardsExportFiveCardSheet =>
      'Feuille de revision (questions seulement)';

  @override
  String get recallCardsExportAnswerSheet => 'Feuille de réponses';

  @override
  String get recallCardsSessionComplete => 'Session terminée';

  @override
  String get recallCardsSessionCompleteSubtitle =>
      'Bravo — reviens demain pour continuer';

  @override
  String recallCardsCardOf(int current, int total) {
    return 'Carte $current sur $total';
  }

  @override
  String get recallCardsStateNew => 'Nouveau';

  @override
  String get recallCardsStateLearning => 'En apprentissage';

  @override
  String get recallCardsStateReviewDue => 'Revision due';

  @override
  String get recallCardsStateMastered => 'Maîtrisé';

  @override
  String get recallCardsTypeFormula => 'Formule';

  @override
  String get recallCardsTypeMeaning => 'Signification';

  @override
  String get recallCardsTypeSymbol => 'Symbole';

  @override
  String get recallCardsTypeVocabulary => 'Vocabulaire';

  @override
  String get recallCardsTypeStrategy => 'Strategie';

  @override
  String get recallCardsTypeMisconception => 'Idee recue';

  @override
  String get recallCardsTypeVisual => 'Visuel';

  @override
  String get recallCardsTypeRealWorldConnection => 'Lien avec le reel';

  @override
  String get recallCardsTopicNumber => 'Nombres';

  @override
  String get recallCardsTopicRatioAndProportion => 'Rapports et proportions';

  @override
  String get recallCardsTopicAlgebra => 'Algèbre';

  @override
  String get recallCardsTopicGeometryAndMeasures => 'Géométrie et mesures';

  @override
  String get recallCardsTopicStatistics => 'Statistiques';

  @override
  String get recallCardsTopicProbability => 'Probabilités';

  @override
  String get mathStudioInteractiveLabsTitle => 'Laboratoires interactifs';

  @override
  String get mathStudioInteractiveLabsSubtitle =>
      'Des mathématiques concrètes à toucher, modifier et tester';

  @override
  String get labsHubTitle => 'Laboratoires interactifs';

  @override
  String get labsHubSubtitle =>
      'Voir un concept, le toucher, le modifier et tester ta prediction';

  @override
  String get labsResetButton => 'Réinitialiser';

  @override
  String get labsCheckButton => 'Verifier';

  @override
  String get labsNextChallengeButton => 'Suivant';

  @override
  String get labsFeedbackCorrect => 'Bravo — c\'est exact.';

  @override
  String get labsFeedbackTryAgain => 'Pas tout a fait — essaie encore.';

  @override
  String get labsRelatedRecallCardsLabel => 'Cartes memo associees';

  @override
  String get labsFractionBuilderTitle => 'Constructeur de fractions';

  @override
  String get labsFractionBuilderSubtitle =>
      'Construis une fraction en remplissant des parts egales';

  @override
  String get labsFractionBuilderConcept =>
      'Une fraction compte des parts egales d\'un tout. Touche les segments pour les remplir et atteindre la fraction cible.';

  @override
  String get labsFractionBuilderWhereUsed =>
      'Partager la nourriture équitablement, lire une recette et mesurer des ingrédients reposent tous sur des fractions d\'un tout.';

  @override
  String labsFractionBuilderPrompt(int numerator, int denominator) {
    return 'Remplis $numerator segments sur $denominator.';
  }

  @override
  String labsFractionBuilderFilledCount(int filled, int denominator) {
    return '$filled sur $denominator remplis';
  }

  @override
  String get labsAlgebraBalanceTitle => 'Balance algebrique';

  @override
  String get labsAlgebraBalanceSubtitle =>
      'Garde les deux plateaux égaux pour résoudre x';

  @override
  String get labsAlgebraBalanceConcept =>
      'Une équation reste vraie seulement si tu fais la même chose des deux côtés. Simplifie étape par étape jusqu\'à isoler x.';

  @override
  String get labsAlgebraBalanceWhereUsed =>
      'Repartir d\'un total pour trouver une quantité inconnue utilise exactement ce principe d\'équilibre.';

  @override
  String labsAlgebraBalanceEquationLabel(String equation) {
    return 'Equation : $equation';
  }

  @override
  String get labsAlgebraBalanceStep1Button => 'Retirer la constante';

  @override
  String get labsAlgebraBalanceStep2Button => 'Diviser pour isoler x';

  @override
  String labsAlgebraBalanceSolvedFeedback(int x) {
    return 'Résolu ! x = $x';
  }

  @override
  String get labsNumberLineExplorerTitle => 'Explorateur de droite numérique';

  @override
  String get labsNumberLineExplorerSubtitle =>
      'Fais glisser pour atteindre une valeur sur la droite';

  @override
  String get labsNumberLineExplorerConcept =>
      'La position d\'un nombre sur une droite numérique correspond à sa valeur — y compris les nombres négatifs et les décimales.';

  @override
  String get labsNumberLineExplorerWhereUsed =>
      'Lire un thermometre, une frise chronologique ou une echelle de mesure repose sur cette correspondance entre position et valeur.';

  @override
  String labsNumberLineExplorerPrompt(String target) {
    return 'Fais glisser le point sur $target.';
  }

  @override
  String get labsFlightPathLabTitle => 'Laboratoire de trajectoire de vol';

  @override
  String get labsFlightPathLabSubtitle =>
      'Regle un cap et une vitesse pour atteindre la cible';

  @override
  String get labsFlightPathLabConcept =>
      'Un cap (relèvement) et une vitesse, maintenus pendant un temps fixe, déterminent exactement où tu arrives — cela combine les relèvements avec vitesse, distance et temps.';

  @override
  String get labsFlightPathLabWhereUsed =>
      'Les pilotes et les marins utilisent ensemble le relèvement et la vitesse pour naviguer vers une destination.';

  @override
  String labsFlightPathLabPrompt(int bearing, int distance) {
    return 'Cible : relevement $bearing°, a $distance km. Le temps de vol est fixe a 2 heures — choisis un cap et une vitesse pour l\'atteindre.';
  }

  @override
  String get labsFlightPathLabRadarLabel =>
      'Une vue radar montrant la cible et, après un vol test, l\'endroit où l\'avion a atterri.';

  @override
  String labsFlightPathLabSpeedLabel(int speed) {
    return 'Vitesse : $speed km/h';
  }

  @override
  String get labsFlightPathLabTestButton => 'Vol test';

  @override
  String get labsFlightPathLabResultSpotOn => 'En plein dans le mille !';

  @override
  String get labsFlightPathLabResultClose =>
      'Proche — essaie un petit ajustement.';

  @override
  String get labsFlightPathLabResultTryAgain => 'Ajuste le cap ou la vitesse.';

  @override
  String labsFlightPathLabResultDistance(int distance) {
    return 'Tu as atterri a $distance km de la cible.';
  }

  @override
  String get labsDataDetectiveTitle => 'Detective des donnees';

  @override
  String get labsDataDetectiveSubtitle =>
      'Vois comment une valeur aberrante change une moyenne';

  @override
  String get labsDataDetectiveConcept =>
      'La moyenne est bien plus attiree par une valeur aberrante que la mediane. Retire des valeurs et observe chaque moyenne se mettre a jour en direct.';

  @override
  String get labsDataDetectiveWhereUsed =>
      'Rapporter un salaire, un prix ou un score \'typique\' de façon équitable suppose de savoir quand la moyenne est trompeuse et la médiane un meilleur résumé.';

  @override
  String get labsDataDetectiveAddValueButton => 'Ajouter une valeur typique';

  @override
  String get labsDataDetectivePredictionPrompt =>
      'Laquelle changera le plus une fois la valeur aberrante retiree ?';

  @override
  String get labsDataDetectivePredictMeanButton => 'Moyenne';

  @override
  String get labsDataDetectivePredictMedianButton => 'Mediane';

  @override
  String get labsDataDetectiveRevealButton =>
      'Retirer la valeur aberrante et reveler';

  @override
  String get labsDataDetectiveCorrectPrediction => 'Prediction correcte !';

  @override
  String get labsDataDetectiveIncorrectPrediction =>
      'Pas tout a fait — regarde l\'ecart ci-dessous.';

  @override
  String labsDataDetectiveShiftSummary(String meanShift, String medianShift) {
    return 'La moyenne a bouge de $meanShift, la mediane de $medianShift.';
  }

  @override
  String get labsDataDetectiveMeanLabel => 'Moyenne';

  @override
  String get labsDataDetectiveMedianLabel => 'Mediane';

  @override
  String get labsDataDetectiveRangeLabel => 'Etendue';

  @override
  String get labsSpatialCubeLabTitle => 'Laboratoire du cube spatial';

  @override
  String get labsSpatialCubeLabSubtitle =>
      'Fais pivoter, deplie et explore un cube etiquete';

  @override
  String get labsSpatialCubeLabIntro =>
      'Fais glisser le cube pour le tourner. Remarque que les faces restent a la meme place les unes par rapport aux autres, quel que soit le sens de rotation.';

  @override
  String get labsSpatialCubeLabFreePlayCaption =>
      'Essaie : fais glisser le cube, ou utilise les boutons ci-dessous.';

  @override
  String get labsSpatialCubeWhichFaceOppositeTitle =>
      'Quelle face est opposée ?';

  @override
  String get labsSpatialCubeWhichFaceOppositeSubtitle =>
      'Prédis la face opposée, puis vérifie en tournant le cube';

  @override
  String get labsSpatialCubeRotateToMatchTitle =>
      'Tourner pour faire correspondre';

  @override
  String get labsSpatialCubeRotateToMatchSubtitle =>
      'Tourne ton cube pour qu\'il corresponde a l\'orientation cible';

  @override
  String get labsSpatialCubeHiddenFaceTitle => 'Face cachee';

  @override
  String get labsSpatialCubeHiddenFaceSubtitle =>
      'Trouve quelle étiquette se trouve sur une face que tu ne vois pas';

  @override
  String get labsSpatialCubeNetExplorerTitle =>
      'Explorateur de patrons de cube';

  @override
  String get labsSpatialCubeNetExplorerSubtitle =>
      'Predis les faces opposees sur un patron a plat, puis plie-le';

  @override
  String get labsEarlyMathsPlaygroundTitle =>
      'Aire de jeu de maths pour les tout-petits';

  @override
  String get labsEarlyMathsPlaygroundSubtitle =>
      'Activités calmes et ludiques pour compter, partager et découvrir les premières fractions, pour les jeunes apprenants';

  @override
  String get earlyMathsPlaygroundIntro =>
      'Un espace calme et sans limite de temps où les jeunes apprenants peuvent s\'exercer à compter, à partager et à découvrir les premières fractions — sans points, sans chronomètre, sans pression.';

  @override
  String get feedTheHungryPandaTitle => 'Nourris le panda affame';

  @override
  String get feedTheHungryPandaSubtitle =>
      'Compte les pommes une par une pour nourrir le panda';

  @override
  String get abacusPlayModeGuided => 'Guidé';

  @override
  String get abacusPlayModeFree => 'Exploration libre';

  @override
  String get abacusPlayFreeTitle => 'Exploration libre';

  @override
  String get abacusPlayFreeIntro =>
      'Fais glisser les boules de l\'autre côté de la barre pour former n\'importe quel nombre jusqu\'à 999. Il n\'y a pas d\'objectif ici. Explore simplement.';

  @override
  String get abacusPlayHowTo =>
      'Touche une boule ou fais-la glisser de l\'autre côté de la barre pour la compter. Touche une boule comptée pour la renvoyer.';

  @override
  String get abacusPlayReset => 'Réinitialiser';

  @override
  String get abacusPlayBuildTitle => 'Former un nombre';

  @override
  String get abacusPlayBuildTask =>
      'Forme 34. Fais glisser 3 dizaines et 4 unités de l\'autre côté de la barre.';

  @override
  String get abacusPlayBuildDone => 'Tu as formé 34 : 3 dizaines et 4 unités.';

  @override
  String get abacusPlayBreakTitle => 'Décomposer un nombre';

  @override
  String get abacusPlayBreakTask =>
      'Voici 47. Fais glisser les 7 unités en arrière pour qu\'il ne reste que les dizaines.';

  @override
  String get abacusPlayBreakDone => '47 se décompose en 40 et 7.';

  @override
  String get abacusPlayExchangeTitle =>
      'Échanger dix unités contre une dizaine';

  @override
  String get abacusPlayExchangeTask =>
      'Voici 29. Appuie sur +1 pour en ajouter un, et observe ce qui arrive aux unités.';

  @override
  String get abacusPlayExchangeDone =>
      '10 unités échangées contre 1 dizaine, donc 29 + 1 = 30.';

  @override
  String get abacusPlayNoteTenOnes => '10 unités échangées contre 1 dizaine.';

  @override
  String get abacusPlayNoteTenTens =>
      '10 dizaines échangées contre 1 centaine.';

  @override
  String get abacusPlayNoteTenOnesAndTens =>
      '10 unités échangées contre 1 dizaine, et 10 dizaines contre 1 centaine.';

  @override
  String get abacusPlayNoteTenToOnes => '1 dizaine échangée contre 10 unités.';

  @override
  String get abacusPlayNoteHundredToTens =>
      '1 centaine échangée contre 10 dizaines.';

  @override
  String get abacusPlayNoteHundredCascade =>
      '1 centaine échangée contre 10 dizaines, et 1 dizaine contre 10 unités.';

  @override
  String get abacusPlayParentNote =>
      'Pour les adultes : chaque tige porte jusqu\'à neuf boules. Le tableau des nombres montre le même nombre en chiffres, et les deux correspondent toujours. Dix boules sur une tige s\'échangent contre une boule sur la tige de gauche. Demande à ton enfant de dire ce qui a changé. C\'est une représentation concrète de la valeur de position, pas un test.';

  @override
  String get abacusBoardTitle => 'Tableau des nombres';

  @override
  String get abacusBoardZero => '0 : aucune boule comptée pour l\'instant';

  @override
  String get abacusBoardAddOne => 'Ajouter 1';

  @override
  String get abacusBoardSubtractOne => 'Enlever 1';

  @override
  String get abacusBoardAddTen => 'Ajouter 10';

  @override
  String get abacusBoardSubtractTen => 'Enlever 10';

  @override
  String get abacusSpokenZero => '0. Aucune boule n\'est encore comptée.';

  @override
  String abacusPlayRodLabel(String name) {
    return 'Tige : $name';
  }

  @override
  String abacusPlayRodValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boules comptées',
      one: '1 boule comptée',
      zero: 'Aucune boule comptée',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartHundreds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centaines',
      one: '1 centaine',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartTens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dizaines',
      one: '1 dizaine',
    );
    return '$_temp0';
  }

  @override
  String abacusPlayPartOnes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unités',
      one: '1 unité',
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
    return '$value, c\'est $a';
  }

  @override
  String abacusSpokenTwo(int value, String a, String b) {
    return '$value, c\'est $a et $b';
  }

  @override
  String abacusSpokenThree(int value, String a, String b, String c) {
    return '$value, c\'est $a, $b et $c';
  }

  @override
  String feedPandaInstruction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pommes',
      one: '1 pomme',
    );
    return 'Donne au panda $_temp0.';
  }

  @override
  String feedPandaWellDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pommes',
      one: '1 pomme',
    );
    return 'Bravo ! Le panda a mange $_temp0.';
  }

  @override
  String get feedPandaHowManyLeft => 'Combien de pommes reste-t-il ?';

  @override
  String get feedPandaHasEnough => 'Le panda a assez mange. Comptons ensemble.';

  @override
  String get feedPandaReplayInstructionButton => 'Reecouter la consigne';

  @override
  String get feedPandaNewRoundButton => 'Nouvelle partie';

  @override
  String feedPandaFruitSemanticLabel(int position, int total) {
    return 'Pomme $position sur $total. Double-tape pour selectionner.';
  }

  @override
  String get feedPandaSelectedSuffix => 'Selectionnee.';

  @override
  String feedPandaPandaSemanticReady(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Encore $remaining pommes necessaires',
      one: 'Encore 1 pomme necessaire',
    );
    return 'Nourris le panda. $_temp0.';
  }

  @override
  String get feedPandaPandaSemanticFull =>
      'Le panda a assez mange pour cette partie.';

  @override
  String feedPandaAnswerChoiceSemanticLabel(int value) {
    return 'Reponse $value.';
  }

  @override
  String get feedPandaTryAgainMessage => 'Pas tout a fait — essaie encore !';

  @override
  String get feedPandaRoundCompleteMessage => 'Tu as super bien compte !';

  @override
  String feedPandaBasketSemanticLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pommes dans le panier.',
      one: '1 pomme dans le panier.',
      zero: 'Le panier est vide.',
    );
    return '$_temp0';
  }

  @override
  String feedPandaBowlSemanticLabel(int given, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target pommes',
      one: '1 pomme',
    );
    return 'Le panda a $given sur $_temp0.';
  }

  @override
  String get feedPandaDropZoneLabel => 'Donne les pommes au panda ici';

  @override
  String get feedPandaTapPandaHint =>
      'Pomme choisie. Touche maintenant le panda pour la lui donner.';

  @override
  String get labsSpatialCubeWhichFaceOppositeMission =>
      'Regarde le cube, puis decide quelle face est opposee a celle indiquee.';

  @override
  String labsSpatialCubeWhichFaceOppositeQuestion(String faceLabel) {
    return 'Quelle face est opposée à $faceLabel ?';
  }

  @override
  String get labsSpatialCubeWhichFaceOppositeHintButton => 'Indice';

  @override
  String get labsSpatialCubeWhichFaceOppositeHintText =>
      'Les faces opposées ne partagent jamais une arête — avant/arrière, dessus/dessous et gauche/droite sont toujours les trois paires.';

  @override
  String get labsSpatialCubeWhichFaceOppositeCorrect =>
      'Bien vu. Tu as bien tenu compte des relations entre les faces.';

  @override
  String get labsSpatialCubeWhichFaceOppositeIncorrect =>
      'Presque. Regarde quelles faces partagent une arête.';

  @override
  String get labsSpatialCubeWhichFaceOppositeWhereUsed =>
      'Emballer des boites, lire un de a jouer et travailler avec des patrons 3D reposent tous sur le fait de savoir quelles faces d\'un cube sont opposees.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatToDo =>
      'Fais pivoter le cube si tu veux, puis choisis la face que tu penses être opposée à celle indiquée.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatToNotice =>
      'Remarque que les faces opposees ne sont jamais cote a cote, quelle que soit la facon dont tu tournes le cube.';

  @override
  String get labsSpatialCubeWhichFaceOppositeHelpWhatItMeans =>
      'Chaque cube a exactement trois paires de faces opposees — avant/arriere, dessus/dessous, gauche/droite — et faire pivoter le cube ne change jamais quelles faces sont associees.';

  @override
  String labsSpatialCubeWhichFaceOppositeReveal(
      String correctLabel, String askedLabel) {
    return '$correctLabel est oppose a $askedLabel.';
  }

  @override
  String get labsSpatialCubeRotateToMatchMission =>
      'Fais pivoter ton cube jusqu\'a ce qu\'il corresponde a l\'orientation cible affichee.';

  @override
  String get labsSpatialCubeRotateToMatchTargetLabel => 'Orientation cible';

  @override
  String get labsSpatialCubeRotateToMatchYourCubeLabel => 'Ton cube';

  @override
  String get labsSpatialCubeRotateToMatchTestButton => 'Tester ma rotation';

  @override
  String get labsSpatialCubeRotateToMatchCorrect =>
      'Bravo — c\'est une bonne correspondance.';

  @override
  String get labsSpatialCubeRotateToMatchIncorrect =>
      'Pas encore tout a fait. Compare quelle face est devant et laquelle est dessus.';

  @override
  String get labsSpatialCubeRotateToMatchWhereUsed =>
      'Faire correspondre l\'orientation d\'un objet a un schema fait partie de la lecture des dessins techniques et des instructions de montage.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatToDo =>
      'Fais glisser ton cube pour aligner ses faces avec la cible affichée à côté, puis teste ta rotation.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatToNotice =>
      'Remarque que tu n\'as pas besoin d\'une correspondance parfaite au pixel pres — il suffit que les memes faces soient devant et dessus.';

  @override
  String get labsSpatialCubeRotateToMatchHelpWhatItMeans =>
      'Une orientation est entierement decrite par la face qui est devant et celle qui est dessus — ces deux informations fixent tout le reste.';

  @override
  String get labsSpatialCubeHiddenFaceMission =>
      'Regarde les trois faces visibles, puis trouve ce qui se trouve sur celle qui est cachee.';

  @override
  String labsSpatialCubeHiddenFaceQuestion(String direction) {
    return 'Quelle étiquette se trouve sur la face $direction ?';
  }

  @override
  String get labsSpatialCubeHiddenFaceHintButton => 'Indice';

  @override
  String get labsSpatialCubeHiddenFaceHintText =>
      'Trouve d\'abord les faces que tu PEUX voir — la face cachee est l\'une des trois restantes.';

  @override
  String get labsSpatialCubeHiddenFaceCorrect =>
      'Bravo. Tu as correctement prédit la face cachée.';

  @override
  String get labsSpatialCubeHiddenFaceIncorrect =>
      'Bon essai. Fais pivoter le cube pour verifier, puis essaie le suivant.';

  @override
  String get labsSpatialCubeHiddenFaceWhereUsed =>
      'Lire des schemas isometriques et des dessins techniques demande de raisonner sur des faces que l\'on ne voit pas directement.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatToDo =>
      'Regarde les trois faces visibles, puis choisis l\'étiquette que tu penses se trouver sur la face cachée indiquée.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatToNotice =>
      'Remarque que seulement trois faces sont visibles a la fois depuis cet angle — les trois autres sont toujours cachees.';

  @override
  String get labsSpatialCubeHiddenFaceHelpWhatItMeans =>
      'Un cube ne montre jamais que trois faces depuis un point de vue, donc trouver une face cachee demande de raisonner sur tout le cube, pas seulement sur ce qui est visible.';

  @override
  String get labsSpatialCubeNetExplorerMission =>
      'Regarde le patron a plat, predis quelles faces finiront opposees l\'une a l\'autre, puis plie-le pour verifier.';

  @override
  String get labsSpatialCubeNetExplorerPredictPrompt =>
      'Quels deux carrés penses-tu finiront opposés l\'un à l\'autre ?';

  @override
  String get labsSpatialCubeNetExplorerFoldButton => 'Plier';

  @override
  String get labsSpatialCubeNetExplorerUnfoldButton => 'Deplier';

  @override
  String get labsSpatialCubeNetExplorerNextNetButton => 'Patron suivant';

  @override
  String get labsSpatialCubeNetExplorerStepBackButton => 'Précédent';

  @override
  String get labsSpatialCubeNetExplorerStepForwardButton => 'Etape suivante';

  @override
  String get labsSpatialCubeNetExplorerWhereUsed =>
      'La conception d\'emballages et la tolerie commencent toutes deux par un patron a plat qui se plie en une forme 3D finie.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatToDo =>
      'Etudie le patron a plat, puis appuie sur Plier pour voir s\'il se referme en cube.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatToNotice =>
      'Remarque que tous les arrangements de six carres ne se plient pas en cube ferme — certains se chevauchent ou laissent un vide.';

  @override
  String get labsSpatialCubeNetExplorerHelpWhatItMeans =>
      'Un patron est une forme 2D qui se plie le long de ses arêtes en un solide 3D — le même carré peut finir sur des faces très différentes du cube selon la forme du patron.';

  @override
  String get labsAircraftLandingLabTitle => 'Laboratoire d\'atterrissage';

  @override
  String get labsAircraftLandingLabSubtitle =>
      'Pilote l\'angle de descente, la distance et la vitesse qui permettent un atterrissage en toute securite';

  @override
  String get labsAircraftLandingLabIntro =>
      'Ajuste l\'angle de descente et la vitesse, puis appuie sur Tester l\'approche pour voir l\'avion suivre la trajectoire et voir ou il se pose.';

  @override
  String get labsAircraftLandingLabFreePlayCaption =>
      'Essaie : fais glisser les curseurs, puis appuie sur Tester l\'approche.';

  @override
  String get labsAircraftLandingFindTheTimeTitle => 'Trouve le temps';

  @override
  String get labsAircraftLandingFindTheTimeSubtitle =>
      'Calcule combien de temps prend le vol jusqu\'a la piste';

  @override
  String get labsAircraftLandingDescentLineTitle => 'Suis la ligne de descente';

  @override
  String get labsAircraftLandingDescentLineSubtitle =>
      'Fais correspondre ton angle de descente a une ligne de planee cible';

  @override
  String get labsAircraftLandingGlidePathTitle =>
      'Atterris sur le plan de descente';

  @override
  String get labsAircraftLandingGlidePathSubtitle =>
      'Choisis l\'angle et la vitesse pour atterrir en toute securite sur la piste';

  @override
  String get labsAircraftLandingVectorApproachTitle => 'Approche vectorielle';

  @override
  String get labsAircraftLandingVectorApproachSubtitle =>
      'Ajuste la vitesse horizontale et verticale pour correspondre a une approche cible';

  @override
  String labsAircraftLandingDescentAngleLabel(int degrees) {
    return 'Angle de descente : $degrees°';
  }

  @override
  String labsAircraftLandingAirspeedLabel(int metresPerSecond) {
    return 'Vitesse : $metresPerSecond m/s';
  }

  @override
  String get labsAircraftLandingTestApproachButton => 'Tester l\'approche';

  @override
  String labsAircraftLandingFindTheTimeDiagramLabel(
      int distanceM, int speedMps) {
    return 'Un avion a $distanceM metres de la piste, volant a $speedMps metres par seconde.';
  }

  @override
  String labsAircraftLandingFindTheTimeSpeedLabel(int speedMps) {
    return 'Vitesse : $speedMps m/s';
  }

  @override
  String get labsAircraftLandingFindTheTimeQuestion =>
      'Combien de temps faudra-t-il pour atteindre la piste ?';

  @override
  String get labsAircraftLandingFindTheTimeHintButton => 'Indice';

  @override
  String get labsAircraftLandingFindTheTimeHintText =>
      'Temps = distance / vitesse.';

  @override
  String get labsAircraftLandingFindTheTimeMission =>
      'Utilise la distance et la vitesse indiquees pour calculer combien de temps prendra le vol jusqu\'a la piste.';

  @override
  String get labsAircraftLandingFindTheTimeWhereUsed =>
      'Les pilotes et les controleurs aeriens estiment constamment le temps jusqu\'a la piste a partir de la vitesse et de la distance pour sequencer des atterrissages surs.';

  @override
  String get labsAircraftLandingFindTheTimeCorrect =>
      'Correct — tu as trouve le temps jusqu\'a la piste.';

  @override
  String get labsAircraftLandingFindTheTimeIncorrect =>
      'Pas tout a fait. Essaie de diviser la distance par la vitesse.';

  @override
  String labsAircraftLandingFindTheTimeReveal(int seconds) {
    return 'Le temps correct est $seconds secondes.';
  }

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatToDo =>
      'Lis la distance et la vitesse indiquees, puis choisis le temps correspondant parmi les options.';

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatToNotice =>
      'Remarque qu\'une vitesse plus elevee signifie toujours un temps plus court pour la meme distance.';

  @override
  String get labsAircraftLandingFindTheTimeHelpWhatItMeans =>
      'Le temps, la distance et la vitesse sont toujours lies par temps = distance / vitesse — la meme relation utilisee pour n\'importe quel trajet, pas seulement les vols.';

  @override
  String get labsAircraftLandingDescentLineTestButton => 'Tester ma ligne';

  @override
  String get labsAircraftLandingDescentLineMission =>
      'Ajuste ton angle de descente jusqu\'à ce que ta ligne corresponde à la ligne cible en pointillés.';

  @override
  String get labsAircraftLandingDescentLineWhereUsed =>
      'Faire correspondre une pente requise se produit chaque fois qu\'un chemin, une rampe ou un tuyau doit suivre une inclinaison fixe.';

  @override
  String get labsAircraftLandingDescentLineCorrect =>
      'Bravo — ta ligne correspond au plan de descente cible.';

  @override
  String get labsAircraftLandingDescentLineIncorrect =>
      'Pas encore. Compare à quel point ta ligne est raide par rapport à la ligne cible en pointillés.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatToDo =>
      'Déplace le curseur d\'angle de descente jusqu\'à ce que ta ligne pleine se superpose à la ligne cible en pointillés, puis teste-la.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatToNotice =>
      'Remarque qu\'un angle plus raide fait descendre la ligne plus vite — une pente negative plus grande.';

  @override
  String get labsAircraftLandingDescentLineHelpWhatItMeans =>
      'L\'angle de descente est la pente de la ligne : variation d\'altitude divisée par la distance parcourue, écrite y = mx + c avec un m négatif.';

  @override
  String get labsAircraftLandingGlidePathSafe =>
      'Atterrissage en douceur — pile sur la piste.';

  @override
  String get labsAircraftLandingGlidePathTooSteep =>
      'Trop raide — l\'avion a touche le sol avant la piste.';

  @override
  String get labsAircraftLandingGlidePathTooShallow =>
      'Trop plat — l\'avion était encore en vol après la piste.';

  @override
  String get labsAircraftLandingGlidePathMission =>
      'Choisis un angle et une vitesse, puis teste ton approche pour atterrir en toute sécurité sur la piste.';

  @override
  String get labsAircraftLandingGlidePathWhereUsed =>
      'Chaque atterrissage réel équilibre un angle de descente sur avec la vitesse et la distance pour toucher le sol exactement au bon endroit.';

  @override
  String labsAircraftLandingGlidePathTouchdownError(int metres) {
    return '$metres metres du seuil de piste.';
  }

  @override
  String get labsAircraftLandingGlidePathHelpWhatToDo =>
      'Ajuste l\'angle et la vitesse, puis appuie sur Tester l\'approche pour voir ou l\'avion touche vraiment le sol.';

  @override
  String get labsAircraftLandingGlidePathHelpWhatToNotice =>
      'Remarque comment le point de toucher des roues se deplace quand tu changes l\'angle, meme si la vitesse reste la meme.';

  @override
  String get labsAircraftLandingGlidePathHelpWhatItMeans =>
      'tan(angle) = altitude / distance — c\'est exactement ce rapport qui fait qu\'une descente atterrit précisément sur la piste plutôt que trop court ou trop long.';

  @override
  String labsAircraftLandingVectorHorizontalLabel(int metresPerSecond) {
    return 'Vitesse horizontale : $metresPerSecond m/s';
  }

  @override
  String labsAircraftLandingVectorVerticalLabel(int metresPerSecond) {
    return 'Vitesse verticale : $metresPerSecond m/s';
  }

  @override
  String labsAircraftLandingVectorResultantLabel(int metresPerSecond) {
    return 'Vitesse combinée (résultante) : $metresPerSecond m/s';
  }

  @override
  String get labsAircraftLandingVectorApproachMission =>
      'Ajuste les composantes de vitesse horizontale et verticale pour correspondre a l\'approche cible.';

  @override
  String get labsAircraftLandingVectorApproachWhereUsed =>
      'Combiner une vitesse horizontale et verticale en un seul vecteur résultant est exactement la façon dont une trajectoire de vol réelle, ou tout mouvement 2D, est décrite mathématiquement.';

  @override
  String get labsAircraftLandingVectorApproachCorrect =>
      'Correct — tes composantes correspondent a l\'approche cible.';

  @override
  String get labsAircraftLandingVectorApproachIncorrect =>
      'Pas encore. Compare tes vitesses horizontale et verticale a la cible.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatToDo =>
      'Ajuste les curseurs de vitesse horizontale et verticale, puis teste ton approche.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatToNotice =>
      'Remarque comment la vitesse resultante et la trajectoire de descente changent toutes deux quand tu ajustes l\'une ou l\'autre composante.';

  @override
  String get labsAircraftLandingVectorApproachHelpWhatItMeans =>
      'Toute vitesse peut être décomposée en une composante horizontale et une composante verticale, puis recombinée avec le théorème de Pythagore pour trouver la vitesse résultante.';

  @override
  String get labsTryAgainButton => 'Réessayer';

  @override
  String get labsHelpButton => 'Aide';

  @override
  String get labsNarrationReplayButton => 'Rejouer';

  @override
  String get labsNarrationSectionLabel => 'NARRATION DU CAPITAINE MATH';

  @override
  String get labsNarrationOnOffLabel => 'Narration';

  @override
  String get labsNarrationTextOnlyLabel => 'Texte seul (pas de voix)';

  @override
  String get labsNarrationSpeedLabel => 'Vitesse';

  @override
  String get labsNarrationSpeedSlower => 'Plus lent';

  @override
  String get labsNarrationSpeedNormal => 'Normal';

  @override
  String get labsNarrationSpeedFaster => 'Plus rapide';

  @override
  String get labsHelpTitle => 'Aide';

  @override
  String get labsHelpWhatToDo => 'Quoi faire';

  @override
  String get labsHelpWhatToNotice => 'Quoi observer';

  @override
  String get labsHelpWhatItMeans => 'Ce que signifient les maths';

  @override
  String get labsHelpWhereUsed => 'Ou c\'est utilise';

  @override
  String get labsFirstUseTitle => 'Avant de commencer';

  @override
  String get labsFirstUseGotItButton => 'Compris';

  @override
  String get labsGuidanceLevelLabel => 'Niveau de guidage';

  @override
  String get labsGuidanceExplorer => 'Explorateur';

  @override
  String get labsGuidanceBuilder => 'Batisseur';

  @override
  String get labsGuidanceNavigator => 'Navigateur';

  @override
  String get labsDirectionAway => 'Loin de toi';

  @override
  String get labsDirectionRight => 'A droite';

  @override
  String get labsDirectionToward => 'Vers toi';

  @override
  String get labsDirectionLeft => 'A gauche';

  @override
  String get labsFlightPathLabMission =>
      'Dirige l\'avion vers la cible jaune, puis appuie sur Vol test pour voir ou il atterrit.';

  @override
  String labsFlightPathLabHeadingLabel(String direction, int degrees) {
    return 'Direction : $direction  •  Cap : $degrees°';
  }

  @override
  String labsFlightPathLabHeadingNavigatorLabel(String bearing) {
    return 'Cap : $bearing';
  }

  @override
  String get labsFlightPathLabHeadingHelper =>
      'Tourne ceci pour choisir la direction de l\'avion';

  @override
  String get labsFlightPathLabSpeedHelper =>
      'Choisis la distance que l\'avion doit parcourir';

  @override
  String labsFlightPathLabTargetExplanation(int distance, String bearing) {
    return 'Le repère jaune est ta cible. Il est à $distance km, sur un relèvement de $bearing.';
  }

  @override
  String get labsFlightPathLabPredictionPrompt =>
      'Avant de tester : vas-tu atterrir trop court, sur la cible, ou trop loin ?';

  @override
  String get labsFlightPathLabPredictShort => 'Trop court';

  @override
  String get labsFlightPathLabPredictOnTarget => 'Sur la cible';

  @override
  String get labsFlightPathLabPredictOver => 'Trop loin';

  @override
  String get labsFlightPathLabHelpWhatToDo =>
      'Regle le cap et la vitesse, fais une prediction si demande, puis appuie sur Vol test.';

  @override
  String get labsFlightPathLabHelpWhatToNotice =>
      'Observe a quelle distance de la cible l\'avion atterrit, et dans quel sens ajuster.';

  @override
  String get labsFlightPathLabHelpWhatItMeans =>
      'Un cap et une vitesse constants, maintenus pendant un temps fixe, menent toujours a un seul point d\'atterrissage — c\'est la vitesse, la distance et le temps combines a une direction.';

  @override
  String get labsFlightPathLabFirstUseStep1 =>
      'Dirige l\'avion vers la cible jaune.';

  @override
  String get labsFlightPathLabFirstUseStep2 =>
      'Choisis la distance que l\'avion doit parcourir.';

  @override
  String get labsFlightPathLabFirstUseStep3 =>
      'Appuie sur Vol test pour voir ou il atterrit.';

  @override
  String get labsDataDetectiveMission =>
      'Predis ce qui arrive a la moyenne et a la mediane, puis retire la valeur inhabituelle pour verifier.';

  @override
  String labsDataDetectiveOutlierExplanation(int outlier) {
    return 'Une valeur, $outlier, se distingue des autres — elle est bien plus haute ou plus basse que le reste. On appelle ca une valeur aberrante.';
  }

  @override
  String labsDataDetectiveBeforeAfter(String meanBefore, String meanAfter,
      String medianBefore, String medianAfter) {
    return 'Moyenne : $meanBefore → $meanAfter. Mediane : $medianBefore → $medianAfter.';
  }

  @override
  String get labsDataDetectiveHelpWhatToDo =>
      'Regarde les valeurs, predis si la moyenne ou la mediane changera le plus, puis retire la valeur aberrante pour reveler la reponse.';

  @override
  String get labsDataDetectiveHelpWhatToNotice =>
      'Observe a quel point la moyenne bouge par rapport a la mediane une fois la valeur aberrante retiree.';

  @override
  String get labsDataDetectiveHelpWhatItMeans =>
      'La moyenne utilise chaque valeur, donc une valeur extrême peut beaucoup la déplacer. La médiane ne dépend que de la position centrale, donc elle bouge à peine.';

  @override
  String get labsDataDetectiveFirstUseStep1 =>
      'Regarde la liste des valeurs — l\'une d\'elles se distingue.';

  @override
  String get labsDataDetectiveFirstUseStep2 =>
      'Predis ce qui changera le plus : la moyenne ou la mediane.';

  @override
  String get labsDataDetectiveFirstUseStep3 =>
      'Retire la valeur aberrante et revele la reponse.';

  @override
  String get labsAlgebraBalanceMission =>
      'Garde les deux plateaux en équilibre jusqu\'à ce que x soit seul.';

  @override
  String labsAlgebraBalanceStep1RemoveButton(int value) {
    return 'Retire $value des deux côtés';
  }

  @override
  String labsAlgebraBalanceStep1AddButton(int value) {
    return 'Ajoute $value aux deux côtés';
  }

  @override
  String labsAlgebraBalanceStep2DivideButton(int value) {
    return 'Divise les deux côtés par $value';
  }

  @override
  String get labsAlgebraBalanceHelpWhatToDo =>
      'Retire d\'abord le terme constant, puis divise pour isoler x.';

  @override
  String get labsAlgebraBalanceHelpWhatToNotice =>
      'Observe que les deux plateaux changent toujours ensemble, de la meme quantite — l\'equation reste toujours vraie.';

  @override
  String get labsAlgebraBalanceHelpWhatItMeans =>
      'Appliquer la même opération aux deux côtés d\'une équation la garde en équilibre, ce qui permet de la simplifier en toute sécurité jusqu\'à x seul.';

  @override
  String get labsAlgebraBalanceFirstUseStep1 =>
      'Regarde l\'equation et la balance en dessous.';

  @override
  String get labsAlgebraBalanceFirstUseStep2 =>
      'Utilise les boutons pour simplifier les deux côtés ensemble.';

  @override
  String get labsAlgebraBalanceFirstUseStep3 =>
      'Continue jusqu\'a ce que x soit seul.';

  @override
  String labsFractionBuilderMission(int numerator, int denominator) {
    return 'Remplis $numerator parts sur $denominator parts egales.';
  }

  @override
  String get labsFractionBuilderTapGuidance =>
      'Touche un segment pour le remplir, ou touche a nouveau pour le vider.';

  @override
  String labsFractionBuilderSymbolicResult(int numerator, int denominator) {
    return '$numerator/$denominator — $numerator part(s) égale(s) remplie(s) sur $denominator.';
  }

  @override
  String get labsFractionBuilderHelpWhatToDo =>
      'Touche des segments jusqu\'a ce que le nombre rempli corresponde a la fraction, puis appuie sur Verifier.';

  @override
  String get labsFractionBuilderHelpWhatToNotice =>
      'Observe que le dénominateur est le nombre total de parts égales, et le numérateur combien sont remplies.';

  @override
  String get labsFractionBuilderHelpWhatItMeans =>
      'Une fraction compte des parts egales d\'un tout — la meme idee qu\'il s\'agisse d\'une barre, d\'une pizza ou d\'une tasse a mesurer.';

  @override
  String get labsFractionBuilderFirstUseStep1 =>
      'Regarde combien de parts remplir.';

  @override
  String get labsFractionBuilderFirstUseStep2 =>
      'Touche les segments pour les remplir.';

  @override
  String get labsFractionBuilderFirstUseStep3 =>
      'Appuie sur Verifier pour voir si tu as trouve la fraction.';

  @override
  String labsNumberLineExplorerMission(String target) {
    return 'Deplace le point sur $target.';
  }

  @override
  String labsNumberLineExplorerStartInstruction(String min) {
    return 'Pars de $min et deplace le point vers la cible.';
  }

  @override
  String labsNumberLineExplorerMoveRight(String distance) {
    return 'Deplace-toi de $distance de plus vers la droite';
  }

  @override
  String labsNumberLineExplorerMoveLeft(String distance) {
    return 'Deplace-toi de $distance de plus vers la gauche';
  }

  @override
  String get labsNumberLineExplorerIncreaseButton => 'Vers la droite';

  @override
  String get labsNumberLineExplorerDecreaseButton => 'Vers la gauche';

  @override
  String get labsNumberLineExplorerHelpWhatToDo =>
      'Fais glisser le point, ou utilise les boutons flèches, pour atteindre la valeur cible, puis appuie sur Vérifier.';

  @override
  String get labsNumberLineExplorerHelpWhatToNotice =>
      'Observe comment la position du point correspond a sa valeur — plus a droite est un nombre plus grand, plus a gauche plus petit.';

  @override
  String get labsNumberLineExplorerHelpWhatItMeans =>
      'Une droite numérique montre chaque nombre dans l\'ordre, dans les deux directions depuis zéro, y compris les nombres négatifs et les décimales.';

  @override
  String get labsNumberLineExplorerFirstUseStep1 =>
      'Regarde où le point commence.';

  @override
  String get labsNumberLineExplorerFirstUseStep2 =>
      'Fais glisser le point, ou utilise les boutons flèches, vers la cible.';

  @override
  String get labsNumberLineExplorerFirstUseStep3 =>
      'Appuie sur Verifier pour voir si tu l\'as atteinte.';

  @override
  String labsMissionOf(int current, int total) {
    return 'Mission $current sur $total';
  }

  @override
  String get labsDirectionUp => 'Haut';

  @override
  String get labsDirectionUpRight => 'Haut-droite';

  @override
  String get labsDirectionDownRight => 'Bas-droite';

  @override
  String get labsDirectionDown => 'Bas';

  @override
  String get labsDirectionDownLeft => 'Bas-gauche';

  @override
  String get labsDirectionUpLeft => 'Haut-gauche';

  @override
  String get labsCompassNorth => 'Nord';

  @override
  String get labsCompassNortheast => 'Nord-est';

  @override
  String get labsCompassEast => 'Est';

  @override
  String get labsCompassSoutheast => 'Sud-est';

  @override
  String get labsCompassSouth => 'Sud';

  @override
  String get labsCompassSouthwest => 'Sud-ouest';

  @override
  String get labsCompassWest => 'Ouest';

  @override
  String get labsCompassNorthwest => 'Nord-ouest';

  @override
  String labsFlightPathLabHeadingExplorerLabel(String direction, int degrees) {
    return 'Direction : $direction ($degrees°)';
  }

  @override
  String labsFlightPathLabHeadingCompassLabel(String compass, String bearing) {
    return '$compass • Cap : $bearing';
  }

  @override
  String get labsFlightPathLabTapTargetHint =>
      'Astuce : touche la cible pour viser automatiquement';

  @override
  String get labsFlightPathLabDragCue =>
      'Fais glisser l\'avion pour le tourner';

  @override
  String get labsFlightPathLabNarrationIntroExplorer =>
      'Vise la cible jaune avec l\'avion, puis appuie sur Tester le vol pour voir où il atterrit.';

  @override
  String get labsFlightPathLabNarrationIntroBuilder =>
      'Choisis un cap et une vitesse, prédis où tu vas atterrir, puis teste ta prédiction.';

  @override
  String get labsFlightPathLabNarrationIntroNavigator =>
      'Choisis un cap et une vitesse ; le déplacement obtenu combine le cap et la vitesse fois le temps en un seul vecteur.';

  @override
  String get labsFlightPathLabNarrationResultNearMissExplorer =>
      'Tout près ! Essaie une vitesse ou une direction légèrement différente et teste à nouveau.';

  @override
  String get labsFlightPathLabNarrationResultNearMissBuilder =>
      'Tu as atterri près de la cible. Vérifie si tu es un peu en avance ou en retard, et ajuste légèrement la vitesse ou le cap.';

  @override
  String get labsFlightPathLabNarrationResultNearMissNavigator =>
      'Le déplacement résultant est proche du vecteur cible mais pas exact — affine le cap et/ou la vitesse et teste à nouveau.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarExplorer =>
      'Bonne direction ! Mais l\'avion a volé trop loin. Essaie une vitesse plus lente.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarBuilder =>
      'Le cap est bon, mais tu as parcouru plus loin que la distance cible. Garde la direction et réduis la vitesse.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooFarNavigator =>
      'Le cap correspond au vecteur cible ; la norme (vitesse × temps) le dépasse — réduis la vitesse pour raccourcir le déplacement.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortExplorer =>
      'Bonne direction ! Mais l\'avion n\'a pas assez volé. Essaie une vitesse plus rapide.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortBuilder =>
      'Le cap est bon, mais tu n\'as pas parcouru assez de distance. Garde la direction et augmente la vitesse.';

  @override
  String get labsFlightPathLabNarrationResultCorrectHeadingTooShortNavigator =>
      'Le cap correspond au vecteur cible ; la norme est insuffisante — augmente la vitesse pour allonger le déplacement.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceExplorer =>
      'La distance est bonne, mais l\'avion pointe dans la mauvaise direction. Tourne-le vers la cible jaune.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceBuilder =>
      'Tu as parcouru la bonne distance, mais dans la mauvaise direction. Ajuste le cap vers le relèvement cible et garde la vitesse.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingCorrectDistanceNavigator =>
      'La norme est correcte mais le relèvement est décalé — tourne le cap vers le relèvement cible sans changer la vitesse.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceExplorer =>
      'L\'avion pointe dans la mauvaise direction et a parcouru la mauvaise distance. Vise la cible, puis choisis une vitesse.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceBuilder =>
      'La direction et la distance doivent toutes deux être ajustées. Revise vers le relèvement cible, puis choisis une vitesse pour la bonne distance.';

  @override
  String get labsFlightPathLabNarrationResultWrongHeadingAndDistanceNavigator =>
      'Le relèvement et la norme sont tous deux décalés par rapport au vecteur cible — corrige d\'abord le cap, puis ajuste la vitesse pour la distance requise.';

  @override
  String get labsFlightPathLabNarrationCompletionExplorer =>
      'Excellent ! Tu as orienté l\'avion et choisi la bonne vitesse pour atterrir exactement sur la cible.';

  @override
  String get labsFlightPathLabNarrationCompletionBuilder =>
      'Excellent ! Faire correspondre cap et vitesse à une cible, c\'est exactement ainsi que sont établis les vrais plans de vol.';

  @override
  String get labsFlightPathLabNarrationCompletionNavigator =>
      'Correspondance exacte : le vecteur déplacement (relèvement et norme) est égal au vecteur cible — c\'est ainsi que fonctionnent la planification de vol et la navigation en pratique.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedExplorer =>
      'C\'est le même essai que la dernière fois. Change la direction ou la vitesse avant de tester à nouveau.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedBuilder =>
      'Tu as testé exactement le même cap et la même vitesse. Essaie de changer l\'un des deux avant le prochain test.';

  @override
  String get labsFlightPathLabNarrationHintRepeatedNavigator =>
      'Le cap et la vitesse sont inchangés par rapport à l\'essai précédent — fais varier au moins une variable pour obtenir de nouvelles informations.';

  @override
  String get labsFlightPathLabNarrationHintInactivityExplorer =>
      'Toujours là ? Fais glisser l\'avion ou déplace le curseur de vitesse.';

  @override
  String get labsFlightPathLabNarrationHintInactivityBuilder =>
      'Prends ton temps — fais glisser l\'avion pour le viser, ou ajuste la vitesse, quand tu es prêt.';

  @override
  String get labsFlightPathLabNarrationHintInactivityNavigator =>
      'Aucune saisie récente — ajuste le cap ou la vitesse pour continuer.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongExplorer =>
      'Pas tout à fait — regarde si tu dois aller à gauche ou à droite, puis réessaie.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongBuilder =>
      'Compare ta valeur à la cible : déplace-toi vers elle de la différence, puis revérifie.';

  @override
  String get labsNumberLineExplorerNarrationResultWrongNavigator =>
      'La valeur diffère de la cible de plus d\'un pas — ajuste de l\'incrément requis et reteste.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseExplorer =>
      'Tout près ! Plus qu\'un petit pas — essaie encore une fois.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseBuilder =>
      'Tu es à un pas de la cible. Ajuste d\'un seul incrément et revérifie.';

  @override
  String get labsNumberLineExplorerNarrationResultCloseNavigator =>
      'La valeur est à moins d\'un incrément de la cible — un seul ajustement devrait suffire.';

  @override
  String get labsNumberLineExplorerNarrationCompletionExplorer =>
      'Exactement juste ! Tu as trouvé la position exacte de la cible sur la ligne.';

  @override
  String get labsNumberLineExplorerNarrationCompletionBuilder =>
      'Exactement juste ! Faire correspondre une valeur à sa position, c\'est ce que représente une droite numérique.';

  @override
  String get labsNumberLineExplorerNarrationCompletionNavigator =>
      'Correspondance exacte : la position de la valeur sur la ligne correspond précisément à sa valeur numérique, signe et amplitude compris.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedExplorer =>
      'C\'est le même endroit que la dernière fois — déplace-le avant de revérifier.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedBuilder =>
      'Tu as revérifié la même valeur. Déplace-la d\'au moins un pas avant la prochaine vérification.';

  @override
  String get labsNumberLineExplorerNarrationHintRepeatedNavigator =>
      'La valeur est inchangée depuis la dernière vérification — ajuste-la avant de retester.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityExplorer =>
      'Toujours là ? Fais glisser le repère ou utilise les boutons +/-.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityBuilder =>
      'Prends ton temps — fais glisser le repère ou utilise les boutons +/- quand tu es prêt.';

  @override
  String get labsNumberLineExplorerNarrationHintInactivityNavigator =>
      'Aucune saisie récente — ajuste la valeur pour continuer.';

  @override
  String get labsFractionBuilderNarrationResultWrongExplorer =>
      'Pas le bon nombre de parts — compte les segments remplis et compare à la cible.';

  @override
  String get labsFractionBuilderNarrationResultWrongBuilder =>
      'Compare les segments remplis au numérateur, puis ajoute ou retire-en un pour correspondre.';

  @override
  String get labsFractionBuilderNarrationResultWrongNavigator =>
      'Le nombre de segments remplis doit être exactement égal au numérateur — ajuste de la différence.';

  @override
  String get labsFractionBuilderNarrationCompletionExplorer =>
      'C\'est ça ! Tu as rempli exactement le bon nombre de parts.';

  @override
  String get labsFractionBuilderNarrationCompletionBuilder =>
      'C\'est ça ! Compter les parts remplies par rapport à un numérateur, c\'est exactement ce que représente une fraction.';

  @override
  String get labsFractionBuilderNarrationCompletionNavigator =>
      'Correspondance exacte : les segments remplis égalent le numérateur sur le dénominateur affiché, conforme au rapport définissant la fraction.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedExplorer =>
      'Même nombre que la dernière fois — change-le avant de revérifier.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedBuilder =>
      'Tu as revérifié le même nombre de segments remplis. Change-le avant la prochaine vérification.';

  @override
  String get labsFractionBuilderNarrationHintRepeatedNavigator =>
      'Le nombre rempli est inchangé depuis la dernière vérification — ajuste-le avant de retester.';

  @override
  String get labsFractionBuilderNarrationHintInactivityExplorer =>
      'Toujours là ? Touche un segment pour le remplir ou le vider.';

  @override
  String get labsFractionBuilderNarrationHintInactivityBuilder =>
      'Prends ton temps — touche les segments pour ajuster le nombre quand tu es prêt.';

  @override
  String get labsFractionBuilderNarrationHintInactivityNavigator =>
      'Aucune saisie récente — touche un segment pour continuer.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepExplorer =>
      'Retire d\'abord le nombre, puis divise pour trouver x.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepBuilder =>
      'Retire d\'abord la constante des deux côtés, puis divise les deux côtés par le coefficient de x.';

  @override
  String get labsAlgebraBalanceNarrationHintNextStepNavigator =>
      'Applique d\'abord l\'opération additive inverse, puis l\'opération multiplicative inverse, pour isoler x.';

  @override
  String get labsAlgebraBalanceNarrationCompletionExplorer =>
      'Résolu ! Tu as trouvé la valeur de x.';

  @override
  String get labsAlgebraBalanceNarrationCompletionBuilder =>
      'Résolu ! Toute équation de cette forme se résout en retirant la constante, puis en divisant.';

  @override
  String get labsAlgebraBalanceNarrationCompletionNavigator =>
      'Résolu : x est isolé par des opérations inverses appliquées aux deux côtés, préservant l\'égalité tout du long.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityExplorer =>
      'Toujours là ? Essaie le premier bouton pour retirer le nombre.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityBuilder =>
      'Prends ton temps — retire la constante, puis divise, quand tu es prêt.';

  @override
  String get labsAlgebraBalanceNarrationHintInactivityNavigator =>
      'Aucune saisie récente — applique la prochaine opération inverse pour continuer.';

  @override
  String get labsDataDetectiveNarrationResultWrongExplorer =>
      'Pas tout à fait — regarde de combien chaque moyenne a changé, puis choisis à nouveau.';

  @override
  String get labsDataDetectiveNarrationResultWrongBuilder =>
      'Compare de combien la moyenne et la médiane ont chacune changé, puis prédis à nouveau selon celle qui a le plus varié.';

  @override
  String get labsDataDetectiveNarrationResultWrongNavigator =>
      'Réexamine les variations calculées : prédis à nouveau selon la statistique dont l\'amplitude de changement est la plus grande.';

  @override
  String get labsDataDetectiveNarrationCompletionExplorer =>
      'Correct ! Tu as repéré quelle moyenne la valeur aberrante affecte le plus.';

  @override
  String get labsDataDetectiveNarrationCompletionBuilder =>
      'Correct ! Identifier quelle statistique une valeur aberrante déforme le plus est exactement l\'idée clé de ce labo.';

  @override
  String get labsDataDetectiveNarrationCompletionNavigator =>
      'Correct : la statistique avec la plus grande variation est plus sensible à la valeur aberrante, cohérent avec la sensibilité de la moyenne aux valeurs extrêmes par rapport à la médiane.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedExplorer =>
      'Même choix que la dernière fois — essaie l\'autre.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedBuilder =>
      'Tu as prédit la même statistique à nouveau. Envisage l\'autre option.';

  @override
  String get labsDataDetectiveNarrationHintRepeatedNavigator =>
      'La même prédiction a été répétée — reconsidère-la à l\'aide des variations calculées.';

  @override
  String get labsDataDetectiveNarrationHintInactivityExplorer =>
      'Toujours là ? Choisis Moyenne ou Médiane, puis touche Révéler.';

  @override
  String get labsDataDetectiveNarrationHintInactivityBuilder =>
      'Prends ton temps — choisis une prédiction et touche Révéler quand tu es prêt.';

  @override
  String get labsDataDetectiveNarrationHintInactivityNavigator =>
      'Aucune saisie récente — choisis une prédiction pour continuer.';

  @override
  String get labsFractionBuilderNarrationIntro =>
      'Touche les segments pour remplir la fraction, puis vérifie ta réponse.';

  @override
  String get labsNumberLineExplorerNarrationIntro =>
      'Déplace le repère vers la valeur cible, puis vérifie ta réponse.';

  @override
  String get labsAlgebraBalanceNarrationIntro =>
      'Utilise les opérations de la balance pour isoler x, étape par étape.';

  @override
  String get labsDataDetectiveNarrationIntro =>
      'Prédis quelle moyenne la valeur aberrante affecte le plus, puis révèle la réponse.';

  @override
  String get allieLabel => 'Allie';

  @override
  String get familyMathsEntryTitle => 'Maths en famille';

  @override
  String get familyMathsWelcomeTitle => 'Bienvenue';

  @override
  String get familyMathsWelcomeBody =>
      'Aider ton enfant en maths ne demande pas un savoir parfait. De petites conversations. Des jeux simples. De la curiosité. De la régularité. On s\'occupe du reste.';

  @override
  String get familyMathsAllieIntro =>
      'Tu n\'as pas besoin de te souvenir de chaque méthode scolaire. Choisis un thème. Je te proposerai une activité de cinq minutes qui aide ton enfant à penser mathématiquement.';

  @override
  String get familyMathsPhilosophyTagline =>
      'Les parents n\'ont pas besoin de devenir enseignants.';

  @override
  String get familyMathsStartActivityButton =>
      'Démarrer une activité en famille';

  @override
  String get familyMathsBrowseTopicsButton => 'Parcourir les thèmes';

  @override
  String get familyMathsLibraryTitle => 'Activités en famille';

  @override
  String get familyMathsEmptyCategory =>
      'Pas encore d\'activités pour ce thème. D\'autres arrivent bientôt.';

  @override
  String familyActivityAgeRange(int min, int max) {
    return '$min-$max ans';
  }

  @override
  String familyActivityTimeRange(int min, int max) {
    return '$min-$max min';
  }

  @override
  String get familyActivityMaterialsLabel => 'Matériel nécessaire';

  @override
  String get familyActivityWhatYourChildLearnsLabel =>
      'Ce que ton enfant apprend';

  @override
  String get familyActivityLetsExploreLabel => 'Explorons ensemble';

  @override
  String get familyActivityQuestionsToAskLabel => 'Questions à poser';

  @override
  String get familyActivityMisconceptionsLabel => 'Erreurs fréquentes';

  @override
  String get familyActivityTryTomorrowLabel => 'À essayer demain';

  @override
  String get familyActivityStudioConnectionLabel => 'Lien avec Studio';

  @override
  String get familyMathsCategoryNumberSense => 'Sens du nombre';

  @override
  String get familyMathsCategoryAddition => 'Addition';

  @override
  String get familyMathsCategorySubtraction => 'Soustraction';

  @override
  String get familyMathsCategoryMultiplication => 'Multiplication';

  @override
  String get familyMathsCategoryDivision => 'Division';

  @override
  String get familyMathsCategoryFractions => 'Fractions';

  @override
  String get familyMathsCategoryDecimals => 'Nombres décimaux';

  @override
  String get familyMathsCategoryRatio => 'Proportion';

  @override
  String get familyMathsCategoryPercentages => 'Pourcentages';

  @override
  String get familyMathsCategoryGeometry => 'Géométrie';

  @override
  String get familyMathsCategoryMeasurement => 'Mesures';

  @override
  String get familyMathsCategoryAlgebra => 'Algèbre';

  @override
  String get familyMathsCategoryPatterns => 'Suites';

  @override
  String get familyMathsCategoryLogic => 'Logique';

  @override
  String get familyMathsCategorySpatialReasoning => 'Raisonnement spatial';

  @override
  String get familyMathsReassurance1 =>
      'Tu n\'as pas besoin de connaître la réponse tout de suite.';

  @override
  String get familyMathsReassurance2 =>
      'Demande à ton enfant d\'expliquer ce qu\'il remarque.';

  @override
  String get familyMathsReassurance3 =>
      'Une mauvaise réponse peut lancer une conversation utile.';

  @override
  String get familyMathsReassurance4 => 'Cinq minutes concentrées suffisent.';

  @override
  String get familyMathsReassurance5 => 'Laisse ton enfant choisir les objets.';

  @override
  String get familyMathsReassurance6 =>
      'Essayez une autre représentation si la première n\'aide pas.';

  @override
  String get onboardingFamilyRoleDetailTitle => 'Parle-nous de ta famille';

  @override
  String get onboardingFamilyRoleDetailSub =>
      'Quelques questions rapides pour t\'aider au mieux.';

  @override
  String get onboardingFamilyLearnerNamesLabel =>
      'Prénom(s) de l\'apprenant ou des apprenants';

  @override
  String get onboardingFamilyLearnerNamesSub =>
      'Ajoute au moins un prénom – tu pourras en ajouter d\'autres plus tard.';

  @override
  String get onboardingFamilyAddAnotherLearner => 'Ajouter un autre apprenant';

  @override
  String get onboardingFamilyLearnerContextTitle => 'Où en est ton enfant ?';

  @override
  String get onboardingFamilyLearnerContextSub =>
      'Cela nous aide à proposer les bonnes activités et les bons thèmes.';

  @override
  String get onboardingFamilyGoalTitle => 'Qu\'est-ce qui t\'amène ici ?';

  @override
  String get onboardingFamilyGoalSub =>
      'Choisis ce qui compte le plus pour l\'instant – tu pourras le modifier plus tard.';

  @override
  String get onboardingFamilyGoalHomework => 'Aider aux devoirs';

  @override
  String get onboardingFamilyGoalUnderstandMethods =>
      'Comprendre les méthodes actuelles';

  @override
  String get onboardingFamilyGoalBuildConfidence => 'Prendre confiance';

  @override
  String get onboardingFamilyGoalPractiseTogether => 'S\'entraîner ensemble';

  @override
  String get onboardingFamilyGoalPrepareExam => 'Préparer un examen';

  @override
  String get onboardingFamilyGoalMonitorProgress => 'Suivre les progrès';

  @override
  String get onboardingFamilyGoalSupportStruggling =>
      'Soutenir un apprenant qui trouve les maths difficiles';

  @override
  String get onboardingFamilyActivityLengthLabel =>
      'Durée d\'activité préférée';

  @override
  String get onboardingFamilyActivityLengthShort => 'env. 10 minutes';

  @override
  String get onboardingFamilyActivityLengthMedium => 'env. 20 minutes';

  @override
  String get onboardingFamilyActivityLengthLong => 'env. 30 minutes';

  @override
  String get onboardingFamilyPreferencesTitle => 'Presque terminé';

  @override
  String get onboardingFamilyPreferencesSub =>
      'Quelques options facultatives, et c\'est parti.';

  @override
  String get onboardingFamilyAllieIntro =>
      'Tu n\'as pas besoin de tout expliquer tout de suite.';

  @override
  String get onboardingFamilyNotificationsLabel => 'Rappels discrets';

  @override
  String get onboardingFamilyNotificationsSub =>
      'Facultatif – des rappels occasionnels pour votre activité en famille.';

  @override
  String get onboardingFamilyPinLabel =>
      'Définir un code PIN parental (facultatif)';

  @override
  String get onboardingFamilyPinSub =>
      'Protège Maths en famille et le contenu pour les parents sur un appareil partagé. Tu peux aussi le définir plus tard dans les réglages.';

  @override
  String get onboardingFamilyFinishButton => 'Aller à Family Studio';

  @override
  String get recallTopicNumber => 'Nombres';

  @override
  String get recallTopicRatioAndProportion => 'Rapports et proportionnalité';

  @override
  String get recallTopicAlgebra => 'Algèbre';

  @override
  String get recallTopicGeometryAndMeasures => 'Géométrie et mesures';

  @override
  String get recallTopicStatistics => 'Statistiques';

  @override
  String get recallTopicProbability => 'Probabilités';

  @override
  String get familyStudioHubTitle => 'Family Studio';

  @override
  String get familyStudioHubOpeningPromise =>
      'Les parents n\'ont pas besoin de devenir enseignants.';

  @override
  String get familyStudioHubSupportingCopy =>
      'Choisis un thème, une activité courte ou un objectif de devoirs. Math Intelligence t\'aide à commencer.';

  @override
  String get familyStudioHubAllieMessage =>
      'Demande d\'abord à ton enfant ce qu\'il remarque.';

  @override
  String get familyStudioProfileEntrySubtitle =>
      'Activités, aide aux devoirs et progrès pour ta famille.';

  @override
  String get familyStudioPrimaryActionStartActivity =>
      'Commencer une activité en famille';

  @override
  String get familyStudioPrimaryActionHomework => 'Aider aux devoirs';

  @override
  String get familyStudioPrimaryActionLearning =>
      'Voir ce que mon enfant apprend';

  @override
  String get familyStudioPrimaryActionGuides =>
      'Parcourir les guides pour parents';

  @override
  String get familyStudioSectionTodaysActivityTitle =>
      'Activité en famille du jour';

  @override
  String get familyStudioSectionTodaysActivitySubtitle =>
      'Une proposition fixe pour aujourd\'hui, tirée de Maths en famille.';

  @override
  String get familyStudioSectionHomeworkCompanionTitle =>
      'Compagnon des devoirs';

  @override
  String get familyStudioSectionHomeworkCompanionSubtitle =>
      'Une séance courte et prévisible pour les devoirs de ce soir.';

  @override
  String get familyStudioSectionLearningTitle => 'Ce que ton enfant apprend';

  @override
  String get familyStudioSectionLearningSubtitle =>
      'Thèmes d\'entraînement récents.';

  @override
  String get familyStudioSectionExplainTitle => 'Expliquer cette méthode';

  @override
  String get familyStudioSectionExplainSubtitle => 'Ouvre le formulaire.';

  @override
  String get familyStudioSectionConversationStartersTitle =>
      'Pistes de conversation';

  @override
  String get familyStudioSectionConversationStartersSubtitle =>
      'Des questions à poser pendant que vous travaillez ensemble.';

  @override
  String get familyStudioSectionParentRecallCardsTitle =>
      'Cartes memo pour parents';

  @override
  String get familyStudioSectionParentRecallCardsSubtitle =>
      'Des astuces chaleureuses et pratiques — pas des questions d\'examen.';

  @override
  String get familyStudioSectionFractionsRatioTitle => 'Fractions et rapports';

  @override
  String get familyStudioSectionFractionsRatioSubtitle =>
      'Activités Maths en famille sur ce thème.';

  @override
  String get familyStudioSectionMentalMathsTitle => 'Calcul mental ensemble';

  @override
  String get familyStudioSectionMentalMathsSubtitle =>
      'Défis de calcul rapides à deux.';

  @override
  String get familyStudioSectionCubeSpatialTitle =>
      'Cubes et activités spatiales';

  @override
  String get familyStudioSectionCubeSpatialSubtitle =>
      'Construire et observer ensemble.';

  @override
  String get familyStudioSectionProgressTitle => 'Aperçu des progrès';

  @override
  String get familyStudioSectionProgressSubtitle =>
      'Thèmes étudiés, points forts et points à revoir.';

  @override
  String get familyStudioSectionTutorToolsTitle => 'Outils pour répétiteurs';

  @override
  String get familyStudioSectionTutorToolsSubtitle =>
      'Choisis un apprenant, attribue des exercices, ajoute une note.';

  @override
  String get familyStudioPinReminderTitle => 'Protéger Family Studio';

  @override
  String get familyStudioPinReminderBody =>
      'Créez un code PIN parent pour protéger les devoirs, les rapports et les paramètres de l\'apprenant.';

  @override
  String get familyStudioPinReminderSetPinButton => 'Définir le code PIN';

  @override
  String get familyStudioPinReminderLaterButton => 'Me le rappeler plus tard';

  @override
  String get familyStudioTodayStartButton => 'Commencer cette activité';

  @override
  String get familyStudioLearningNoDataYet =>
      'Aucune séance d\'entraînement pour l\'instant – les thèmes récents apparaîtront ici.';

  @override
  String get familyStudioLearningTopicSubtitle =>
      'Étudié récemment dans Entraînement.';

  @override
  String get familyStudioConversationAllieMessage =>
      'Une erreur peut ouvrir une conversation utile.';

  @override
  String get familyStudioHomeworkTopicLabel => 'Thème';

  @override
  String get familyStudioHomeworkTimeLabel => 'Temps disponible';

  @override
  String familyStudioHomeworkMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get familyStudioHomeworkHelpTypeLabel => 'Type d\'aide souhaité';

  @override
  String get familyStudioHomeworkHelpUnderstandMethod =>
      'Comprendre la méthode';

  @override
  String get familyStudioHomeworkHelpPractiseTogether =>
      'S\'entraîner ensemble';

  @override
  String get familyStudioHomeworkHelpReviewMistakes => 'Revoir les erreurs';

  @override
  String get familyStudioHomeworkHelpPrepareTomorrow =>
      'Se préparer pour demain';

  @override
  String get familyStudioHomeworkHelpBuildConfidence => 'Prendre confiance';

  @override
  String get familyStudioHomeworkGenerateButton => 'Créer une séance';

  @override
  String get familyStudioHomeworkEmptySession =>
      'Rien à proposer pour cette combinaison pour l\'instant – essaie un autre thème ou une autre durée.';

  @override
  String get familyStudioProgressRecentTopics => 'Thèmes étudiés récemment';

  @override
  String get familyStudioProgressActivitiesCompleted => 'Activités terminées';

  @override
  String get familyStudioProgressAreasToRevisit => 'Points à revoir';

  @override
  String get familyStudioProgressSuggestedActivity =>
      'Activité en famille suggérée';

  @override
  String get familyStudioProgressNoDataYet =>
      'Pas encore assez de données – cela se remplira à mesure que ta famille utilise l\'application.';

  @override
  String get familyStudioTutorChooseLearnerLabel => 'Choisir un apprenant';

  @override
  String get familyStudioTutorAssignLabel => 'Attribuer';

  @override
  String get familyStudioTutorAssignPractice => 'Attribuer des exercices';

  @override
  String get familyStudioTutorAssignRecallCards => 'Attribuer des cartes mémo';

  @override
  String familyStudioTutorCompletionLabel(int count) {
    return '$count laboratoires interactifs terminés jusqu\'ici';
  }

  @override
  String get familyStudioTutorNotesLabel => 'Notes';

  @override
  String get familyStudioTutorNotesHint =>
      'Une courte note pour la prochaine fois';

  @override
  String get appearanceThemeTitle => 'Apparence';

  @override
  String get appearanceThemeSub =>
      'Choisis l\'apparence de Math Intelligence – comme ton appareil, ou en mode sombre ou clair.';

  @override
  String get appearanceThemeSystem => 'Système';

  @override
  String get appearanceThemeDark => 'Sombre';

  @override
  String get appearanceThemeLight => 'Clair';

  @override
  String get appearanceAccessibilityHeading => 'ACCESSIBILITÉ';

  @override
  String get appearanceReadingSizeTitle => 'Taille du texte';

  @override
  String get appearanceReadingSizeSub =>
      'Taille du texte Petit, Par défaut ou Grand';

  @override
  String get appearanceTouchTargetsTitle => 'Zones tactiles de 44 px';

  @override
  String get appearanceTouchTargetsSub => 'Commandes ergonomiques';

  @override
  String get appearanceTypographyTitle => 'Typographie claire';

  @override
  String get appearanceTypographySub => 'Police lisible à toutes les tailles';

  @override
  String get appearanceResetOnboardingHeading =>
      'RÉINITIALISER L\'INTRODUCTION';

  @override
  String get appearanceResetOnboardingSub =>
      'Réinitialise l\'introduction de l\'application pour refaire la configuration initiale.';

  @override
  String get numberSenseLabTitle => 'Labo du sens du nombre';

  @override
  String get numberSenseModeGuided => 'Guidé';

  @override
  String get numberSenseModeFreeExplore => 'Exploration libre';

  @override
  String get numberSenseExampleEquivalenceTitle =>
      'Former une fraction équivalente';

  @override
  String get numberSenseExampleEquivalenceTask =>
      'Montre une demie avec des parts égales.';

  @override
  String get numberSenseExamplePlacementTitle => 'Placer une fraction';

  @override
  String get numberSenseExamplePlacementTask =>
      'Place trois huitièmes sur la droite numérique.';

  @override
  String get numberSenseExampleComparisonTitle => 'Comparer des fractions';

  @override
  String get numberSenseExampleComparisonTask =>
      'Choisis comment ces fractions se comparent.';

  @override
  String numberSenseTarget(String fraction) {
    return 'Cible : $fraction';
  }

  @override
  String get numberSenseCompareLessThan => 'Plus petit que';

  @override
  String get numberSenseCompareEqualTo => 'Égal à';

  @override
  String get numberSenseCompareGreaterThan => 'Plus grand que';

  @override
  String get numberSenseComplete => 'Tu l\'as trouvé.';

  @override
  String get numberSenseReset => 'Réinitialiser';

  @override
  String get numberSenseLabDescription =>
      'Construire, placer et comparer des fractions unitaires.';

  @override
  String get appearanceResetOnboardingButton => 'Réinitialiser l\'introduction';

  @override
  String get numberSenseFreeExploreInstruction =>
      'Choisis un modèle, puis touche des parts égales ou touche/fais glisser un point pour explorer les fractions.';

  @override
  String get numberSenseClearExplore => 'Effacer';

  @override
  String get numberSenseScopeStatement =>
      'Ce modèle tout-partie de départ ne prend en charge que 2, 3, 4, 6 ou 8 parts égales. Les centièmes sont pris en charge sur la droite de précision ; les autres dénominateurs non pris en charge nécessitent une droite de précision ou agrandie.';

  @override
  String get numberSenseWholePartModel => 'Barre tout-partie';

  @override
  String get numberSensePrecisionLine => 'Droite de précision';

  @override
  String get numberSenseExampleHundredthsTitle => 'Trouver un centième';

  @override
  String get numberSenseExampleHundredthsTask =>
      'Utilise la droite numérique agrandie pour trouver un centième. Chaque pas vaut un centième.';

  @override
  String get numberSenseHundredthsExploreInstruction =>
      'Choisis un centième de 0.00 à 0.10. Touche un point légendé ou fais glisser le long de la droite.';

  @override
  String get numberSenseHundredthsLineLabel =>
      'Droite numérique agrandie de 0.00 à 0.10, graduée en centièmes';

  @override
  String numberSenseHundredthsSelectionExplanation(
      String fraction, String decimal, int count) {
    return '$fraction signifie $decimal : $count parts égales sur 100.';
  }

  @override
  String numberSenseHundredthsIncorrectFeedback(String decimal) {
    return 'Tu as choisi $decimal. Un centième est la graduation qui suit 0.00 : choisis 0.01.';
  }

  @override
  String get numberSenseHundredthsZeroExplanation =>
      'Zéro est au début de la droite.';

  @override
  String get numberSenseHundredthsZeroGuidedFeedback =>
      '0.00, c\'est zéro. Un centième est la première graduation à droite : 0.01.';

  @override
  String numberSenseGuidedWrongAdjacent(
      String selected, String direction, String target) {
    return 'Pas tout à fait. Tu as choisi $selected. Avance d\'une graduation vers la $direction pour atteindre $target.';
  }

  @override
  String numberSenseGuidedWrongGeneral(String selected, String target) {
    return 'Pas tout à fait. Tu as choisi $selected. La cible est $target. Modifie les parts égales coloriées pour montrer la quantité visée.';
  }

  @override
  String numberSenseGuidedWrongPartition(String selected, String target) {
    return 'Pas tout à fait. Tu as choisi $selected. La cible est $target. Choisis des parts égales qui permettent de montrer la fraction visée.';
  }

  @override
  String numberSenseGuidedWrongEquivalenceWhole(
      String selected, String target) {
    return '$selected, c\'est un entier, pas $target. Colorie la moitié des parts égales.';
  }

  @override
  String get numberSenseGuidedDirectionLeft => 'gauche';

  @override
  String get numberSenseGuidedDirectionRight => 'droite';

  @override
  String get numberSenseEqualPartsLabel => 'Parts égales';

  @override
  String get numberSenseCompareSharedLineLabel =>
      'Droite numérique commune de zéro à un. Le cercle marque la fraction de gauche et le losange la fraction de droite.';

  @override
  String get numberSenseCompareLeftMarkerSemantics =>
      'Repère sur la droite numérique pour deux tiers, 2/3';

  @override
  String get numberSenseCompareRightMarkerSemantics =>
      'Repère sur la droite numérique pour trois quarts, 3/4';

  @override
  String numberSenseComparisonCorrectResultDynamic(
      String leftFraction, String relation, String rightFraction) {
    return 'Correct : $leftFraction $relation $rightFraction.';
  }

  @override
  String numberSenseComparisonIncorrectResultDynamic(
      String leftFraction, String relationWords, String rightFraction) {
    return 'Pas tout à fait. $leftFraction est $relationWords $rightFraction.';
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
    return '$leftNumerator × $rightDenominator = $leftProduct ; $rightNumerator × $leftDenominator = $rightProduct ; comme $leftProduct $relation $rightProduct, $leftFraction $relation $rightFraction.';
  }

  @override
  String get numberSenseCompareLessThanWords => 'plus petit que';

  @override
  String get numberSenseCompareEqualWords => 'égal à';

  @override
  String get numberSenseCompareGreaterThanWords => 'plus grand que';

  @override
  String numberSenseCompareMarkerExplanation(
      String fraction, String decimal, int numerator, int denominator) {
    return '$fraction = $decimal – $numerator parts égales sur $denominator';
  }

  @override
  String get numberSenseComparisonCorrectLabel => 'Correct';

  @override
  String get numberSenseComparisonReviewLabel => 'Revoir la comparaison';

  @override
  String numberSenseSkillProgress(int current, int total, String name) {
    return 'Compétence $current sur $total : $name';
  }

  @override
  String get numberSenseSkillPlaceFraction => 'Placer une fraction';

  @override
  String get numberSenseSkillMakeEquivalent =>
      'Former une fraction équivalente';

  @override
  String get numberSenseSkillCompareFractions => 'Comparer des fractions';

  @override
  String get numberSenseSkillFindOneHundredth => 'Trouver un centième';

  @override
  String get numberSensePractiseThis => 'S\'entraîner';

  @override
  String get numberSenseNextSkill => 'Compétence suivante';

  @override
  String get numberSenseChooseSkill => 'Choisis une compétence';

  @override
  String get numberSenseChooseComparisonType =>
      'Choisis un type de comparaison';

  @override
  String get numberSenseSkillSheetClose => 'Fermer';

  @override
  String get numberSenseFocusSameDenominator => 'Même dénominateur';

  @override
  String get numberSenseFocusSameNumerator => 'Même numérateur';

  @override
  String get numberSenseFocusEquivalent => 'Fractions équivalentes';

  @override
  String get numberSenseFocusCompareToHalf => 'Comparer à une demie';

  @override
  String get numberSenseFocusMixed => 'Entraînement mixte';

  @override
  String numberSenseComparisonExplanationEquivalent(
      String leftFraction, String rightFraction) {
    return '$leftFraction a la même valeur que $rightFraction. Les deux sont au même point de la droite numérique.';
  }

  @override
  String numberSenseComparisonExplanationSameDenominator(
      String unit,
      int largerCount,
      int smallerCount,
      String leftFraction,
      String relation,
      String rightFraction) {
    return 'Les deux fractions sont en $unit. $largerCount $unit, c\'est plus que $smallerCount $unit, donc $leftFraction $relation $rightFraction.';
  }

  @override
  String numberSenseComparisonExplanationSameNumerator(
      int numerator,
      String largerUnit,
      String smallerUnit,
      String largerFraction,
      String relation,
      String smallerFraction) {
    return 'Les deux fractions montrent $numerator parts. $largerUnit : des parts plus grandes que les $smallerUnit, donc $largerFraction $relation $smallerFraction.';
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
    return 'Une demie, c\'est $halfEquivalent. Comme $otherFraction vaut un $unit de $direction que $halfEquivalent, $leftFraction $relation $rightFraction.';
  }

  @override
  String get numberSenseComparisonHalf => 'demi';

  @override
  String get numberSenseComparisonThird => 'tiers';

  @override
  String get numberSenseComparisonFourth => 'quart';

  @override
  String get numberSenseComparisonSixth => 'sixième';

  @override
  String get numberSenseComparisonEighth => 'huitième';

  @override
  String get numberSenseComparisonHalves => 'demis';

  @override
  String get numberSenseComparisonThirds => 'tiers';

  @override
  String get numberSenseComparisonFourths => 'quarts';

  @override
  String get numberSenseComparisonSixths => 'sixièmes';

  @override
  String get numberSenseComparisonEighths => 'huitièmes';

  @override
  String get numberSenseComparisonCapHalves => 'Demis';

  @override
  String get numberSenseComparisonCapThirds => 'Tiers';

  @override
  String get numberSenseComparisonCapFourths => 'Quarts';

  @override
  String get numberSenseComparisonCapSixths => 'Sixièmes';

  @override
  String get numberSenseComparisonCapEighths => 'Huitièmes';

  @override
  String get numberSenseComparisonMore => 'plus';

  @override
  String get numberSenseComparisonLess => 'moins';

  @override
  String get numberSenseAnotherExample => 'Un autre exemple';

  @override
  String get numberSenseExamplePlacementTaskHalf =>
      'Place une demie sur la droite numérique.';

  @override
  String get numberSenseExamplePlacementTaskTwoThirds =>
      'Place deux tiers sur la droite numérique.';

  @override
  String numberSenseExampleEquivalenceTaskParts(int count) {
    return 'Montre une demie avec $count parts égales.';
  }

  @override
  String numberSenseExampleHundredthsTitleCount(int count) {
    return 'Trouver $count centièmes';
  }

  @override
  String numberSenseExampleHundredthsTaskCount(int count) {
    return 'Utilise la droite numérique agrandie pour trouver $count centièmes. Chaque pas vaut un centième.';
  }

  @override
  String numberSenseHundredthsTargetEquationDynamic(
      String fraction, String decimal) {
    return '$fraction = $decimal';
  }

  @override
  String numberSenseHundredthsIncorrectFeedbackTarget(
      String decimal, int count, String target) {
    return 'Tu as choisi $decimal. Compte $count graduations à droite de 0.00 pour atteindre $target.';
  }

  @override
  String numberSenseHundredthsZeroGuidedFeedbackTarget(
      int count, String target) {
    return '0.00, c\'est zéro. Compte $count graduations vers la droite pour atteindre $target.';
  }

  @override
  String get pandaPortionsTitle => 'Panda Portions';

  @override
  String get pandaPortionsSubtitle =>
      'Partage une pomme équitablement et découvre les fractions.';

  @override
  String get pandaPortionsMenuIntro =>
      'Choisis par où commencer. Tu peux changer de leçon à tout moment.';

  @override
  String get pandaPortionsGuidedPathTitle => 'Parcours guidé';

  @override
  String get pandaPortionsGuidedPathDescription =>
      'Parts égales, puis moitiés, puis quarts – une étape à la fois.';

  @override
  String get pandaPortionsPractiseHalvesTitle => 'S\'entraîner aux moitiés';

  @override
  String get pandaPortionsPractiseHalvesDescription =>
      'Partage une pomme en 2 parts égales.';

  @override
  String get pandaPortionsPractiseQuartersTitle => 'S\'entraîner aux quarts';

  @override
  String get pandaPortionsPractiseQuartersDescription =>
      'Partage une pomme en 4 parts égales.';

  @override
  String pandaPortionsGuidedStep(int step, int total) {
    return 'Parcours guidé · étape $step sur $total';
  }

  @override
  String get pandaPortionsLessonEqualPartsTitle => 'Parts égales';

  @override
  String get pandaPortionsLessonEqualPartsPurpose =>
      'Trouve la pomme partagée équitablement.';

  @override
  String get pandaPortionsLessonHalvesTitle => 'Moitiés';

  @override
  String get pandaPortionsLessonHalvesPurpose =>
      'Donne au panda la moitié d\'une pomme.';

  @override
  String get pandaPortionsLessonQuartersTitle => 'Quarts';

  @override
  String get pandaPortionsLessonQuartersPurpose =>
      'Donne au panda un quart de pomme.';

  @override
  String get pandaPortionsPromptEqualParts =>
      'Quelle assiette montre une pomme partagée en parts égales ?';

  @override
  String get pandaPortionsPromptHalves => 'Donne une moitié au panda.';

  @override
  String get pandaPortionsPromptQuarters => 'Donne un quart au panda.';

  @override
  String get pandaPortionsTeachEqualParts =>
      'Les fractions sont des parts égales d\'un tout.';

  @override
  String get pandaPortionsSuccessEqualParts =>
      'Oui – toutes les parts de cette assiette ont la même taille.';

  @override
  String pandaPortionsSuccessFedPart(int parts, String fraction) {
    return 'Tu as donné au panda 1 part égale sur $parts : $fraction.';
  }

  @override
  String pandaPortionsSuccessAte(int parts, String fraction) {
    return 'Le panda a mangé 1 part égale sur $parts. C\'est $fraction.';
  }

  @override
  String pandaPortionsRemainingLeft(String fraction) {
    return 'Il reste $fraction de la pomme.';
  }

  @override
  String get pandaPortionsMisconceptionUnequal =>
      'Ces parts ne sont pas égales, donc ce ne sont pas des moitiés ni des quarts.';

  @override
  String get pandaPortionsIncorrectSelection =>
      'Essaie encore. Cherche une part égale de la pomme entière.';

  @override
  String get pandaPortionsHintEqualParts =>
      'Dans un partage équitable, toutes les parts ont la même taille. Compare les parts de chaque assiette.';

  @override
  String get pandaPortionsHintHalves =>
      'Les moitiés sont 2 parts égales. Les deux parts d\'une pomme entière ont la même taille.';

  @override
  String get pandaPortionsHintQuarters =>
      'Les quarts sont 4 parts égales. Les 4 parts d\'une pomme entière ont la même taille.';

  @override
  String get pandaPortionsRetryEqualParts => 'Essayer un autre exemple';

  @override
  String get pandaPortionsRetryHalves => 'Essayer une autre moitié';

  @override
  String get pandaPortionsRetryQuarters => 'Essayer un autre quart';

  @override
  String get pandaPortionsSuggestTryHalves =>
      'Tu pourrais essayer les moitiés ensuite.';

  @override
  String get pandaPortionsSuggestTryQuarters =>
      'Tu pourrais essayer les quarts ensuite.';

  @override
  String get pandaPortionsSuggestNewChallenge => 'Prêt pour un nouveau défi ?';

  @override
  String get pandaPortionsWhatNext => 'Et maintenant ?';

  @override
  String get pandaPortionsNextLesson => 'Leçon suivante';

  @override
  String get pandaPortionsKeepPractising => 'Continuer à s\'entraîner';

  @override
  String get pandaPortionsChooseLesson => 'Choisis une leçon';

  @override
  String get pandaPortionsResetApple => 'Réinitialiser la pomme';

  @override
  String get pandaPortionsShowHint => 'Montre-moi un indice';

  @override
  String get pandaPortionsHideHint => 'Masquer l\'indice';

  @override
  String get pandaPortionsWholeApple => '1 pomme entière';

  @override
  String pandaPortionsPlateLabel(String plate) {
    return 'Assiette $plate';
  }

  @override
  String pandaPortionsPlateEqualSemantic(String plate, int parts) {
    return 'Assiette $plate : une pomme coupée en $parts parts égales.';
  }

  @override
  String pandaPortionsPlateUnequalSemantic(String plate, int parts) {
    return 'Assiette $plate : une pomme coupée en $parts parts qui n\'ont pas la même taille.';
  }

  @override
  String pandaPortionsPieceEqualSemantic(
      String plate, int index, int parts, String fraction) {
    return 'Assiette $plate, morceau $index sur $parts. Une part égale : $fraction de la pomme.';
  }

  @override
  String pandaPortionsPieceUnequalSemantic(String plate, int index, int parts) {
    return 'Assiette $plate, morceau $index sur $parts. Pas une part égale.';
  }

  @override
  String pandaPortionsPlatePiecesSemantic(String plate, int parts) {
    return 'Assiette $plate : une pomme coupée en $parts morceaux.';
  }

  @override
  String pandaPortionsPlateLargerSmallerSemantic(String plate) {
    return 'Assiette $plate : une pomme coupée en 2 morceaux, un plus grand et un plus petit.';
  }

  @override
  String pandaPortionsPlateMixedSizesSemantic(String plate, int parts) {
    return 'Assiette $plate : une pomme coupée en $parts morceaux, certains plus grands, d\'autres plus petits.';
  }

  @override
  String pandaPortionsPieceSemantic(String plate, int index, int parts) {
    return 'Assiette $plate, morceau $index sur $parts.';
  }

  @override
  String get pandaPortionsPiecePicked =>
      'Morceau choisi. Touche maintenant le panda pour le lui donner.';

  @override
  String get pandaPortionsFeedPanda => 'Donne le morceau au panda';

  @override
  String get pandaPortionsBowlEmpty => 'Le bol du panda est vide.';

  @override
  String pandaPortionsBowlHas(String fraction) {
    return 'Le bol du panda contient $fraction de la pomme.';
  }

  @override
  String pandaPortionsStripLabel(int fed, int parts) {
    return 'Bande de fractions : $fed parts égales sur $parts données au panda.';
  }

  @override
  String get pandaPortionsStripFed => 'donné';

  @override
  String pandaPortionsChoosePlate(String plate) {
    return 'Choisir l\'assiette $plate';
  }

  @override
  String get labsAppliedMathsStudioTitle => 'Studio de maths appliquées';

  @override
  String get labsAppliedMathsStudioSubtitle =>
      'Des explorations interactives d’idées mathématiques que tu peux voir, déplacer et mettre à l’épreuve.';

  @override
  String get labsAppliedMathsStudioIntro =>
      'Choisis une exploration pour étudier une idée mathématique à l’aide d’un modèle interactif.';

  @override
  String get labsBinomialVolumeLabTitle => 'Labo du volume binomial';

  @override
  String get labsBinomialVolumeLabSubtitle =>
      'Sépare un cube pour voir les termes de (a + b)³.';

  @override
  String get labsBinomialVolumeLabKind =>
      'Visualisation du développement binomial';

  @override
  String get labsBinomialIntro =>
      'Un cube de côté a + b peut être découpé en volumes plus petits. Déplace le curseur pour séparer les morceaux.';

  @override
  String labsBinomialModelSemantic(int percent) {
    return 'Modèle de cube de côté a + b, découpé en huit morceaux. Séparé à $percent pour cent.';
  }

  @override
  String get labsBinomialModelHint =>
      'Utilise les flèches gauche et droite pour passer d’un morceau à l’autre.';

  @override
  String get labsBinomialExplosionLabel => 'Degré de séparation';

  @override
  String labsBinomialExplosionValue(int percent) {
    return '$percent pour cent';
  }

  @override
  String get labsBinomialAssemble => 'Assembler';

  @override
  String get labsBinomialAssembleSemantic => 'Assembler le cube';

  @override
  String get labsBinomialPullApart => 'Séparer';

  @override
  String get labsBinomialPullApartSemantic => 'Séparer le cube';

  @override
  String get labsBinomialResetView => 'Réinitialiser la vue';

  @override
  String get labsBinomialResetViewSemantic => 'Réinitialiser la vue du cube';

  @override
  String get labsBinomialPiecesHeading => 'Les morceaux';

  @override
  String get labsBinomialSelectACubed => 'Choisir le bloc a au cube';

  @override
  String get labsBinomialSelectASquaredB => 'Choisir un prisme a carré b';

  @override
  String get labsBinomialSelectABSquared => 'Choisir un prisme a b carré';

  @override
  String get labsBinomialSelectBCubed => 'Choisir le bloc b au cube';

  @override
  String get labsBinomialOneCube => 'un cube';

  @override
  String get labsBinomialThreePrisms => 'trois prismes';

  @override
  String get labsBinomialExplainACubed =>
      'Ce cube mesure a × a × a, donc son volume est a³. Il y a un seul cube comme celui-ci.';

  @override
  String get labsBinomialExplainASquaredB =>
      'Ce prisme mesure a × a × b, donc son volume est a²b. Il y a trois prismes comme celui-ci.';

  @override
  String get labsBinomialExplainABSquared =>
      'Ce prisme mesure a × b × b, donc son volume est ab². Il y a trois prismes comme celui-ci.';

  @override
  String get labsBinomialExplainBCubed =>
      'Ce cube mesure b × b × b, donc son volume est b³. Il y a un seul cube comme celui-ci.';

  @override
  String labsBinomialExplainNumeric(int a, int b, int volume) {
    return 'Avec a = $a et b = $b, chacun a un volume de $volume.';
  }

  @override
  String get labsBinomialSelectPrompt =>
      'Touche un morceau du modèle ou choisis-en un dans la liste pour voir son volume.';

  @override
  String get labsBinomialStepsHeading => 'Étapes guidées';

  @override
  String get labsBinomialStepsNote =>
      'Choisis n’importe quelle étape, dans l’ordre que tu veux.';

  @override
  String labsBinomialStepChip(int number) {
    return 'Étape $number';
  }

  @override
  String labsBinomialStepChipSemantic(int number, String title) {
    return 'Étape $number : $title';
  }

  @override
  String get labsBinomialStep1 => 'Trouve le cube a³';

  @override
  String get labsBinomialStep2 => 'Trouve les trois prismes a²b';

  @override
  String get labsBinomialStep3 => 'Trouve les trois prismes ab²';

  @override
  String get labsBinomialStep4 => 'Trouve le cube b³';

  @override
  String get labsBinomialStep5 => 'Révèle le développement complet';

  @override
  String get labsBinomialStepFound =>
      'Trouvé. Chaque morceau correspondant est entouré.';

  @override
  String get labsBinomialStepKeepLooking =>
      'Ce morceau a un autre volume. Continue à chercher celui que demande cette étape.';

  @override
  String get labsBinomialNextStep => 'Étape suivante';

  @override
  String get labsBinomialRevealBody =>
      'Chacun des huit morceaux est un terme. En regroupant les morceaux de même volume, on obtient :';

  @override
  String get labsBinomialDimensionsHeading => 'Longueurs des côtés';

  @override
  String get labsBinomialSideA => 'Longueur a';

  @override
  String get labsBinomialSideB => 'Longueur b';

  @override
  String get labsBinomialNumericCheckHeading => 'Vérification numérique';

  @override
  String labsBinomialNumericCheckSpoken(int side, int aCubed, int aSquaredB,
      int aBSquared, int bCubed, int total) {
    return '$side au cube égale $aCubed plus $aSquaredB plus $aBSquared plus $bCubed, soit $total.';
  }

  @override
  String get labsBinomialLegendHeading => 'Légende';

  @override
  String get labsBinomialLegendBody =>
      'Chaque arête est coupée en une longueur a et une longueur b. Chaque morceau est repéré par une étiquette et un motif, pas seulement par sa couleur.';

  @override
  String get labsBinomialCompleteHeading => 'Tu as vu tout le développement';

  @override
  String get labsBinomialCompleteBody =>
      'Quelles que soient les longueurs choisies, les huit morceaux remplissent toujours le même cube de côté a + b.';

  @override
  String get labsBinomialExploreAgain => 'Explorer à nouveau';

  @override
  String get labsBinomialChooseStep => 'Choisir une étape';

  @override
  String get labsBinomialBackToStudio => 'Retour au Studio de maths appliquées';

  @override
  String get labsCreateAngleTitle => 'Crée l\'angle';

  @override
  String get labsCreateAngleCardSubtitle =>
      'Vise une passe ou un tir pour créer l\'angle cible.';

  @override
  String get labsCreateAngleCardKind => 'Exploration appliquée';

  @override
  String get labsCreateAngleIntro =>
      'Vise la passe. Fais glisser la poignée ronde depuis le ballon jusqu\'à ce que la ligne de visée en pointillés forme l\'angle cible avec la ligne de base continue, puis vérifie ton angle.';

  @override
  String get labsCreateAngleLegend =>
      'Ligne continue : ligne de base · Pointillés : ta visée';

  @override
  String get labsCreateAngleTargetsHeading => 'Choisis un angle cible';

  @override
  String labsCreateAngleDegrees(String angle) {
    return '$angle°';
  }

  @override
  String labsCreateAngleTargetChipSemantic(String target) {
    return 'Angle cible de $target degrés';
  }

  @override
  String labsCreateAngleTargetChipMatchedSemantic(String target) {
    return 'Angle cible de $target degrés, créé';
  }

  @override
  String labsCreateAngleTargetReadout(String target) {
    return 'Cible : $target°';
  }

  @override
  String labsCreateAngleCurrentReadout(String angle) {
    return 'Ton angle : $angle°';
  }

  @override
  String labsCreateAngleTargetSemantic(String target) {
    return 'Angle cible : $target degrés';
  }

  @override
  String labsCreateAngleCurrentSemantic(String angle) {
    return 'Ton angle : $angle degrés';
  }

  @override
  String get labsCreateAnglePitchSemantic =>
      'Terrain de football. La ligne de base continue part du ballon vers la droite. Fais glisser la poignée ronde ou utilise les flèches du clavier pour tourner la ligne en pointillés.';

  @override
  String labsCreateAnglePitchValue(String angle) {
    return '$angle degrés';
  }

  @override
  String get labsCreateAngleDecrease => 'Diminuer l\'angle';

  @override
  String get labsCreateAngleIncrease => 'Augmenter l\'angle';

  @override
  String get labsCreateAngleReset => 'Réinitialiser le terrain';

  @override
  String get labsCreateAngleCheck => 'Vérifier l\'angle';

  @override
  String labsCreateAngleToleranceNote(String tolerance) {
    return 'L\'angle convient s\'il est à $tolerance° près de la cible.';
  }

  @override
  String get labsCreateAngleKeyboardHint =>
      'Pas besoin de faire glisser : utilise les boutons, ou sélectionne le terrain et appuie sur les flèches gauche et droite pour tourner d\'un degré à la fois.';

  @override
  String labsCreateAngleMatched(String target, String attempted) {
    return 'Tu as créé un angle de $target°. Ta visée était de $attempted°, alors la ligne se cale exactement sur $target°.';
  }

  @override
  String labsCreateAngleTurnWider(
      String attempted, String difference, String target) {
    return 'Ton angle mesure $attempted°. Ouvre la ligne de visée de $difference° de plus pour atteindre $target°.';
  }

  @override
  String labsCreateAngleTurnNarrower(
      String attempted, String difference, String target) {
    return 'Ton angle mesure $attempted°. Referme la ligne de visée de $difference° pour atteindre $target°.';
  }

  @override
  String get labsCreateAngleExplain30 =>
      '30° est un angle étroit : un tiers d\'un angle droit.';

  @override
  String get labsCreateAngleExplain45 =>
      '45° est exactement la moitié d\'un angle droit : la passe en diagonale.';

  @override
  String get labsCreateAngleExplain60 =>
      '60° représente les deux tiers d\'un angle droit, une rotation plus ouverte que 45°.';

  @override
  String get labsCreateAngleExplain90 =>
      '90° est un angle droit : un quart de tour, perpendiculaire à la ligne de base.';

  @override
  String labsCreateAngleNextTarget(String target) {
    return 'Essayer $target° ensuite';
  }

  @override
  String labsCreateAngleProgress(int count, int total) {
    return '$count angles cibles sur $total créés pendant cette visite';
  }

  @override
  String get labsCreateAngleCompleteTitle => 'Les quatre angles sont créés';

  @override
  String get labsCreateAngleCompleteBody =>
      'Tu as créé 30°, 45°, 60° et 90° pendant cette visite. Explore à nouveau, choisis une cible à revoir ou retourne au Studio de maths appliquées.';

  @override
  String get labsCreateAngleExploreAgain => 'Explorer à nouveau';

  @override
  String get labsCreateAngleBackToStudio =>
      'Retour au Studio de maths appliquées';

  @override
  String get labsCreateAngleSessionNote =>
      'Exploration facultative. Rien n\'est enregistré : quitter cet écran efface cette visite.';

  @override
  String get labsPitchCoordinatesTitle => 'Coordonnées sur le terrain';

  @override
  String get labsPitchCoordinatesCardSubtitle =>
      'Trouve et déplace des joueurs grâce aux coordonnées sur une grille.';

  @override
  String get labsPitchCoordinatesCardKind => 'Exploration appliquée';

  @override
  String get labsPitchCoordinatesIntro =>
      'Chaque joueur se tient là où deux lignes de la grille se croisent. Le premier nombre indique combien de pas vers la droite ou la gauche depuis l\'origine. Le second indique combien de pas vers le haut ou le bas.';

  @override
  String get labsPitchCoordinatesChooseStart =>
      'Où la grille doit-elle commencer ?';

  @override
  String get labsPitchCoordinatesCornerStart => 'Départ au coin';

  @override
  String get labsPitchCoordinatesCornerStartHint =>
      'L\'origine est le drapeau de corner. Les nombres vont vers la droite et vers le haut.';

  @override
  String get labsPitchCoordinatesCentreStart => 'Départ au centre';

  @override
  String get labsPitchCoordinatesCentreStartHint =>
      'L\'origine est le centre du terrain. Les nombres vont vers la droite, la gauche, le haut et le bas.';

  @override
  String get labsPitchCoordinatesPromptRead =>
      'Où se trouve ce joueur ? Saisis ses coordonnées.';

  @override
  String labsPitchCoordinatesPromptPlace(int x, int y) {
    return 'Place le joueur en ($x, $y).';
  }

  @override
  String labsPitchCoordinatesPromptTranslate(String move) {
    return 'Déplace le joueur : $move. Où arrive-t-il ?';
  }

  @override
  String get labsPitchCoordinatesPromptInverse =>
      'Quel déplacement amène le joueur du départ à l\'arrivée ?';

  @override
  String labsPitchCoordinatesPromptTransfer(String move) {
    return 'Grille seule. Déplace le joueur : $move. Où arrive-t-il ?';
  }

  @override
  String labsPitchCoordinatesMoveBoth(String h, String v) {
    return '$h et $v';
  }

  @override
  String labsPitchCoordinatesStepsRight(int n) {
    return '$n vers la droite';
  }

  @override
  String labsPitchCoordinatesStepsLeft(int n) {
    return '$n vers la gauche';
  }

  @override
  String labsPitchCoordinatesStepsUp(int n) {
    return '$n vers le haut';
  }

  @override
  String labsPitchCoordinatesStepsDown(int n) {
    return '$n vers le bas';
  }

  @override
  String get labsPitchCoordinatesNoHorizontal =>
      'aucun pas vers la droite ou la gauche';

  @override
  String get labsPitchCoordinatesNoVertical =>
      'aucun pas vers le haut ou le bas';

  @override
  String labsPitchCoordinatesSelectedWords(String h, String v) {
    return 'Sélection : $h, $v.';
  }

  @override
  String get labsPitchCoordinatesFirstNumber => 'Premier nombre';

  @override
  String get labsPitchCoordinatesSecondNumber => 'Second nombre';

  @override
  String labsPitchCoordinatesYourPair(int x, int y) {
    return 'Tes coordonnées : ($x, $y)';
  }

  @override
  String get labsPitchCoordinatesExploreGrid => 'Explorer la grille';

  @override
  String get labsPitchCoordinatesStepperIncrease => 'Augmenter';

  @override
  String get labsPitchCoordinatesStepperDecrease => 'Diminuer';

  @override
  String get labsPitchCoordinatesConfirmSpot => 'Confirmer cet emplacement';

  @override
  String get labsPitchCoordinatesConfirmNumbers => 'Confirmer ces nombres';

  @override
  String get labsPitchCoordinatesConfirmMove => 'Confirmer ce déplacement';

  @override
  String get labsPitchCoordinatesMoveRight => 'Un pas vers la droite';

  @override
  String get labsPitchCoordinatesMoveLeft => 'Un pas vers la gauche';

  @override
  String get labsPitchCoordinatesMoveUp => 'Un pas vers le haut';

  @override
  String get labsPitchCoordinatesMoveDown => 'Un pas vers le bas';

  @override
  String get labsPitchCoordinatesEdgeRight =>
      'Plus de pas possible vers la droite';

  @override
  String get labsPitchCoordinatesEdgeLeft =>
      'Plus de pas possible vers la gauche';

  @override
  String get labsPitchCoordinatesEdgeUp => 'Plus de pas possible vers le haut';

  @override
  String get labsPitchCoordinatesEdgeDown => 'Plus de pas possible vers le bas';

  @override
  String get labsPitchCoordinatesPickHorizontal => 'Droite ou gauche';

  @override
  String get labsPitchCoordinatesPickVertical => 'Haut ou bas';

  @override
  String get labsPitchCoordinatesOptRight => 'Droite';

  @override
  String get labsPitchCoordinatesOptLeft => 'Gauche';

  @override
  String get labsPitchCoordinatesOptUp => 'Haut';

  @override
  String get labsPitchCoordinatesOptDown => 'Bas';

  @override
  String get labsPitchCoordinatesOptNone => 'Aucun déplacement';

  @override
  String get labsPitchCoordinatesSteps => 'Pas';

  @override
  String get labsPitchCoordinatesPlayerUnanswered => 'Joueur';

  @override
  String labsPitchCoordinatesPlayerAnswered(String h, String v, int x, int y) {
    return 'Joueur à $h, $v : coordonnées $x, $y';
  }

  @override
  String labsPitchCoordinatesStartMarker(String h, String v) {
    return 'Départ : $h, $v';
  }

  @override
  String labsPitchCoordinatesFinishMarker(String h, String v) {
    return 'Arrivée : $h, $v';
  }

  @override
  String get labsPitchCoordinatesSameColumn => 'Même colonne que le joueur';

  @override
  String get labsPitchCoordinatesSameRow => 'Même ligne que le joueur';

  @override
  String get labsPitchCoordinatesOnPlayer => 'Sur le joueur';

  @override
  String labsPitchCoordinatesAxisHorizontal(int lo, int hi) {
    return 'Droite numérique horizontale, de $lo à $hi';
  }

  @override
  String labsPitchCoordinatesAxisVertical(int lo, int hi) {
    return 'Droite numérique verticale, de $lo à $hi';
  }

  @override
  String get labsPitchCoordinatesCorrect => 'Oui, c\'est correct.';

  @override
  String get labsPitchCoordinatesFbGeneric =>
      'Pas encore. Regarde le premier nombre pour la droite ou la gauche, puis le second pour le haut ou le bas.';

  @override
  String get labsPitchCoordinatesFbOrderSwapped =>
      'Les nombres sont inversés. Le premier nombre indique la droite ou la gauche ; le second, le haut ou le bas.';

  @override
  String get labsPitchCoordinatesFbOriginCounted =>
      'L\'origine compte pour 0. Compte chaque pas le long des lignes à partir de là.';

  @override
  String get labsPitchCoordinatesFbStartNotMoved =>
      'C\'est là que le joueur a commencé. Fais maintenant le déplacement.';

  @override
  String get labsPitchCoordinatesFbHorizontalOnly =>
      'Tu as fait le déplacement vers la droite ou la gauche. Fais aussi le déplacement vers le haut ou le bas.';

  @override
  String get labsPitchCoordinatesFbVerticalOnly =>
      'Tu as fait le déplacement vers le haut ou le bas. Fais aussi le déplacement vers la droite ou la gauche.';

  @override
  String get labsPitchCoordinatesFbBothReversed =>
      'Les deux déplacements sont allés dans le sens contraire. La droite et le haut agrandissent les nombres ; la gauche et le bas les rendent plus petits.';

  @override
  String get labsPitchCoordinatesFbHorizontalReversed =>
      'Regarde le déplacement vers la droite ou la gauche : la droite agrandit le premier nombre, la gauche le rend plus petit.';

  @override
  String get labsPitchCoordinatesFbVerticalReversed =>
      'Regarde le déplacement vers le haut ou le bas : le haut agrandit le second nombre, le bas le rend plus petit.';

  @override
  String get labsPitchCoordinatesFbMovesSwapped =>
      'Les deux déplacements ont été échangés. Le déplacement vers la droite ou la gauche change le premier nombre.';

  @override
  String get labsPitchCoordinatesFbGaveMove =>
      'C\'est le déplacement. Où le joueur arrive-t-il ?';

  @override
  String get labsPitchCoordinatesFbGaveFinish =>
      'C\'est là que le joueur arrive. Quel déplacement l\'y amène ?';

  @override
  String get labsPitchCoordinatesFbGaveStart =>
      'C\'est là que le joueur a commencé. Quel déplacement l\'amène à l\'arrivée ?';

  @override
  String get labsPitchCoordinatesFbMoveReversed =>
      'Ce déplacement va de l\'arrivée au départ. Va du départ à l\'arrivée.';

  @override
  String get labsPitchCoordinatesTryAgain => 'Réessayer';

  @override
  String get labsPitchCoordinatesShowMe => 'Montre-moi';

  @override
  String get labsPitchCoordinatesNext => 'Suivant';

  @override
  String get labsPitchCoordinatesExploreAgain => 'Explorer à nouveau';

  @override
  String get labsFractionsOfASetTitle => 'Fractions d\'une collection';

  @override
  String get labsFractionsOfASetCardSubtitle =>
      'Partage une collection en groupes égaux pour en trouver une fraction.';

  @override
  String get labsFractionsOfASetCardKind => 'Modèle numérique';

  @override
  String get labsFractionsOfASetIntro =>
      'Le nombre du bas dit combien de groupes égaux former. Le nombre du haut dit combien de groupes prendre.';

  @override
  String labsFractionsOfASetPromptFind(int total, String fraction) {
    return 'Combien font $fraction de ces $total jetons ?';
  }

  @override
  String labsFractionsOfASetPromptTransfer(int total, String fraction) {
    return '$fraction de $total = ?';
  }

  @override
  String labsFractionsOfASetPromptWhat(int total, int chosen) {
    return '$chosen de ces $total jetons sont choisis. Quelle fraction de la collection est-ce ?';
  }

  @override
  String labsFractionsOfASetPromptCompare(
      int total, String fractionA, String fractionB) {
    return 'Lequel est le plus grand : $fractionA de $total ou $fractionB de $total ?';
  }

  @override
  String labsFractionsOfASetPromptEqual(int groups) {
    return 'Est-ce un partage équitable en $groups groupes égaux ?';
  }

  @override
  String get labsFractionsOfASetPrediction => 'Ta réponse';

  @override
  String get labsFractionsOfASetConfirmAnswer => 'Confirmer ma réponse';

  @override
  String labsFractionsOfASetStepGroup(int groups) {
    return 'Forme $groups groupes égaux. Touche un plateau pour y mettre un jeton.';
  }

  @override
  String get labsFractionsOfASetDeal => 'Un jeton dans chaque plateau';

  @override
  String labsFractionsOfASetTakeOneOutOfTray(int index) {
    return 'En retirer un du plateau $index';
  }

  @override
  String get labsFractionsOfASetStartAgain => 'Recommencer';

  @override
  String labsFractionsOfASetLeftToPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count jetons à placer',
      one: 'Encore 1 jeton à placer',
      zero: 'Tous les jetons sont placés.',
    );
    return '$_temp0';
  }

  @override
  String get labsFractionsOfASetGroupsReady => 'Ces groupes sont prêts';

  @override
  String labsFractionsOfASetStepTake(int groups, int n) {
    return 'Prends $n des $groups groupes. Touche les plateaux que tu veux.';
  }

  @override
  String get labsFractionsOfASetTakeConfirm => 'Prendre ces groupes';

  @override
  String labsFractionsOfASetTakeCount(int chosen, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Prends $n plateaux.',
      one: 'Prends 1 plateau.',
    );
    return '$_temp0 Tu en as choisi $chosen.';
  }

  @override
  String labsFractionsOfASetTray(int groups, int count, int index) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jetons',
      one: '1 jeton',
      zero: 'vide',
    );
    return 'Plateau $index sur $groups : $_temp0';
  }

  @override
  String get labsFractionsOfASetChosen => 'choisi';

  @override
  String get labsFractionsOfASetDifferent => 'différent';

  @override
  String labsFractionsOfASetCollection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collection : encore $count jetons à placer',
      one: 'Collection : encore 1 jeton à placer',
      zero: 'Collection : vide',
    );
    return '$_temp0';
  }

  @override
  String get labsFractionsOfASetTopNumber => 'Nombre du haut';

  @override
  String labsFractionsOfASetOutOfGroups(int groups) {
    return 'sur $groups groupes égaux';
  }

  @override
  String get labsFractionsOfASetSame => 'C\'est pareil';

  @override
  String get labsFractionsOfASetYes => 'Oui, le partage est équitable';

  @override
  String get labsFractionsOfASetNo => 'Non, le partage n\'est pas équitable';

  @override
  String labsFractionsOfASetRevealFind(int total, int answer, String fraction) {
    return '$fraction de $total, c\'est $answer.';
  }

  @override
  String labsFractionsOfASetRevealSteps(
      int total, int groups, int n, int size, int answer) {
    return '$total ÷ $groups = $size, puis $n × $size = $answer';
  }

  @override
  String labsFractionsOfASetRevealWhat(
      int total, int chosen, int groups, int n, String fraction) {
    return '$chosen sur $total, c\'est $fraction : $n des $groups groupes égaux.';
  }

  @override
  String labsFractionsOfASetRevealCompare(
      int total, int valueA, int valueB, String fractionA, String fractionB) {
    return '$fractionA de $total, c\'est $valueA ; $fractionB de $total, c\'est $valueB.';
  }

  @override
  String labsFractionsOfASetRevealEqual(int groups, int size) {
    return '$groups plateaux avec $size dans chacun.';
  }

  @override
  String get labsFractionsOfASetCorrect => 'Oui, c\'est correct.';

  @override
  String labsFractionsOfASetFbDivNum(int groups, int n) {
    return 'Le nombre du bas, $groups, dit combien de groupes égaux former. Le nombre du haut, $n, dit combien de ces groupes prendre.';
  }

  @override
  String get labsFractionsOfASetFbTookN =>
      'La fraction porte sur toute la collection : prends des groupes entiers, pas des jetons isolés.';

  @override
  String labsFractionsOfASetFbOneGroup(int n) {
    return 'C\'est un seul groupe. Le nombre du haut dit de prendre $n groupes : compte-les tous.';
  }

  @override
  String labsFractionsOfASetFbOtherGroups(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'les $n groupes',
      one: 'le groupe',
    );
    return 'Cela compte les groupes que tu n\'as pas pris. Compte seulement $_temp0 que demande le nombre du haut.';
  }

  @override
  String get labsFractionsOfASetFbWhole =>
      'C\'est toute la collection. La fraction n\'en est qu\'une partie.';

  @override
  String labsFractionsOfASetFbFindGeneric(int groups, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de ces groupes',
      one: 'un de ces groupes',
    );
    return 'Forme $groups groupes égaux, puis compte les jetons dans $_temp0.';
  }

  @override
  String get labsFractionsOfASetFbObjectCount =>
      'C\'est le nombre de jetons choisis. Le nombre du haut compte des groupes, pas des jetons.';

  @override
  String get labsFractionsOfASetFbGroupSize =>
      'C\'est le nombre de jetons dans un groupe. Le nombre du haut compte les groupes choisis.';

  @override
  String get labsFractionsOfASetFbNotChosen =>
      'Cela compte les groupes qui ne sont pas choisis.';

  @override
  String labsFractionsOfASetFbWhatWhole(int groups) {
    return 'Ce serait les $groups groupes : toute la collection.';
  }

  @override
  String labsFractionsOfASetFbWhatGeneric(int groups) {
    return 'Partage les jetons en $groups groupes égaux, puis compte les groupes choisis.';
  }

  @override
  String labsFractionsOfASetFbBiggerDenominator(
      int total, String fractionA, String fractionB) {
    return 'Plus il y a de groupes égaux, plus chaque groupe est petit. Donc $fractionB de $total, c\'est moins que $fractionA de $total.';
  }

  @override
  String get labsFractionsOfASetFbSame =>
      'Des nombres différents de groupes égaux donnent des groupes de tailles différentes : ce n\'est donc pas pareil.';

  @override
  String get labsFractionsOfASetFbUnequalTrays =>
      'Certains plateaux n\'ont pas le même nombre de jetons : les groupes ne sont pas égaux. Les plateaux différents sont entourés. « Un jeton dans chaque plateau » partage équitablement.';

  @override
  String get labsFractionsOfASetFbUnequalAccepted =>
      'Regarde encore : deux plateaux n\'ont pas le même nombre. Ils sont entourés. Des groupes égaux ont tous la même taille.';

  @override
  String labsFractionsOfASetFbEqualRejected(int size) {
    return 'Chaque plateau a $size jetons : ces groupes sont donc égaux.';
  }

  @override
  String get labsFractionsOfASetNext => 'Suivant';

  @override
  String get labsFractionsOfASetExploreAgain => 'Explorer à nouveau';

  @override
  String get labsFractionsOfASetBack => 'Retour';

  @override
  String get labsFractionsOfASetStepperIncrease => 'Augmenter';

  @override
  String get labsFractionsOfASetStepperDecrease => 'Diminuer';

  @override
  String labsFractionsOfASetHalves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n demis',
      one: 'un demi',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetThirds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tiers',
      one: 'un tiers',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetQuarters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n quarts',
      one: 'un quart',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetFifths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cinquièmes',
      one: 'un cinquième',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetSixths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sixièmes',
      one: 'un sixième',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetEighths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n huitièmes',
      one: 'un huitième',
    );
    return '$_temp0';
  }

  @override
  String labsFractionsOfASetTenths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dixièmes',
      one: 'un dixième',
    );
    return '$_temp0';
  }

  @override
  String get earlyMathsEntryIntro =>
      'Choisis un point de départ agréable. L\'âge n\'est qu\'une suggestion, pas un niveau. Il n\'y a pas de test, et tu peux changer à tout moment.';

  @override
  String get earlyMathsLaneChooserLabel => 'Choisis un point de départ';

  @override
  String get earlyMathsLanePlayTitle => 'Découvrir les maths en jouant';

  @override
  String get earlyMathsLanePlayAges => 'Âge habituel : 4–5 ans';

  @override
  String get earlyMathsLaneKs1Title =>
      'Bases des maths KS1 (programme d\'Angleterre)';

  @override
  String get earlyMathsLaneKs1Ages =>
      'Âge habituel : 5–7 ans · Year 1–2 (Angleterre)';

  @override
  String get earlyMathsLaneNotSureTitle => 'Je ne sais pas encore';

  @override
  String get earlyMathsLaneNotSureSubtitle =>
      'Aucun test nécessaire. Nous te proposerons une première étape en douceur.';

  @override
  String get earlyMathsLaneSwitchNote =>
      'Changer n\'efface jamais ce que ton enfant a déjà fait.';

  @override
  String get earlyMathsActivitiesHeading => 'Activités à essayer';

  @override
  String get earlyMathsNotSureHeading => 'Une première étape en douceur';

  @override
  String get earlyMathsNotSureBody =>
      'Il n\'y a pas de bon ou de mauvais choix. Essaie cette petite activité et vois comment ça se passe. Tu peux choisir un autre point de départ ci-dessus quand tu veux.';

  @override
  String get earlyMathsPandaScope =>
      'Compte 1 à 3 pommes parmi 5, puis dis combien il en reste.';

  @override
  String get earlyMathsAbacusTitle => 'Boulier';

  @override
  String get earlyMathsAbacusScope =>
      'Un outil interactif sur la valeur positionnelle : touche ou fais glisser les perles pour explorer les centaines, les dizaines et les unités.';

  @override
  String get earlyMathsParentHeading => 'Pour les adultes';

  @override
  String get earlyMathsParentCardTitle => 'Activités guidées par un parent';

  @override
  String get earlyMathsParentCardSubtitle =>
      'De courtes activités à faire ensemble. S\'ouvre avec ton code PIN parental.';

  @override
  String earlyMathsParentTitlesLine(String titles) {
    return 'Comprend : $titles';
  }

  @override
  String get accessibilitySettingsSubtitle =>
      'Ajuster pour plus de confort et de lisibilité';

  @override
  String get accessibilityReadingSizeSubtitle =>
      'Choisir une taille de texte confortable';

  @override
  String get accessibilityReadingSizeSmall => 'Petit';

  @override
  String get accessibilityReadingSizeDefault => 'Par défaut';

  @override
  String get accessibilityReadingSizeLarge => 'Grand';

  @override
  String get accessibilityReduceMotionTitle => 'Réduire les animations';

  @override
  String get accessibilityReduceMotionSubtitle =>
      'Limiter au minimum les animations et les transitions';

  @override
  String get accessibilityQuietStudyModeSubtitle =>
      'Inspiré de Nyepi, une tradition balinaise de réflexion, de calme et de concentration — réduit Captain Math et les signaux sonores';

  @override
  String get accessibilitySoundCuesTitle => 'Signaux sonores';

  @override
  String get accessibilitySoundCuesSubtitle =>
      'Sons courts et facultatifs pour les actions des laboratoires interactifs';

  @override
  String onboardingTimeEstimateSeconds(int seconds) {
    return '~$seconds secondes';
  }

  @override
  String get lessonEvidenceNotAssessed => 'Pas encore évalué';

  @override
  String get lessonEvidenceAttempted =>
      'Commencé : pas encore assez d\'éléments';

  @override
  String get lessonEvidenceDeveloping => 'En progression';

  @override
  String get lessonEvidenceThresholdMet => 'Montré jusqu\'ici';

  @override
  String get lessonEvidenceReassessment => 'Nouvel essai nécessaire';

  @override
  String get lessonTypedUnitNotAccepted =>
      'Tape le nombre sans unité, par exemple 12.';

  @override
  String lessonEvidenceThresholdRuleV3(
      int structures, int typed, int sessions, int recentCorrect, int window) {
    return 'Pour « Montré jusqu\'ici », il te faut :\n• au moins $structures types de questions réussis\n• au moins $typed réponse saisie, pas choisie dans une liste\n• des réponses d\'au moins $sessions séances d\'exercice\n• au moins $recentCorrect de tes $window dernières réponses comptées justes\nUne question ne compte que la première fois que tu la vois, et seulement si tu y réponds sans aide.';
  }

  @override
  String lessonEvidenceStructureCounts(int demonstrated, int attempted) {
    return 'Types de questions réussis : $demonstrated sur $attempted essayés';
  }

  @override
  String get lessonEvidenceDetailNotAssessed =>
      'Aucune de tes réponses ne compte encore pour cet objectif.';

  @override
  String lessonEvidenceDetailAttempted(int attempted, int required) {
    return 'Tes réponses comptées couvrent $attempted des $required types de questions nécessaires.';
  }

  @override
  String get lessonEvidenceDetailDeveloping =>
      'Certains types de questions doivent encore être réussis du premier coup.';

  @override
  String lessonEvidenceDetailThresholdMet(int structures, int sessions) {
    return 'Tu as réussi $structures types de questions différents du premier coup, sur $sessions séances. C\'est un bilan de tes réponses jusqu\'ici, pas une note finale.';
  }

  @override
  String get lessonEvidenceDetailReassessment =>
      'À cause d\'une réponse plus récente ou d\'une question modifiée, tu dois le montrer à nouveau avec de nouvelles questions.';

  @override
  String get lessonEvidenceAvailableNow =>
      'De nouvelles questions sont prêtes pour cet objectif.';

  @override
  String get lessonEvidenceAvailableNextSession =>
      'De nouvelles questions seront prêtes la prochaine fois que tu t\'exerces.';

  @override
  String get lessonEvidenceNoneRemaining =>
      'Il n\'y a pas encore de nouvelles questions pour cet objectif. Tu peux quand même t\'exercer, mais ce statut ne changera pas avant l\'ajout de nouvelles questions.';

  @override
  String lessonEvidenceBankHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count réponses antérieures à des questions d\'exercice sont conservées dans ton historique. Elles ne comptent pas pour cet objectif.',
      one:
          '1 réponse antérieure à des questions d\'exercice est conservée dans ton historique. Elle ne compte pas pour cet objectif.',
    );
    return '$_temp0';
  }

  @override
  String get lessonEvidenceRatioFoundationsExcluded =>
      'L\'activité Ratio Foundations est affichée dans Ratio Foundations et ne compte pas encore ici.';

  @override
  String get lessonEvidenceNoticeTitle =>
      'Nous avons modifié la façon dont cette leçon vérifie tes progrès.';

  @override
  String get lessonEvidenceNoticeBody =>
      'Toutes tes réponses sont conservées. Certains statuts ont été recalculés selon les nouvelles règles :';

  @override
  String lessonEvidenceNoticeChange(
      String objective, String before, String after) {
    return '$objective : avant $before, maintenant $after.';
  }

  @override
  String get lessonEvidenceNoticeWhy =>
      'Pourquoi : chaque type de question demande maintenant sa propre bonne réponse, et les réponses venant d\'autres activités ne comptent plus ici.';

  @override
  String get lessonEvidenceNoticeWhatChanged => 'Qu\'est-ce qui a changé ?';

  @override
  String get lessonEvidenceNoticeChangeLogV3 =>
      'Chaque objectif demande maintenant différents types de questions, pas seulement différentes questions.\nUne question ne compte que la première fois que tu la vois, et seulement sans aide.\nAprès une réponse fausse, une nouvelle question lors d\'une séance ultérieure peut compter.\nL\'activité Ratio Foundations et les anciennes questions sur les perles ne comptent plus ici.';

  @override
  String get lessonEvidenceNoticeDismiss => 'Compris';

  @override
  String get lessonPracticeOnlySession =>
      'Séance d\'exercice : ces questions ne comptent pour aucun objectif.';

  @override
  String get lessonTypedSignedIntegerHint =>
      'Tape un nombre entier. Il peut être négatif, par exemple −3, ou égal à 0.';

  @override
  String get lessonTypedInvalidSignedInteger =>
      'Nous ne pouvons pas lire cela comme un nombre. Tape des chiffres, avec un signe moins devant si le nombre est négatif, par exemple −3.';

  @override
  String get lessonTypedMakeNegative => 'Rendre négatif';

  @override
  String get lessonTypedMakePositive => 'Rendre positif';

  @override
  String get lessonObjectiveSupporting =>
      'Notion d\'appui : expliquée ici, mais pas évaluée séparément.';

  @override
  String get lessonNoQuestionsYet =>
      'Cette leçon n\'a pas encore de questions : aucun de ses objectifs n\'est donc évalué. Lire la leçon ou utiliser une activité ne compte pas comme preuve.';

  @override
  String get lessonHubCardReasonNoQuestions =>
      'Explications et exemples résolus (pas encore de questions)';

  @override
  String get lessonFinishLesson => 'Terminer la leçon';

  @override
  String lessonTypedWrongVariable(String letter) {
    return 'Cette question utilise la lettre $letter. Tape seulement le nombre, ou $letter = et le nombre, par exemple $letter = −3.';
  }

  @override
  String get lessonTypedNoLetterNeeded =>
      'Tape seulement le nombre, sans lettre ni signe égal, par exemple −3.';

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
