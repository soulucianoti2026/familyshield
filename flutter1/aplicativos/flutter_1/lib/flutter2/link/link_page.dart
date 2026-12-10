import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../core/models.dart';
import '../../integration/flutter2_contract.dart';
import '../../ui/design.dart';
import 'controller/link_controller.dart';

class LinkPage extends StatefulWidget {
  const LinkPage({
    super.key,
    required this.repository,
    required this.analysis,
    required this.integration,
  });
  final LocalRepository repository;
  final MessageAnalysis analysis;
  final Flutter2Integration integration;
  @override
  State<LinkPage> createState() => _LinkPageState();
}

class _LinkPageState extends State<LinkPage> {
  late final controller = LinkController(widget.analysis);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    back: 'Análise do link',
    bottom: widget.integration.navigation(context, widget.repository),
    children: [
      panel(
        [
          badge(
            '${widget.analysis.level}  •  ${widget.analysis.score}/100',
            danger: widget.analysis.score >= 70,
          ),
          title(
            controller.links.isEmpty
                ? 'Nenhum link identificado.'
                : 'Não abra antes de confirmar.',
            size: 27,
          ),
          const Text(
            'A análise é local. Não acessamos o endereço nem confirmamos que o destino seja oficial.',
            style: TextStyle(fontSize: 15),
          ),
        ],
        color: blush,
        padding: 20,
        gap: 10,
      ),
      panel([
        label(
          widget.analysis.source == 'simulação'
              ? 'WHATSAPP · SIMULAÇÃO'
              : widget.analysis.source.startsWith('WhatsApp')
              ? '${widget.analysis.source.toUpperCase()} · NOTIFICAÇÃO'
              : 'MENSAGEM ANALISADA',
          color: muted,
        ),
        Text(
          '“${widget.analysis.message}”',
          style: const TextStyle(fontSize: 17, color: navy),
        ),
        for (final link in controller.links)
          panel(
            [
              SelectableText(
                link,
                style: const TextStyle(
                  color: red,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
            color: blush,
            padding: 12,
          ),
        const Text(
          'Endereços exibidos apenas para conferência. Não abra links suspeitos.',
          style: TextStyle(fontSize: 12),
        ),
      ]),
      title('Por que merece atenção?', size: 20),
      panel([
        for (final signal in controller.signals)
          Text(signal, style: const TextStyle(fontSize: 15, color: red)),
      ]),
      panel([
        title('Confirme por um caminho diferente', size: 17, color: teal),
        const Text(
          'Abra o aplicativo oficial da empresa ou órgão público, ou digite o site que você já conhece. Não use contatos enviados na mensagem.',
          style: TextStyle(fontSize: 15),
        ),
      ], color: mint),
      FilledButton(
        onPressed: () => widget.integration.open(
          context,
          widget.repository,
          Flutter2Request(
            Flutter2Screen.questionnaire,
            analysisId: widget.analysis.id,
          ),
        ),
        child: const Text('Verificar o pedido passo a passo'),
      ),
      const Text(
        'Um link não sinalizado também pode ser perigoso.',
        style: TextStyle(fontSize: 12),
      ),
    ],
  );
}
