import 'package:flutter/material.dart';

import '../../core/practice_topic_mapping.dart' show canonicalTopicIds;
import '../../services/lesson_catalog_service.dart';
import '../topics/topic_learning_hub_screen.dart';

/// The Hub topic used when no topic is given and none can be established.
/// It is the Hub route's long-standing default ("General Practice").
const lessonParentFallbackTopicId = 'mixed_review';

/// The topic of [lessonId] from the lesson index (GCSE-F1G).
///
/// Returns [lessonParentFallbackTopicId] when the lesson is not in the
/// index, the index cannot be read, or the row's topic is not one of
/// [canonicalTopicIds]. It never throws. This only chooses which Hub sits
/// under the lesson; whether the lesson itself may be shown is still
/// decided by the lesson screen's availability check.
Future<String> lessonParentTopicId(
  String lessonId, {
  LessonCatalogService? catalog,
}) async {
  try {
    final entries = await (catalog ?? LessonCatalogService.instance).index();
    for (final entry in entries) {
      if (entry.lessonId == lessonId) {
        return canonicalTopicIds.contains(entry.topicId)
            ? entry.topicId
            : lessonParentFallbackTopicId;
      }
    }
  } catch (_) {
    // A missing or malformed index falls back safely below.
  }
  return lessonParentFallbackTopicId;
}

/// The `/topics/hub` page (GCSE-F1G).
///
/// [topicId] is the topic the caller passed (the route's `extra`); when
/// given, the Hub shows it exactly as before. A lesson opened by its own
/// address (`/topics/hub/lesson/:lessonId`: a direct link, or a go()
/// fallback) has no caller topic, so this page looks [lessonId]'s topic up
/// in the lesson index and keeps it. The route builder runs again without
/// `lessonId` once the lesson is popped, so the topic is kept in this
/// page's state, and Back from the lesson returns to that topic's Hub
/// instead of "General Practice". Lessons opened from a Hub are pushed on
/// top of it, which never rebuilds this page, so normal navigation is
/// unchanged.
class TopicHubRoutePage extends StatefulWidget {
  const TopicHubRoutePage({
    super.key,
    this.topicId,
    this.lessonId,
    this.catalog,
  });

  final String? topicId;
  final String? lessonId;

  /// For tests; defaults to [LessonCatalogService.instance].
  final LessonCatalogService? catalog;

  @override
  State<TopicHubRoutePage> createState() => _TopicHubRoutePageState();
}

class _TopicHubRoutePageState extends State<TopicHubRoutePage> {
  /// The topic looked up for a lesson opened by its address, kept for the
  /// life of this page.
  Future<String>? _lessonTopic;

  @override
  void initState() {
    super.initState();
    _lookUpLessonTopic();
  }

  @override
  void didUpdateWidget(TopicHubRoutePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _lookUpLessonTopic();
  }

  void _lookUpLessonTopic() {
    final lessonId = widget.lessonId;
    if (_lessonTopic != null || widget.topicId != null || lessonId == null) {
      return;
    }
    _lessonTopic = lessonParentTopicId(lessonId, catalog: widget.catalog);
  }

  @override
  Widget build(BuildContext context) {
    final given = widget.topicId;
    if (given != null) return TopicLearningHubScreen(topicId: given);
    final lookup = _lessonTopic;
    if (lookup == null) {
      return const TopicLearningHubScreen(
          topicId: lessonParentFallbackTopicId);
    }
    return FutureBuilder<String>(
      future: lookup,
      builder: (context, snapshot) {
        final topicId = snapshot.data;
        // The Hub reads its topic once, so it is not built until the topic
        // is known. This page is beneath the lesson while loading.
        if (topicId == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return TopicLearningHubScreen(topicId: topicId);
      },
    );
  }
}
