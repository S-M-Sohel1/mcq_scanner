import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../commons/constants/app_colors.dart';
import '../controller/scanner_controller.dart';
import '../provider/scanner_provider.dart';
import 'scan_config_dialog.dart';
import 'answer_input_screen.dart';
import 'results_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  late ScannerController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ScannerProvider>(context, listen: false);
      _controller = ScannerController(provider);
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    await _controller.pickImage(source);
  }

  Future<void> _startAnalysis() async {
    final provider = Provider.of<ScannerProvider>(context, listen: false);
    if (provider.selectedImage == null) return;

    final config = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const ScanConfigDialog(),
    );

    if (config == null || !mounted) return;

    final numQuestions = config['numQuestions'] as int;
    final inputMode = config['inputMode'] as String;
    final importedAnswers = config['importedAnswers'] as List<String>?;

    List<String>? correctAnswers;

    if (inputMode == 'import') {
      correctAnswers = importedAnswers;
    } else if (inputMode == 'now') {
      correctAnswers = await Navigator.of(context).push<List<String>>(
        MaterialPageRoute(
          builder: (_) => AnswerInputScreen(numQuestions: numQuestions),
        ),
      );
      if (correctAnswers == null || !mounted) return;
    }

    final scanResult = await _controller.analyzeImage(numQuestions);

    if (scanResult == null || !mounted) {
      if (provider.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error analyzing image: ${provider.errorMessage}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    if (inputMode == 'import' && correctAnswers != null) {
      if (scanResult.detectedAnswers.length != correctAnswers.length) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Template mismatch! Expected ${correctAnswers.length} questions, found ${scanResult.detectedAnswers.length}',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
    }

    if (inputMode == 'later') {
      correctAnswers = await Navigator.of(context).push<List<String>>(
        MaterialPageRoute(
          builder: (_) => AnswerInputScreen(numQuestions: numQuestions),
        ),
      );
      if (correctAnswers == null || !mounted) return;
    }

    final comparisonResult = _controller.compareResults(
      scanResult,
      correctAnswers!,
    );

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultsScreen(result: comparisonResult),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ScannerProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Scanner'),
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
          ),
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Image preview or empty state
                  provider.selectedImage == null
                      ? _buildEmptyState()
                      : _buildImagePreview(provider),

                  const SizedBox(height: 24),

                  // Tips section (collapsible)
                  if (provider.selectedImage == null) _buildTipsSection(),

                  // Action buttons
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: provider.isLoading
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                              color: AppColors.primaryBlue,
                              width: 1.5,
                            ),
                            foregroundColor: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: provider.isLoading
                              ? null
                              : () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Camera'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Analyze button (only when image selected)
                  if (provider.selectedImage != null) ...[
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: provider.isLoading ? null : _startAnalysis,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                      ),
                      child: provider.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'ANALYZE SHEET',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.document_scanner_outlined,
            size: 80,
            color: AppColors.primaryBlue.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Select or capture your MCQ sheet',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(ScannerProvider provider) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(provider.selectedImage!, fit: BoxFit.contain),
      ),
    );
  }

  Widget _buildTipsSection() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: ExpansionTile(
        title: const Text(
          'Tips for Best Results',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        children: [
          _buildTipItem(Icons.wb_sunny, 'Use good lighting'),
          _buildTipItem(Icons.crop_free, 'Fit entire sheet in frame'),
          _buildTipItem(Icons.straighten, 'Avoid shadows and glare'),
          _buildTipItem(Icons.camera_enhance, 'Keep camera steady'),
        ],
      ),
    );
  }

  Widget _buildTipItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 12),
          Text(text, style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
