import 'models.dart';

class RiskEngine {
  static const scenarios = <String, String>{
    'Falso familiar':
        'Pai, sou eu. Troquei de número. Preciso que pague uma conta agora. É urgente!',
    'Falsa central bancária':
        'Sou do banco. Sua conta foi invadida. Transfira seu dinheiro para uma conta segura agora e informe seu token.',
    'Empresa ou entrega':
        'Sua entrega está retida. Pague a taxa em até 10 minutos em https://entrega.example/taxa',
    'Poder Judiciário':
        'Sou do Poder Judiciário. Pague um Pix urgente para liberar o valor do seu processo.',
    'Detran':
        'Detran: sua CNH será suspensa. Pague a multa agora em https://detran.example/pagamento',
    'Receita Federal':
        'Receita Federal: seu CPF será bloqueado. Confirme seus dados e pague uma taxa em https://receita.example/cpf',
  };
  static String normalize(String value) {
    var result = value.toLowerCase();
    const replacements = {
      'á': 'a',
      'à': 'a',
      'ã': 'a',
      'â': 'a',
      'é': 'e',
      'ê': 'e',
      'í': 'i',
      'ó': 'o',
      'ô': 'o',
      'õ': 'o',
      'ú': 'u',
      'ç': 'c',
    };
    replacements.forEach((a, b) => result = result.replaceAll(a, b));
    return result;
  }

  MessageAnalysis analyze(String message, {String source = 'manual'}) {
    final text = normalize(message);
    final signals = <String>[];
    var score = 10;
    void rule(bool found, String reason, int weight) {
      if (found) {
        signals.add(reason);
        score += weight;
      }
    }

    final family = RegExp(r'\b(pai|mae|filho|filha|sou eu)\b').hasMatch(text);
    rule(
      text.contains('troquei de numero') || text.contains('novo numero'),
      'Identidade não confirmada: mudança de número',
      27,
    );
    rule(
      RegExp(r'urgente|agora|rapido|minutos|bloquead|suspens').hasMatch(text),
      'Pressão para agir rapidamente',
      25,
    );
    rule(
      RegExp(r'\bpix\b|pague|pagamento|transfira|taxa|dinheiro').hasMatch(text),
      'Pedido de dinheiro ou pagamento',
      30,
    );
    rule(
      RegExp(r'senha|token|codigo|confirme seus dados').hasMatch(text),
      'Solicitação de dados ou credenciais',
      30,
    );
    rule(
      RegExp(r'https?://|www\.').hasMatch(text),
      'Link recebido: confirme o endereço em um canal oficial',
      15,
    );
    rule(
      RegExp(r'instal|compartilh.*tela|controle.*celular').hasMatch(text),
      'Solicitação de acesso ao celular',
      35,
    );
    rule(
      text.contains('conta segura'),
      'Transferência para suposta conta segura',
      30,
    );
    final category = family
        ? 'Possível falso familiar'
        : text.contains('banco')
        ? 'Possível falsa central bancária'
        : RegExp(r'judiciario|detran|receita federal').hasMatch(text)
        ? 'Possível falsa instituição pública'
        : RegExp(r'empresa|entrega|vendedor').hasMatch(text)
        ? 'Possível cobrança fraudulenta'
        : 'Mensagem a verificar';
    if (signals.isEmpty) {
      signals.add(
        'Informações insuficientes para concluir. Ausência de sinais não garante segurança.',
      );
    }
    final now = DateTime.now();
    return MessageAnalysis(
      id: now.microsecondsSinceEpoch.toString(),
      message: message.trim(),
      category: category,
      score: score.clamp(0, 99),
      signals: signals,
      createdAt: now,
      source: source,
    );
  }
}
