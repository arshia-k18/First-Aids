/// Scenario model — mirrors backend /scenarios/{id} response
class Scenario {
  final String id;
  final String title;
  final String titleEn;
  final String ageGroup;
  final String? targetCourseId;
  final String initialSituation;
  final String initialSituationEn;
  final List<SceneSafetyHotspot> sceneSafetyHotspots;
  final List<ScenarioAction> availableActions;
  final List<DecisionRule> decisionRules;
  final Map<String, dynamic> scoringCriteria;
  final List<String> learningObjectives;
  final String contentVersion;
  final String approvalStatus;

  Scenario({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.ageGroup,
    this.targetCourseId,
    required this.initialSituation,
    required this.initialSituationEn,
    required this.sceneSafetyHotspots,
    required this.availableActions,
    required this.decisionRules,
    required this.scoringCriteria,
    required this.learningObjectives,
    required this.contentVersion,
    required this.approvalStatus,
  });

  factory Scenario.fromJson(Map<String, dynamic> json) {
    return Scenario(
      id: json['id'] as String,
      title: json['title'] as String,
      titleEn: json['title_en'] as String? ?? '',
      ageGroup: json['age_group'] as String? ?? 'teen',
      targetCourseId: json['target_course_id'] as String?,
      initialSituation: json['initial_situation'] as String,
      initialSituationEn: json['initial_situation_en'] as String? ?? '',
      sceneSafetyHotspots: (json['scene_safety_hotspots'] as List? ?? [])
          .map((e) => SceneSafetyHotspot.fromJson(e as Map<String, dynamic>))
          .toList(),
      availableActions: (json['available_actions'] as List? ?? [])
          .map((e) => ScenarioAction.fromJson(e as Map<String, dynamic>))
          .toList(),
      decisionRules: (json['decision_rules'] as List? ?? [])
          .map((e) => DecisionRule.fromJson(e as Map<String, dynamic>))
          .toList(),
      scoringCriteria: json['scoring_criteria'] as Map<String, dynamic>? ?? {},
      learningObjectives: (json['learning_objectives'] as List? ?? [])
          .cast<String>()
          .toList(),
      contentVersion: json['content_version'] as String? ?? 'v1.0',
      approvalStatus: json['approval_status'] as String? ?? 'draft',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'title_en': titleEn,
      'age_group': ageGroup,
      'target_course_id': targetCourseId,
      'initial_situation': initialSituation,
      'initial_situation_en': initialSituationEn,
      'scene_safety_hotspots': sceneSafetyHotspots.map((e) => e.toJson()).toList(),
      'available_actions': availableActions.map((e) => e.toJson()).toList(),
      'decision_rules': decisionRules.map((e) => e.toJson()).toList(),
      'scoring_criteria': scoringCriteria,
      'learning_objectives': learningObjectives,
      'content_version': contentVersion,
      'approval_status': approvalStatus,
    };
  }
}

/// Scene safety hotspot (tap zone on the emergency image)
class SceneSafetyHotspot {
  final String id;
  final String label;
  final String labelEn;
  final double x;
  final double y;

  SceneSafetyHotspot({
    required this.id,
    required this.label,
    required this.labelEn,
    required this.x,
    required this.y,
  });

  factory SceneSafetyHotspot.fromJson(Map<String, dynamic> json) {
    return SceneSafetyHotspot(
      id: json['id'] as String,
      label: json['label'] as String,
      labelEn: json['label_en'] as String? ?? '',
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'label_en': labelEn,
      'x': x,
      'y': y,
    };
  }
}

/// Available action in a scenario node
class ScenarioAction {
  final String id;
  final String text;
  final String textEn;
  final String leadsToNode;
  final int order;

  ScenarioAction({
    required this.id,
    required this.text,
    required this.textEn,
    required this.leadsToNode,
    required this.order,
  });

  factory ScenarioAction.fromJson(Map<String, dynamic> json) {
    return ScenarioAction(
      id: json['id'] as String,
      text: json['text'] as String,
      textEn: json['text_en'] as String? ?? '',
      leadsToNode: json['leads_to_node'] as String,
      order: json['order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'text_en': textEn,
      'leads_to_node': leadsToNode,
      'order': order,
    };
  }
}

/// Decision rule — branching logic for a chosen action
class DecisionRule {
  final String id;
  final String nextNode;
  final String feedback;
  final String feedbackEn;
  final int scoreDelta;

  DecisionRule({
    required this.id,
    required this.nextNode,
    required this.feedback,
    required this.feedbackEn,
    required this.scoreDelta,
  });

  factory DecisionRule.fromJson(Map<String, dynamic> json) {
    return DecisionRule(
      id: json['id'] as String,
      nextNode: json['next_node'] as String,
      feedback: json['feedback'] as String,
      feedbackEn: json['feedback_en'] as String? ?? '',
      scoreDelta: json['score_delta'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'next_node': nextNode,
      'feedback': feedback,
      'feedback_en': feedbackEn,
      'score_delta': scoreDelta,
    };
  }
}

/// Result of a scenario attempt
class ScenarioAttemptResult {
  final String node;
  final String feedback;
  final String feedbackEn;
  final int score;
  final int stars;
  final int xpAwarded;
  final String? badgeEarned;

  ScenarioAttemptResult({
    required this.node,
    required this.feedback,
    required this.feedbackEn,
    required this.score,
    required this.stars,
    required this.xpAwarded,
    this.badgeEarned,
  });

  factory ScenarioAttemptResult.fromJson(Map<String, dynamic> json) {
    return ScenarioAttemptResult(
      node: json['node'] as String,
      feedback: json['feedback'] as String,
      feedbackEn: json['feedback_en'] as String? ?? '',
      score: json['score'] as int,
      stars: json['stars'] as int,
      xpAwarded: json['xp_awarded'] as int,
      badgeEarned: json['badge_earned'] as String?,
    );
  }
}