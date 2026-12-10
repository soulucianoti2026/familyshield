import '../../../core/base_controller.dart';
import '../../../core/local_repository.dart';
import '../../../core/models.dart';
import '../../../core/questionnaire.dart';
import '../../../core/risk_engine.dart';

/// Reusable business logic for Flutter2 screen 5; no view dependency.
class GuidedVerificationController extends BaseController {
  GuidedVerificationController(this.repository, this.analysisId) {
    final draft = repository.questionnaireDraft;
    final restored = draft['analysisId'] == analysisId
        ? Map<String, bool>.from(draft['answers'] as Map? ?? {})
        : analysis.answers;
    while (questions.containsKey(current) && restored.containsKey(current)) {
      final answer = restored[current]!;
      answers[current] = answer;
      final question = questions[current]!;
      current = answer ? question.yes : question.no;
    }
    saved =
        complete &&
        analysis.outcome == current &&
        analysis.answers.length == answers.length &&
        answers.entries.every(
          (entry) => analysis.answers[entry.key] == entry.value,
        );
  }
  final LocalRepository repository;
  final String analysisId;
  final Map<String, bool> answers = {};
  String current = 'A01';
  bool saved = false;
  bool get complete => !questions.containsKey(current);
  int get resultScore =>
      guidedScore(current, RiskEngine().analyze(analysis.message).score);
  Question? get question => questions[current];
  MessageAnalysis get analysis =>
      repository.analyses.firstWhere((e) => e.id == analysisId);
  Future<bool> answer(bool yes) => execute(() async {
    saved = false;
    if (complete) return;
    final previous = current;
    final q = question!;
    answers[current] = yes;
    current = yes ? q.yes : q.no;
    try {
      await _persist();
    } catch (_) {
      answers.remove(previous);
      current = previous;
      rethrow;
    }
  });
  Future<bool> back() => execute(() async {
    saved = false;
    if (answers.isEmpty) return;
    final previous = current;
    final id = answers.keys.last;
    final value = answers.remove(id)!;
    current = id;
    try {
      await _persist();
    } catch (_) {
      answers[id] = value;
      current = previous;
      rethrow;
    }
  });
  Future<void> _persist() async {
    final previous = repository.questionnaireDraft;
    repository.questionnaireDraft = {
      'analysisId': analysisId,
      'answers': Map.of(answers),
    };
    try {
      await repository.save();
    } catch (_) {
      repository.questionnaireDraft = previous;
      rethrow;
    }
  }

  Future<bool> finish() => execute(() async {
    if (!complete) throw StateError('Questionário não concluído');
    await repository.putAnalysis(
      analysis.verified(answers, current, resultScore),
    );
    saved = true;
  });
}
