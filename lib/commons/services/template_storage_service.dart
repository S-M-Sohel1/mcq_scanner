import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/answer_template.dart';

class TemplateStorageService {
  static const String _templatesKey = 'answer_templates';

  // Save a new template
  Future<void> saveTemplate(AnswerTemplate template) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templates = await getAllTemplates();
      templates.add(template);

      final jsonList = templates.map((t) => t.toJson()).toList();
      await prefs.setString(_templatesKey, json.encode(jsonList));
    } catch (e) {
      print('Error saving template: $e');
      rethrow;
    }
  }

  // Get all saved templates
  Future<List<AnswerTemplate>> getAllTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_templatesKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => AnswerTemplate.fromJson(json)).toList();
    } catch (e) {
      print('Error loading templates: $e');
      return []; // Return empty list on error
    }
  }

  // Update an existing template
  Future<void> updateTemplate(AnswerTemplate template) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templates = await getAllTemplates();

      final index = templates.indexWhere((t) => t.id == template.id);
      if (index != -1) {
        templates[index] = template;
        final jsonList = templates.map((t) => t.toJson()).toList();
        await prefs.setString(_templatesKey, json.encode(jsonList));
      }
    } catch (e) {
      print('Error updating template: $e');
      rethrow;
    }
  }

  // Delete a template
  Future<void> deleteTemplate(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templates = await getAllTemplates();

      templates.removeWhere((t) => t.id == id);
      final jsonList = templates.map((t) => t.toJson()).toList();
      await prefs.setString(_templatesKey, json.encode(jsonList));
    } catch (e) {
      print('Error deleting template: $e');
      rethrow;
    }
  }

  // Get a template by ID
  Future<AnswerTemplate?> getTemplateById(String id) async {
    try {
      final templates = await getAllTemplates();
      return templates.firstWhere((t) => t.id == id);
    } catch (e) {
      print('Error getting template by ID: $e');
      return null;
    }
  }
}
