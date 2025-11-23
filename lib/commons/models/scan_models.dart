class DetectedAnswer {
  final String answer;
  final bool hasError;
  final String? errorReason;

  DetectedAnswer({
    required this.answer,
    this.hasError = false,
    this.errorReason,
  });

  Map<String, dynamic> toJson() {
    return {'answer': answer, 'hasError': hasError, 'errorReason': errorReason};
  }

  factory DetectedAnswer.fromJson(Map<String, dynamic> json) {
    return DetectedAnswer(
      answer: json['answer'],
      hasError: json['hasError'] ?? false,
      errorReason: json['errorReason'],
    );
  }
}

class ScanResult {
  final List<DetectedAnswer> detectedAnswers;
  final DateTime timestamp;
  final String? imagePath;

  ScanResult({
    required this.detectedAnswers,
    required this.timestamp,
    this.imagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'detectedAnswers': detectedAnswers.map((a) => a.toJson()).toList(),
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      detectedAnswers: (json['detectedAnswers'] as List)
          .map((a) => DetectedAnswer.fromJson(a))
          .toList(),
      timestamp: DateTime.parse(json['timestamp']),
      imagePath: json['imagePath'],
    );
  }
}

class ComparisonResult {
  final List<QuestionComparison> questions;
  final int totalQuestions;
  final int correctCount;
  final DateTime timestamp;
  final String? imagePath;
  final ScanResult? scanResult; // Original scan result
  final List<String>? correctAnswers; // Correct answers used for comparison

  ComparisonResult({
    required this.questions,
    required this.totalQuestions,
    required this.correctCount,
    required this.timestamp,
    this.imagePath,
    this.scanResult,
    this.correctAnswers,
  });

  double get percentage => (correctCount / totalQuestions) * 100;

  Map<String, dynamic> toJson() {
    return {
      'questions': questions.map((q) => q.toJson()).toList(),
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'scanResult': scanResult?.toJson(),
      'correctAnswers': correctAnswers,
    };
  }

  factory ComparisonResult.fromJson(Map<String, dynamic> json) {
    return ComparisonResult(
      questions: (json['questions'] as List)
          .map((q) => QuestionComparison.fromJson(q))
          .toList(),
      totalQuestions: json['totalQuestions'],
      correctCount: json['correctCount'],
      timestamp: DateTime.parse(json['timestamp']),
      imagePath: json['imagePath'],
      scanResult: json['scanResult'] != null
          ? ScanResult.fromJson(json['scanResult'])
          : null,
      correctAnswers: json['correctAnswers'] != null
          ? List<String>.from(json['correctAnswers'])
          : null,
    );
  }
}

class QuestionComparison {
  final int questionNumber;
  final String scannedAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final bool hasError;
  final String? errorReason;

  QuestionComparison({
    required this.questionNumber,
    required this.scannedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    this.hasError = false,
    this.errorReason,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionNumber': questionNumber,
      'scannedAnswer': scannedAnswer,
      'correctAnswer': correctAnswer,
      'isCorrect': isCorrect,
      'hasError': hasError,
      'errorReason': errorReason,
    };
  }

  factory QuestionComparison.fromJson(Map<String, dynamic> json) {
    return QuestionComparison(
      questionNumber: json['questionNumber'],
      scannedAnswer: json['scannedAnswer'],
      correctAnswer: json['correctAnswer'],
      isCorrect: json['isCorrect'],
      hasError: json['hasError'] ?? false,
      errorReason: json['errorReason'],
    );
  }
}
