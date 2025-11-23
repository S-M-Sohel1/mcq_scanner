import 'package:flutter/material.dart';
import '../../../commons/models/scan_history.dart';

class HistoryDetailScreen extends StatelessWidget {
  final ScanHistory history;

  const HistoryDetailScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(history.name)),
      body: Column(
        children: [
          // Score Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.7),
                ],
              ),
            ),
            child: Column(
              children: [
                Text(
                  '${history.correctCount}/${history.totalQuestions}',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${history.scorePercentage.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 24, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  _getGrade(history.scorePercentage),
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(history.scanDate),
                  style: const TextStyle(fontSize: 14, color: Colors.white60),
                ),
              ],
            ),
          ),
          // Questions List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.comparisonResults.length,
              itemBuilder: (context, index) {
                final result = history.comparisonResults[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: result.isCorrect
                          ? Colors.green
                          : Colors.red,
                      child: Icon(
                        result.isCorrect ? Icons.check : Icons.close,
                        color: Colors.white,
                      ),
                    ),
                    title: Text('Question ${result.questionNumber}'),
                    subtitle: Text(
                      'Scanned: ${result.detectedAnswer} | Correct: ${result.correctAnswer}',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getGrade(double percentage) {
    if (percentage >= 90) return 'Excellent!';
    if (percentage >= 80) return 'Very Good!';
    if (percentage >= 70) return 'Good';
    if (percentage >= 60) return 'Fair';
    return 'Needs Improvement';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
