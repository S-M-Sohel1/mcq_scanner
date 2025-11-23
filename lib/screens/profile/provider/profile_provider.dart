import 'package:flutter/material.dart';

import '../../../commons/models/answer_template.dart';

class ProfileProvider extends ChangeNotifier {
  List<AnswerTemplate> _templates = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AnswerTemplate> get templates => _templates;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setTemplates(List<AnswerTemplate> templates) {
    _templates = templates;
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }
}
