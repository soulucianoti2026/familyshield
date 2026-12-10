import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';
import '../../../integration/keyword_service.dart';

/// Flutter2 screen 8 binds its "Palavra chave" field to this controller.
class SettingsController extends BaseController {
  SettingsController(this.repository);
  final LocalRepository repository;
  Future<bool> saveProfile(String name, String email, String phone) =>
      execute(() async {
        final previous = (repository.name, repository.email, repository.phone);
        repository.name = name.trim();
        repository.email = email.trim();
        repository.phone = phone.trim();
        try {
          await repository.save();
        } catch (_) {
          repository.name = previous.$1;
          repository.email = previous.$2;
          repository.phone = previous.$3;
          rethrow;
        }
      });
  Future<bool> setAlerts(bool value) => execute(() async {
    final previous = repository.alertsEnabled;
    repository.alertsEnabled = value;
    try {
      await repository.capture.setAlerts(value);
      await repository.save();
    } catch (_) {
      repository.alertsEnabled = previous;
      await repository.capture.setAlerts(previous);
      rethrow;
    }
  });
  Future<bool> setAutomaticHelp(bool value) => execute(() async {
    final previous = repository.automaticHelp;
    repository.automaticHelp = value;
    try {
      await repository.save();
    } catch (_) {
      repository.automaticHelp = previous;
      rethrow;
    }
  });
  Future<bool> clearHistory() => execute(() async {
    final previous = repository.analyses;
    final draft = repository.questionnaireDraft;
    repository.analyses = [];
    repository.questionnaireDraft = {};
    try {
      await repository.save();
    } catch (_) {
      repository.analyses = previous;
      repository.questionnaireDraft = draft;
      rethrow;
    }
  });
  Future<bool> saveKeyword(String value) => execute(() async {
    if (value.trim().length < 3 || value.trim().length > 80) {
      throw ArgumentError('Use de 3 a 80 caracteres.');
    }
    final previous = repository.keyword;
    repository.keyword = value.trim();
    try {
      await repository.save();
    } catch (_) {
      repository.keyword = previous;
      rethrow;
    }
  });
  Future<bool> requestKeyword(String phone) => execute(() async {
    if (repository.keyword.isEmpty) {
      throw StateError('Configure a palavra chave primeiro.');
    }
    if (!await KeywordService.openRequest(phone)) {
      throw StateError('Não foi possível abrir o WhatsApp.');
    }
  });
}
