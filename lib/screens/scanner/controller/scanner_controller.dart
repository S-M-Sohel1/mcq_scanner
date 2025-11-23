import 'package:image_picker/image_picker.dart';
import '../../../commons/services/scanner_service.dart';
import '../../../commons/models/scan_models.dart';
import '../provider/scanner_provider.dart';

class ScannerController {
  final ScannerProvider provider;
  final ScannerService _scannerService = ScannerService();

  ScannerController(this.provider);

  Future<void> pickImage(ImageSource source) async {
    final image = await _scannerService.pickImage(source);
    if (image != null) {
      provider.setSelectedImage(image);
    }
  }

  Future<ScanResult?> analyzeImage(int numQuestions) async {
    if (provider.selectedImage == null) return null;

    provider.setLoading(true);
    provider.setError(null);

    try {
      final result = await _scannerService.analyzeImage(
        provider.selectedImage!,
        numQuestions,
      );
      provider.setLoading(false);
      return result;
    } catch (e) {
      provider.setError(e.toString());
      provider.setLoading(false);
      return null;
    }
  }

  ComparisonResult compareResults(
    ScanResult scanResult,
    List<String> correctAnswers,
  ) {
    final questions = <QuestionComparison>[];
    int correctCount = 0;

    for (int i = 0; i < scanResult.detectedAnswers.length; i++) {
      final detectedAnswer = scanResult.detectedAnswers[i];
      final correct = correctAnswers[i];

      bool isCorrect;
      if (detectedAnswer.hasError) {
        isCorrect = false;
      } else {
        isCorrect =
            detectedAnswer.answer.toUpperCase() == correct.toUpperCase();
      }

      if (isCorrect) correctCount++;

      questions.add(
        QuestionComparison(
          questionNumber: i + 1,
          scannedAnswer: detectedAnswer.answer,
          correctAnswer: correct,
          isCorrect: isCorrect,
          hasError: detectedAnswer.hasError,
          errorReason: detectedAnswer.errorReason,
        ),
      );
    }

    return ComparisonResult(
      questions: questions,
      totalQuestions: scanResult.detectedAnswers.length,
      correctCount: correctCount,
      timestamp: DateTime.now(),
      imagePath: scanResult.imagePath,
      scanResult: scanResult,
      correctAnswers: correctAnswers,
    );
  }
}
