class Question {
  const Question(this.text, this.yes, this.no);
  final String text, yes, no;
}

/// Exact branching supplied in the brief. Destinations are question IDs or outcomes.
const questions = <String, Question>{
  'A01': Question(
    'A pessoa pediu dinheiro, Pix ou algum pagamento?',
    'A02',
    'B01',
  ),
  'A02': Question('A pessoa disse ser um familiar ou amigo?', 'A03', 'A06'),
  'A03': Question(
    'Ela está usando um número de telefone diferente?',
    'A04',
    'A05',
  ),
  'A04': Question(
    'Você confirmou que é realmente seu familiar por outro telefone?',
    'A05',
    'Possível falso familiar',
  ),
  'A05': Question(
    'Você confirmou o pedido diretamente com a pessoa?',
    'Pedido a verificar',
    'Possível falso familiar',
  ),
  'A06': Question(
    'A pessoa disse ser funcionário de banco ou instituição financeira?',
    'A07',
    'A10',
  ),
  'A07': Question(
    'Ela disse que existe algum problema com sua conta?',
    'A08',
    'A09',
  ),
  'A08': Question(
    'Ela pediu que você transfira dinheiro para uma conta segura?',
    'Possível falsa central bancária',
    'A09',
  ),
  'A09': Question(
    'Ela pediu sua senha ou algum código de segurança?',
    'Engenharia social bancária',
    'Possível contato fraudulento',
  ),
  'A10': Question(
    'A pessoa disse que representa uma empresa ou vendedor?',
    'A11',
    'A14',
  ),
  'A11': Question(
    'A cobrança ou o pagamento foi inesperado?',
    'A12',
    'Verificar origem da cobrança',
  ),
  'A12': Question(
    'O nome de quem receberá o dinheiro é diferente do esperado?',
    'Possível fraude de pagamento',
    'Verificar origem da cobrança',
  ),
  'A14': Question(
    'A pessoa disse que alguém irá buscar seu cartão bancário?',
    'Falso motoboy',
    'A15',
  ),
  'A15': Question(
    'Ela está pressionando você a fazer o pagamento rapidamente?',
    'Possível engenharia social',
    'Contexto insuficiente',
  ),
  'B01': Question(
    'A pessoa pediu alguma senha ou código recebido no celular?',
    'B02',
    'C01',
  ),
  'B02': Question(
    'Ela pediu o código de confirmação do WhatsApp?',
    'Possível sequestro de conta',
    'B03',
  ),
  'B03': Question(
    'Ela pediu sua senha bancária ou token?',
    'Engenharia social bancária',
    'B04',
  ),
  'B04': Question(
    'Ela pediu dados pessoais ou informações do cartão?',
    'Possível roubo de dados ou phishing',
    'Contexto insuficiente',
  ),
  'C01': Question(
    'A pessoa pediu para você instalar algum aplicativo?',
    'C02',
    'C03',
  ),
  'C02': Question(
    'O aplicativo permite que outra pessoa controle seu celular?',
    'Possível golpe da mão fantasma',
    'Possível instalação maliciosa',
  ),
  'C03': Question(
    'A pessoa pediu para compartilhar a tela do celular?',
    'Possível golpe da mão fantasma',
    'D01',
  ),
  'D01': Question(
    'A pessoa ofereceu um investimento ou empréstimo?',
    'D02',
    'E01',
  ),
  'D02': Question(
    'Ela prometeu lucro garantido ou muito acima do normal?',
    'Possível falso investimento',
    'D03',
  ),
  'D03': Question(
    'Ela pediu pagamento antecipado para liberar um empréstimo?',
    'Possível falso empréstimo',
    'Contexto insuficiente',
  ),
  'E01': Question(
    'A pessoa enviou algum link para você acessar?',
    'E02',
    'Contexto insuficiente',
  ),
  'E02': Question(
    'O link pede para atualizar sua conta ou confirmar seus dados?',
    'Possível phishing',
    'E03',
  ),
  'E03': Question(
    'O link promete entregar um prêmio ou liberar dinheiro?',
    'Possível página fraudulenta',
    'Contexto insuficiente',
  ),
};

int guidedScore(String outcome, int automaticScore) {
  // Incomplete information never lowers an automatic warning.
  if (outcome == 'Contexto insuficiente') return automaticScore;
  if (outcome == 'Pedido a verificar' ||
      outcome == 'Verificar origem da cobrança') {
    return automaticScore < 40 ? 40 : automaticScore;
  }
  return automaticScore < 85 ? 85 : automaticScore;
}
