import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../core/models.dart';
import '../../core/local_notifications.dart';
import '../../core/risk_engine.dart';
import '../../integration/flutter2_contract.dart';
import '../../ui/design.dart';
import '../alert/alert_page.dart';
import 'controller/home_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.repository,
    required this.integration,
  });
  final LocalRepository repository;
  final Flutter2Integration integration;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final controller = HomeController(widget.repository);
  final message = TextEditingController();
  int get tab => widget.integration.tab.value;
  set tab(int value) => widget.integration.tab.value = value;
  @override
  void dispose() {
    controller.dispose();
    message.dispose();
    super.dispose();
  }

  void openAnalysis(MessageAnalysis result) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => AlertPage(
        repository: widget.repository,
        analysisId: result.id,
        integration: widget.integration,
        onTabSelected: select,
      ),
    ),
  );
  Future<void> analyze(String text, {bool demo = false}) async {
    final result = await controller.analyze(text, demo: demo);
    if (mounted && result != null) openAnalysis(result);
  }

  void select(int index) {
    if (index == 3) {
      widget.integration.open(
        context,
        widget.repository,
        const Flutter2Request(Flutter2Screen.settings),
      );
    } else {
      setState(() => tab = index);
    }
  }

  Future<void> notifyDemo() async {
    if (!widget.repository.alertsEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ative os alertas em Ajustes para testar uma notificação.',
          ),
        ),
      );
      return;
    }
    final sent = await LocalNotifications.showDemo();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sent
                ? 'Alerta de demonstração enviado.'
                : 'Alerta não enviado. Verifique a permissão de notificações no Android.',
          ),
        ),
      );
    }
  }

  Future<void> manual() async {
    message.clear();
    final submitted = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Analisar uma mensagem'),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: message,
            maxLines: 6,
            maxLength: 4000,
            decoration: const InputDecoration(
              hintText: 'Cole a mensagem aqui. Remova informações pessoais.',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, message.text),
            child: const Text('Analisar'),
          ),
        ],
      ),
    );
    if (submitted != null && mounted) await analyze(submitted);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      widget.repository,
      widget.repository.capture,
      controller,
      widget.integration.tab,
    ]),
    builder: (context, _) {
      final repo = widget.repository;
      final recent = repo.analyses.isEmpty ? null : repo.analyses.first;
      final now = DateTime.now();
      final today = repo.analyses
          .where(
            (e) =>
                e.createdAt.year == now.year &&
                e.createdAt.month == now.month &&
                e.createdAt.day == now.day,
          )
          .toList();
      return AppPage(
        bottom: AppNav(onSelect: select, selected: tab),
        children: tab == 1
            ? [
                title('Sua atividade'),
                const Text('Análises salvas neste aparelho.'),
                if (repo.analyses.isEmpty)
                  panel([
                    const Icon(Icons.history, size: 40, color: teal),
                    title('Tudo começa com uma pausa.', size: 20),
                    const Text(
                      'Analise uma mensagem ou simule um exemplo para ver seu histórico aqui.',
                    ),
                  ]),
                for (final item in repo.analyses)
                  InkWell(
                    onTap: () => openAnalysis(item),
                    child: panel([
                      badge(
                        '${item.level} · ${item.score}/100',
                        danger: item.score >= 70,
                      ),
                      title(item.category, size: 18),
                      Text(
                        item.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${item.createdAt.day}/${item.createdAt.month} · ${item.source}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ]),
                  ),
              ]
            : tab == 2
            ? [
                title('Aprenda com calma.'),
                const Text(
                  'Uma mensagem pode imitar alguém conhecido. Confirme o pedido por um caminho independente.',
                ),
                for (final item in const <String, String>{
                  'Família e amigos':
                      'Se disserem que trocaram de número, ligue para o número que você já tinha salvo. Não use apenas a foto como confirmação.',
                  'Bancos':
                      'Não compartilhe senhas, tokens ou códigos. Abra o aplicativo do banco por conta própria e use o atendimento indicado nele.',
                  'Empresas e entregas':
                      'Confira pedidos no aplicativo ou site que você já conhece. Não abra links enviados para pagar taxas inesperadas.',
                  'Poder Judiciário, Detran e Receita Federal':
                      'A menção a um órgão público não confirma a origem. Consulte o portal oficial por um caminho independente antes de fornecer dados ou pagar.',
                  'Palavra chave familiar':
                      'Combine uma contra-senha fora da conversa suspeita. Ao pedir a palavra, nunca revele a resposta. Mesmo uma resposta correta não garante que o pedido seja legítimo.',
                }.entries)
                  panel([
                    title(item.key, size: 20),
                    Text(item.value),
                  ], color: mint),
              ]
            : [
                Row(
                  children: [
                    Expanded(child: title('Family Shield', size: 21)),
                    badge('MVP'),
                  ],
                ),
                title('Olá, ${repo.name.split(' ').first} 👋', size: 28),
                panel(
                  [
                    badge(
                      repo.capture.active
                          ? '✓  CAPTURA ATIVA'
                          : '✓  ANÁLISE LOCAL',
                    ),
                    title(
                      'Uma pausa pode\nevitar um golpe.',
                      size: 25,
                      color: Colors.white,
                    ),
                    const Text(
                      'Analise mensagens neste aparelho. Ative a captura do WhatsApp nas configurações.',
                      style: TextStyle(color: Color(0xffc4d0e1), fontSize: 15),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: stack([
                            title(
                              '${today.length}',
                              size: 28,
                              color: Colors.white,
                            ),
                            const Text(
                              'análises hoje',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xffc4d0e1),
                              ),
                            ),
                          ]),
                        ),
                        Expanded(
                          child: stack([
                            title(
                              '${today.where((e) => e.score >= 70).length}',
                              size: 28,
                              color: const Color(0xff60dfe8),
                            ),
                            const Text(
                              'pedidos de atenção',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xffc4d0e1),
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ),
                  ],
                  color: dark,
                  padding: 20,
                ),
                InkWell(
                  onTap: controller.busy
                      ? null
                      : () => recent == null
                            ? analyze(
                                RiskEngine.scenarios.values.first,
                                demo: true,
                              )
                            : openAnalysis(recent),
                  borderRadius: BorderRadius.circular(16),
                  child: panel([
                    badge(
                      recent == null
                          ? 'EXEMPLO · FALSO FAMILIAR'
                          : recent.level,
                      danger: recent == null || recent.score >= 70,
                    ),
                    title(
                      recent?.category ?? 'Alguém diz ser seu filho',
                      size: 19,
                    ),
                    Text(
                      recent == null
                          ? 'Número desconhecido + pedido urgente de dinheiro. Confira antes de pagar.'
                          : recent.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Text(
                      'Ver análise e receber orientação  →',
                      style: TextStyle(
                        color: red,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ], color: blush),
                ),
                panel([
                  title('Recebeu algo estranho?', size: 18),
                  const Text(
                    'Cole ou descreva a mensagem. Remova nomes, telefones e dados bancários.',
                    style: TextStyle(fontSize: 14),
                  ),
                  TextButton(
                    onPressed: controller.busy ? null : manual,
                    child: const Text('Analisar uma mensagem'),
                  ),
                ]),
                InkWell(
                  onTap: () => setState(() => tab = 2),
                  child: panel([
                    label('APRENDA EM 1 MINUTO'),
                    title('“Troquei de número. Sou eu!”', size: 17),
                    const Text(
                      'Veja como confirmar uma identidade  →',
                      style: TextStyle(color: teal, fontSize: 14),
                    ),
                  ], color: mint),
                ),
                title('Simular uma mensagem', size: 20),
                const Text(
                  'Exemplos fictícios para a apresentação do MVP.',
                  style: TextStyle(fontSize: 14),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final scenario in RiskEngine.scenarios.entries)
                      ActionChip(
                        label: Text(scenario.key),
                        onPressed: controller.busy
                            ? null
                            : () => analyze(scenario.value, demo: true),
                      ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: notifyDemo,
                  icon: const Icon(Icons.notifications_outlined),
                    label: const Text('Testar alerta com sirene'),
                ),
                saveError(controller.error),
                Text(
                  repo.capture.description,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
      );
    },
  );
}
