import 'package:flutter/material.dart';
import '../../../commons/models/scan_history.dart';

class HistoryProvider extends ChangeNotifier {
  List<ScanHistory> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ScanHistory> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setHistory(List<ScanHistory> history) {
    _history = history;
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
