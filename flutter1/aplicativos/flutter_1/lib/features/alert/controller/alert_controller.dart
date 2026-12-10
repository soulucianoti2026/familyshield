import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';
import '../../../core/models.dart';

class AlertController extends BaseController {
  AlertController(this.repository, this.analysisId);
  final LocalRepository repository;
  final String analysisId;
  MessageAnalysis get analysis =>
      repository.analyses.firstWhere((e) => e.id == analysisId);
}
