import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_history.dart';

class HistoryStorageService {
  static const String _historyKey = 'scan_history';

  // Save a new scan result
  Future<void> saveHistory(ScanHistory history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final histories = await getAllHistory();
      histories.add(history);

      final jsonList = histories.map((h) => h.toJson()).toList();
      await prefs.setString(_historyKey, json.encode(jsonList));
    } catch (e) {
      print('Error saving history: $e');
      rethrow;
    }
  }

  // Get all saved history (sorted by date, newest first)
  Future<List<ScanHistory>> getAllHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_historyKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = json.decode(jsonString);
      final histories = jsonList
          .map((json) => ScanHistory.fromJson(json))
          .toList();

      // Sort by date, newest first
      histories.sort((a, b) => b.scanDate.compareTo(a.scanDate));

      return histories;
    } catch (e) {
      print('Error loading history: $e');
      return [];
    }
  }

  // Delete a history entry
  Future<void> deleteHistory(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final histories = await getAllHistory();

      histories.removeWhere((h) => h.id == id);
      final jsonList = histories.map((h) => h.toJson()).toList();
      await prefs.setString(_historyKey, json.encode(jsonList));
    } catch (e) {
      print('Error deleting history: $e');
      rethrow;
    }
  }

  // Get a history entry by ID
  Future<ScanHistory?> getHistoryById(String id) async {
    try {
      final histories = await getAllHistory();
      return histories.firstWhere((h) => h.id == id);
    } catch (e) {
      print('Error getting history by ID: $e');
      return null;
    }
  }
}
