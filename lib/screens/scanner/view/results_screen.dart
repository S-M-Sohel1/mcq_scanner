import 'package:flutter/material.dart';
import '../../../commons/constants/app_colors.dart';
import '../../../commons/models/scan_models.dart';
import '../../../commons/models/scan_history.dart';
import '../../../commons/services/history_storage_service.dart';

class ResultsScreen extends StatelessWidget {
  final ComparisonResult result;

  const ResultsScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final percentage = (result.correctCount / result.totalQuestions * 100)
        .round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => _saveResult(context),
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Summary Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Score',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${result.correctCount}/${result.totalQuestions}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$percentage%',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getGrade(percentage),
                    style: TextStyle(
                      fontSize: 16,
                      color: _getGradeColor(percentage),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Results List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: result.questions.length,
                itemBuilder: (context, index) {
                  final question = result.questions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: question.isCorrect
                            ? AppColors.success.withOpacity(0.3)
                            : AppColors.error.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: ListTile(
                      leading: Icon(
                        question.isCorrect ? Icons.check_circle : Icons.cancel,
                        color: question.isCorrect
                            ? AppColors.success
                            : AppColors.error,
                        size: 28,
                      ),
                      title: Text(
                        'Question ${question.questionNumber}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'Scanned: ${question.scannedAnswer} • Correct: ${question.correctAnswer}',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Done button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'DONE',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGrade(int percentage) {
    if (percentage >= 90) return 'Excellent';
    if (percentage >= 75) return 'Good';
    if (percentage >= 60) return 'Fair';
    return 'Needs Improvement';
  }

  Color _getGradeColor(int percentage) {
    if (percentage >= 90) return AppColors.success;
    if (percentage >= 75) return AppColors.info;
    if (percentage >= 60) return AppColors.warning;
    return AppColors.error;
  }

  Future<void> _saveResult(BuildContext context) async {
    final scanName = await showDialog<String>(
      context: context,
      builder: (context) {
        String name = '';
        return AlertDialog(
          title: const Text('Save Scan'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter scan name',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => name = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(name),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (scanName == null || scanName.isEmpty) return;

    final comparisonResults = result.questions.map((q) {
      return ComparisonResultItem(
        questionNumber: q.questionNumber,
        detectedAnswer: q.scannedAnswer,
        correctAnswer: q.correctAnswer,
        isCorrect: q.isCorrect,
        hasError: q.hasError,
        errorReason: q.errorReason,
      );
    }).toList();

    final scanHistory = ScanHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: scanName,
      scanDate: result.timestamp,
      totalQuestions: result.totalQuestions,
      correctCount: result.correctCount,
      detectedAnswers: result.scanResult?.detectedAnswers ?? [],
      correctAnswers: result.correctAnswers ?? [],
      comparisonResults: comparisonResults,
    );

    final historyService = HistoryStorageService();
    await historyService.saveHistory(scanHistory);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Scan saved successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
