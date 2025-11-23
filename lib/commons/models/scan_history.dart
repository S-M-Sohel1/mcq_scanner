import '../models/scan_models.dart';

class ComparisonResultItem {
  final int questionNumber;
  final String detectedAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final bool hasError;
  final String? errorReason;

  ComparisonResultItem({
    required this.questionNumber,
    required this.detectedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    this.hasError = false,
    this.errorReason,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionNumber': questionNumber,
      'detectedAnswer': detectedAnswer,
      'correctAnswer': correctAnswer,
      'isCorrect': isCorrect,
      'hasError': hasError,
      'errorReason': errorReason,
    };
  }

  factory ComparisonResultItem.fromJson(Map<String, dynamic> json) {
    return ComparisonResultItem(
      questionNumber: json['questionNumber'],
      detectedAnswer: json['detectedAnswer'],
      correctAnswer: json['correctAnswer'],
      isCorrect: json['isCorrect'],
      hasError: json['hasError'] ?? false,
      errorReason: json['errorReason'],
    );
  }
}

class ScanHistory {
  final String id;
  final String name;
  final DateTime scanDate;
  final int totalQuestions;
  final int correctCount;
  final List<DetectedAnswer> detectedAnswers;
  final List<String> correctAnswers;
  final List<ComparisonResultItem> comparisonResults;

  ScanHistory({
    required this.id,
    required this.name,
    required this.scanDate,
    required this.totalQuestions,
    required this.correctCount,
    required this.detectedAnswers,
    required this.correctAnswers,
    required this.comparisonResults,
  });

  double get scorePercentage => (correctCount / totalQuestions) * 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'scanDate': scanDate.toIso8601String(),
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'detectedAnswers': detectedAnswers.map((a) => a.toJson()).toList(),
      'correctAnswers': correctAnswers,
      'comparisonResults': comparisonResults.map((r) => r.toJson()).toList(),
    };
  }

  factory ScanHistory.fromJson(Map<String, dynamic> json) {
    return ScanHistory(
      id: json['id'],
      name: json['name'],
      scanDate: DateTime.parse(json['scanDate']),
      totalQuestions: json['totalQuestions'],
      correctCount: json['correctCount'],
      detectedAnswers: (json['detectedAnswers'] as List)
          .map((a) => DetectedAnswer.fromJson(a))
          .toList(),
      correctAnswers: List<String>.from(json['correctAnswers']),
      comparisonResults: (json['comparisonResults'] as List)
          .map((r) => ComparisonResultItem.fromJson(r))
          .toList(),
    );
  }
}
