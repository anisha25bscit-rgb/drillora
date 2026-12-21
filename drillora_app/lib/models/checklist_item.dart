class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.topicId,
    required this.label,
    this.phase = '',
    this.isDone = false,
  });

  final String id;
  final String topicId;
  final String label;
  final String phase;
  final bool isDone;

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String,
      topicId: json['topicId'] as String,
      label: json['label'] as String,
      phase: json['phase'] as String? ?? '',
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'topicId': topicId,
      'label': label,
      'phase': phase,
      'isDone': isDone,
    };
  }

  ChecklistItem copyWith({
    String? id,
    String? topicId,
    String? label,
    String? phase,
    bool? isDone,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      label: label ?? this.label,
      phase: phase ?? this.phase,
      isDone: isDone ?? this.isDone,
    );
  }
}
