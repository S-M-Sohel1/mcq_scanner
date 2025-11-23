import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../commons/models/answer_template.dart';
import '../controller/profile_controller.dart';
import '../provider/profile_provider.dart';

class TemplateFormScreen extends StatefulWidget {
  final AnswerTemplate? template;

  const TemplateFormScreen({super.key, this.template});

  @override
  State<TemplateFormScreen> createState() => _TemplateFormScreenState();
}

class _TemplateFormScreenState extends State<TemplateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numQuestionsController = TextEditingController();
  late ProfileController _controller;

  List<String?> _answers = [];
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.template != null) {
      _isEditing = true;
      _nameController.text = widget.template!.name;
      _numQuestionsController.text = widget.template!.questionCount.toString();
      _answers = List.from(widget.template!.answers);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<ProfileProvider>(context, listen: false);
      _controller = ProfileController(provider);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numQuestionsController.dispose();
    super.dispose();
  }

  void _generateQuestions() {
    if (_numQuestionsController.text.isEmpty) return;

    final count = int.tryParse(_numQuestionsController.text);
    if (count != null && count > 0 && count <= 200) {
      setState(() {
        // Preserve existing answers if resizing
        final newAnswers = List<String?>.filled(count, null);
        for (int i = 0; i < count && i < _answers.length; i++) {
          newAnswers[i] = _answers[i];
        }
        _answers = newAnswers;
      });
    }
  }

  bool get _allAnswersFilled => _answers.isNotEmpty && !_answers.contains(null);

  Future<void> _saveTemplate() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_allAnswersFilled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all answers'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final template = AnswerTemplate(
      id: _isEditing
          ? widget.template!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      answers: _answers.cast<String>(),
      createdAt: _isEditing ? widget.template!.createdAt : DateTime.now(),
    );

    try {
      if (_isEditing) {
        await _controller.updateTemplate(template);
      } else {
        await _controller.saveTemplate(template);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Template updated' : 'Template saved'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving template: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Template' : 'New Template'),
        actions: [
          TextButton(
            onPressed: _saveTemplate,
            child: const Text('SAVE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header section with template info
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Template Name',
                      hintText: 'e.g., Math Quiz Set 1',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a template name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _numQuestionsController,
                          decoration: const InputDecoration(
                            labelText: 'Number of Questions',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Required';
                            }
                            final num = int.tryParse(value);
                            if (num == null || num < 1 || num > 200) {
                              return '1-200';
                            }
                            return null;
                          },
                          enabled: !_isEditing,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (!_isEditing)
                        ElevatedButton(
                          onPressed: _generateQuestions,
                          child: const Text('GENERATE'),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Answers grid
            Expanded(
              child: _answers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_note,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Enter number of questions and tap GENERATE',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _answers.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Question ${index + 1}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  children: ['A', 'B', 'C', 'D'].map((option) {
                                    final isSelected =
                                        _answers[index] == option;
                                    return ChoiceChip(
                                      label: Text(option),
                                      selected: isSelected,
                                      onSelected: (selected) {
                                        setState(() {
                                          _answers[index] = selected
                                              ? option
                                              : null;
                                        });
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
