import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';
import '../../../core/models.dart';
import '../../../core/risk_engine.dart';

class HomeController extends BaseController {
  HomeController(this.repository);
  final LocalRepository repository;
  final engine = RiskEngine();
  Future<MessageAnalysis?> analyze(String message, {bool demo = false}) async {
    if (message.trim().isEmpty) {
      error = 'Digite uma mensagem para analisar.';
      notifyListeners();
      return null;
    }
    final result = engine.analyze(
      message,
      source: demo ? 'simulação' : 'manual',
    );
    return await execute(() => repository.putAnalysis(result)) ? result : null;
  }
}
