import 'dart:io';
import 'package:flutter/material.dart';

class ScannerProvider extends ChangeNotifier {
  File? _selectedImage;
  bool _isLoading = false;
  String? _errorMessage;

  File? get selectedImage => _selectedImage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSelectedImage(File? image) {
    _selectedImage = image;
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
