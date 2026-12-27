import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'canonical_identity_resolver.dart';
import 'learner_profiles_service.dart';
import 'learner_scope_resolver.dart';
import 'local_account_service.dart';
import 'onboarding_profile_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

class SessionQuestionResult {
  final String question;
  final List<String> options;
  final int correctIndex;
  final int selectedIndex;
  final String topic;
  final String explanation;

  /// MI-PRODUCT-23: the pack question id and its canonical curriculum
  /// `topicId` tag, recorded so evidence can be routed to an exact Topic
  /// Drill. Optional and append-only: records written before this field
  /// existed decode with `null`, and a question whose pack row carries no
  /// `topicId` tag stays `null` — such answers are never guessed into a
  /// topic (see `ali_learning_recommendation.dart`).
  final String? questionId;
  final String? topicId;

  const SessionQuestionResult({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.selectedIndex,
    this.topic = '',
    this.explanation = '',
    this.questionId,
    this.topicId,
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'correctIndex': correctIndex,
        'selectedIndex': selectedIndex,
        'topic': topic,
        'explanation': explanation,
        if (questionId != null) 'questionId': questionId,
        if (topicId != null) 'topicId': topicId,
      };

  factory SessionQuestionResult.fromJson(Map<String, dynamic> json) =>
      SessionQuestionResult(
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        correctIndex: json['correctIndex'] as int,
        selectedIndex: json['selectedIndex'] as int,
        topic: json['topic'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
        questionId: _optionalId(json['questionId']),
        topicId: _optionalId(json['topicId']),
      );

  static String? _optionalId(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class PracticeSessionResult {
  final String stage;
  final String? sessionId;
  final String? learnerScopeId;
  final DateTime completedAt;
  final List<SessionQuestionResult> questions;

  const PracticeSessionResult({
    required this.stage,
    this.sessionId,
    this.learnerScopeId,
    required this.completedAt,
    required this.questions,
  });

  Map<String, dynamic> toJson() => {
        'stage': stage,
        if (sessionId != null) 'sessionId': sessionId,
        if (learnerScopeId != null) 'learnerScopeId': learnerScopeId,
        'completedAt': completedAt.toIso8601String(),
        'questions': questions.map((question) => question.toJson()).toList(),
      };

  factory PracticeSessionResult.fromJson(Map<String, dynamic> json) =>
      PracticeSessionResult(
        stage: json['stage'] as String,
        sessionId: json['sessionId'] as String?,
        learnerScopeId: json['learnerScopeId'] as String?,
        completedAt: DateTime.parse(json['completedAt'] as String),
        questions: (json['questions'] as List)
            .map((value) =>
                SessionQuestionResult.fromJson(value as Map<String, dynamic>))
            .toList(),
      );
}

class SessionHistoryService {
  SessionHistoryService._();
  static final instance = SessionHistoryService._();
  static const _key = 'practice_session_history';
  // Historical records are retained; no cross-owner cap evicts saved work.

  final ValueNotifier<int> updates = ValueNotifier(0);
  late final Listenable identityChanges = Listenable.merge([
    OnboardingProfileService.instance.userType,
    LearnerProfilesService.instance.activeLearnerId,
    LearnerProfilesService.instance.profiles,
    LocalAccountService.instance.notifier,
    updates,
  ]);

  // No display names/email addresses: only the existing ownership signals.
  String get identityKey =>
      '${OnboardingProfileService.instance.userType.value}|'
      '${LearnerProfilesService.instance.activeLearnerId.value}|'
      '${LearnerProfilesService.instance.activeLearner?.id}|'
      '${LocalAccountService.instance.state.isSignedIn}';

  String? _scope(SharedPreferences prefs) {
    final role = OnboardingProfileService.instance.userType.value;
    if (isLearnerFacingRole(role)) {
      final learner = LearnerProfilesService.instance.activeLearner;
      return learner == null
          ? null
          : LearnerScopeId.learnerProfile(learner.id).value;
    }
    if (LocalAccountService.instance.state.isSignedIn) {
      final token =
          prefs.getString('continue_learning_local_account_scope_token');
      return token == null || token.isEmpty
          ? null
          : LearnerScopeId.localAccount(token).value;
    }
    return LearnerScopeId.deviceGuest.value;
  }

  /// MI-PRODUCT-23: only the sessions recorded for exactly [learnerScopeId],
  /// newest first. Legacy records with no stored scope are excluded rather
  /// than attributed to whichever learner happens to be active.
  Future<List<PracticeSessionResult>> loadForLearnerScope(
      String learnerScopeId) async {
    final history = await load();
    return history
        .where((session) => session.learnerScopeId == learnerScopeId)
        .toList(growable: false);
  }

  /// Learner-facing reads fail closed. Missing ownership is never inferred
  /// from the current profile, name, stage, timestamps or device guest status.
  /// This read never migrates, deletes or rewrites stored history.
  Future<List<PracticeSessionResult>> load() async {
    final identity = identityKey;
    final prefs = await SharedPreferences.getInstance();
    if (identity != identityKey) return [];
    final scope = _scope(prefs);
    if (scope == null) return [];
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final owned = <PracticeSessionResult>[];
      for (final value in decoded) {
        if (value is! Map<String, dynamic> ||
            value['learnerScopeId'] != scope) {
          continue;
        }
        try {
          final record = PracticeSessionResult.fromJson(value);
          if (!const {'KS2', 'KS3', 'KS4', 'KS5'}.contains(record.stage) ||
              record.questions.any((q) =>
                  q.question.trim().isEmpty ||
                  q.options.length < 2 ||
                  q.correctIndex < 0 ||
                  q.correctIndex >= q.options.length ||
                  q.selectedIndex < 0 ||
                  q.selectedIndex >= q.options.length)) {
            continue;
          }
          owned.add(record);
        } on Object {
          // A malformed record is withheld, not repaired or reassigned.
        }
      }
      return identity == identityKey ? owned : [];
    } on FormatException {
      return [];
    }
  }

  Completer<void>? _pendingWrite;

  Future<void> add(PracticeSessionResult result) async {
    while (_pendingWrite != null) {
      await _pendingWrite!.future;
    }
    final pending = Completer<void>();
    _pendingWrite = pending;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      // Keep every existing record, even unknown/legacy records. A corrupt
      // container refuses the write rather than replacing historical data.
      final history = raw == null ? <dynamic>[] : jsonDecode(raw) as List;
      if (result.sessionId != null &&
          history.any((entry) =>
              entry is Map &&
              entry['sessionId'] == result.sessionId &&
              entry['learnerScopeId'] == result.learnerScopeId)) {
        return;
      }
      history.insert(0, result.toJson());
      await prefs.setString(_key, jsonEncode(history));
      updates.value++;
    } finally {
      _pendingWrite = null;
      pending.complete();
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    updates.value++;
  }
}
