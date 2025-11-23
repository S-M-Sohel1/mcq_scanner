import '../provider/history_provider.dart';
import '../../../commons/services/history_storage_service.dart';

class HistoryController {
  final HistoryProvider provider;
  final HistoryStorageService _storageService = HistoryStorageService();

  HistoryController(this.provider);

  Future<void> loadHistory() async {
    provider.setLoading(true);
    provider.setError(null);
    try {
      final history = await _storageService.getAllHistory();
      provider.setHistory(history);
    } catch (e) {
      provider.setError(e.toString());
    } finally {
      provider.setLoading(false);
    }
  }

  Future<void> deleteHistory(String id) async {
    try {
      await _storageService.deleteHistory(id);
      await loadHistory();
    } catch (e) {
      provider.setError(e.toString());
    }
  }

  Future<void> clearAllHistory() async {
    try {
      final history = provider.history;
      for (var item in history) {
        await _storageService.deleteHistory(item.id);
      }
      provider.setHistory([]);
    } catch (e) {
      provider.setError(e.toString());
    }
  }
}
