import '../provider/profile_provider.dart';

import '../../../commons/services/template_storage_service.dart';
import '../../../commons/models/answer_template.dart';

class ProfileController {
  final ProfileProvider provider;
  final TemplateStorageService _storageService = TemplateStorageService();

  ProfileController(this.provider);

  Future<void> loadTemplates() async {
    provider.setLoading(true);
    provider.setError(null);
    try {
      final templates = await _storageService.getAllTemplates();
      provider.setTemplates(templates);
    } catch (e) {
      provider.setError(e.toString());
    } finally {
      provider.setLoading(false);
    }
  }

  Future<void> deleteTemplate(String id) async {
    try {
      await _storageService.deleteTemplate(id);
      await loadTemplates();
    } catch (e) {
      provider.setError(e.toString());
    }
  }

  Future<void> saveTemplate(AnswerTemplate template) async {
    provider.setLoading(true);
    try {
      await _storageService.saveTemplate(template);
      await loadTemplates();
    } catch (e) {
      provider.setError(e.toString());
      rethrow;
    } finally {
      provider.setLoading(false);
    }
  }

  Future<void> updateTemplate(AnswerTemplate template) async {
    provider.setLoading(true);
    try {
      await _storageService.updateTemplate(template);
      await loadTemplates();
    } catch (e) {
      provider.setError(e.toString());
      rethrow;
    } finally {
      provider.setLoading(false);
    }
  }
}
