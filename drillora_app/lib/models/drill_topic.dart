class DrillTopic {
  const DrillTopic({
    required this.id,
    required this.title,
    required this.phase,
    required this.category,
    required this.summary,
    required this.explanation,
    required this.examples,
    required this.checklistSteps,
    required this.keyPoints,
  });

  final String id;
  final String title;
  final String phase;
  final String category;
  final String summary;
  final String explanation;
  final List<String> examples;
  final List<String> checklistSteps;
  final List<String> keyPoints;

  factory DrillTopic.fromJson(Map<String, dynamic> json) {
    return DrillTopic(
      id: json['id'] as String,
      title: json['title'] as String,
      phase: json['phase'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      explanation: json['explanation'] as String,
      examples: _stringList(json['examples']),
      checklistSteps: _stringList(json['checklistSteps']),
      keyPoints: _stringList(json['keyPoints']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'phase': phase,
      'category': category,
      'summary': summary,
      'explanation': explanation,
      'examples': examples,
      'checklistSteps': checklistSteps,
      'keyPoints': keyPoints,
    };
  }

  DrillTopic copyWith({
    String? id,
    String? title,
    String? phase,
    String? category,
    String? summary,
    String? explanation,
    List<String>? examples,
    List<String>? checklistSteps,
    List<String>? keyPoints,
  }) {
    return DrillTopic(
      id: id ?? this.id,
      title: title ?? this.title,
      phase: phase ?? this.phase,
      category: category ?? this.category,
      summary: summary ?? this.summary,
      explanation: explanation ?? this.explanation,
      examples: examples ?? this.examples,
      checklistSteps: checklistSteps ?? this.checklistSteps,
      keyPoints: keyPoints ?? this.keyPoints,
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value.map((dynamic item) => item.toString()).toList();
    }
    return const <String>[];
  }
}
