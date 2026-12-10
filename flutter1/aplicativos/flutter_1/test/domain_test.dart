import 'package:flutter_test/flutter_test.dart';
import 'package:familyshield/core/questionnaire.dart';
import 'package:familyshield/core/risk_engine.dart';
import 'package:familyshield/integration/keyword_service.dart';
import 'package:familyshield/core/models.dart';

String walk(List<bool> answers) {
  var id = 'A01';
  for (final answer in answers) {
    final q = questions[id]!;
    id = answer ? q.yes : q.no;
  }
  return id;
}

void main() {
  test('falso familiar e passagem pelos cinco grupos', () {
    expect(walk([true, true, true, false]), 'Possível falso familiar');
    expect(
      walk([false, false, false, false, false, false]),
      'Contexto insuficiente',
    );
    expect(walk([false, true, true]), 'Possível sequestro de conta');
    expect(walk([false, false, true, true]), 'Possível golpe da mão fantasma');
    expect(
      walk([false, false, false, false, true, false, true]),
      'Possível falso empréstimo',
    );
  });
  test('todos os caminhos terminam sem ciclos', () {
    void visit(String id, Set<String> seen) {
      if (!questions.containsKey(id)) return;
      expect(seen.contains(id), false);
      final q = questions[id]!;
      visit(q.yes, {...seen, id});
      visit(q.no, {...seen, id});
    }

    visit('A01', {});
    expect(questions.length, 27);
  });
  test('sinais combinados e contexto insuficiente preservam alertas', () {
    final engine = RiskEngine();
    final result = engine.analyze(RiskEngine.scenarios.values.first);
    expect(result.score, 92);
    expect(result.signals.length, 3);
    expect(engine.analyze('Bom dia!').score, 10);
    expect(guidedScore('Contexto insuficiente', 92), 92);
    expect(guidedScore('Possível phishing', 25), 85);
  });
  test('serialização preserva histórico e verificação humana', () {
    final original = RiskEngine()
        .analyze('pague agora')
        .verified({'A01': true}, 'Pedido a verificar', 65);
    final restored = MessageAnalysis.fromJson(original.toJson());
    expect(restored.answers, {'A01': true});
    expect(restored.createdAt, original.createdAt);
    expect(restored.score, 65);
  });
  test('wa.me normaliza número e solicita a palavra sem revelá-la', () {
    final uri = KeywordService.requestUri('(11) 99999-0100');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/5511999990100');
    expect(uri.queryParameters['text'], contains('qual é a palavra chave'));
    expect(
      () => KeywordService.requestUri('javascript:alert(1)'),
      throwsFormatException,
    );
  });
}
