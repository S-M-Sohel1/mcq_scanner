import 'package:flutter/material.dart';
import '../../../commons/models/answer_template.dart';
import 'template_picker_dialog.dart';

class ScanConfigDialog extends StatefulWidget {
  const ScanConfigDialog({super.key});

  @override
  State<ScanConfigDialog> createState() => _ScanConfigDialogState();
}

class _ScanConfigDialogState extends State<ScanConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _numQuestionsController = TextEditingController();
  String _inputMode = 'now'; // 'import', 'now', 'later'
  AnswerTemplate? _selectedTemplate;

  @override
  void dispose() {
    _numQuestionsController.dispose();
    super.dispose();
  }

  Future<void> _pickTemplate() async {
    final template = await showDialog<AnswerTemplate>(
      context: context,
      builder: (context) => const TemplatePickerDialog(),
    );

    if (template != null) {
      setState(() {
        _selectedTemplate = template;
        _numQuestionsController.text = template.questionCount.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Scan Configuration'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _numQuestionsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of Questions',
                  hintText: 'e.g., 10',
                  prefixIcon: Icon(Icons.numbers),
                ),
                enabled: _inputMode != 'import',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of questions';
                  }
                  final num = int.tryParse(value);
                  if (num == null || num <= 0) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Answer input mode:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),

              // Import from template
              RadioListTile<String>(
                title: const Text('Import from template'),
                subtitle: _selectedTemplate != null
                    ? Text('Template: ${_selectedTemplate!.name}')
                    : null,
                value: 'import',
                groupValue: _inputMode,
                onChanged: (value) {
                  setState(() => _inputMode = value!);
                },
                contentPadding: EdgeInsets.zero,
              ),
              if (_inputMode == 'import')
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 8),
                  child: OutlinedButton.icon(
                    onPressed: _pickTemplate,
                    icon: const Icon(Icons.folder_open),
                    label: Text(
                      _selectedTemplate == null
                          ? 'Choose Template'
                          : 'Change Template',
                    ),
                  ),
                ),

              // Input now
              RadioListTile<String>(
                title: const Text('Input answers now'),
                value: 'now',
                groupValue: _inputMode,
                onChanged: (value) {
                  setState(() => _inputMode = value!);
                },
                contentPadding: EdgeInsets.zero,
              ),

              // Input later
              RadioListTile<String>(
                title: const Text('Input answers later'),
                value: 'later',
                groupValue: _inputMode,
                onChanged: (value) {
                  setState(() => _inputMode = value!);
                },
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // Validate import mode
              if (_inputMode == 'import' && _selectedTemplate == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please select a template'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              Navigator.of(context).pop({
                'numQuestions': int.parse(_numQuestionsController.text),
                'inputMode': _inputMode,
                'importedAnswers': _selectedTemplate?.answers,
              });
            }
          },
          child: const Text('CONTINUE'),
        ),
      ],
    );
  }
}
