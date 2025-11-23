class AnswerTemplate {
  final String id;
  final String name;
  final List<String> answers;
  final DateTime createdAt;

  AnswerTemplate({
    required this.id,
    required this.name,
    required this.answers,
    required this.createdAt,
  });

  int get questionCount => answers.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'answers': answers,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AnswerTemplate.fromJson(Map<String, dynamic> json) {
    return AnswerTemplate(
      id: json['id'],
      name: json['name'],
      answers: List<String>.from(json['answers']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  // Create a copy with updated fields
  AnswerTemplate copyWith({
    String? id,
    String? name,
    List<String>? answers,
    DateTime? createdAt,
  }) {
    return AnswerTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      answers: answers ?? this.answers,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
