import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../integration/flutter2_contract.dart';
import '../../ui/design.dart';
import 'controller/alert_controller.dart';

class AlertPage extends StatefulWidget {
  const AlertPage({
    super.key,
    required this.repository,
    required this.analysisId,
    required this.integration,
    this.onTabSelected,
  });
  final LocalRepository repository;
  final String analysisId;
  final Flutter2Integration integration;
  final ValueChanged<int>? onTabSelected;
  @override
  State<AlertPage> createState() => _AlertPageState();
}

class _AlertPageState extends State<AlertPage> {
  late final controller = AlertController(widget.repository, widget.analysisId);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void open(Flutter2Screen screen) => widget.integration.open(
    context,
    widget.repository,
    Flutter2Request(screen, analysisId: widget.analysisId),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.repository,
    builder: (context, _) {
      final a = controller.analysis;
      return AppPage(
        back: 'Análise da mensagem',
        bottom: AppNav(
          onSelect: (index) {
            if (index == 3) {
              open(Flutter2Screen.settings);
            } else {
              Navigator.pop(context);
              widget.onTabSelected?.call(index);
            }
          },
        ),
        children: [
          panel(
            [
              badge(a.level, danger: a.score >= 70),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title('${a.score}', size: 42, color: red),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        '/100\nindicador de risco',
                        style: TextStyle(color: red, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
              title(
                a.score >= 70
                    ? 'Não pague por enquanto.'
                    : 'Confirme antes de agir.',
                size: 23,
              ),
              const Text(
                'A análise indica sinais de risco, não confirma uma fraude. O score não é uma probabilidade estatística.',
                style: TextStyle(fontSize: 14),
              ),
            ],
            color: blush,
            padding: 20,
            gap: 10,
          ),
          panel([
            label(
              a.source == 'simulação'
                  ? 'WHATSAPP · SIMULAÇÃO'
                  : a.source.startsWith('WhatsApp')
                  ? '${a.source.toUpperCase()} · NOTIFICAÇÃO'
                  : 'MENSAGEM · ANÁLISE MANUAL',
              color: muted,
            ),
            Text(
              '“${a.message}”',
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${a.createdAt.day}/${a.createdAt.month}/${a.createdAt.year} · ${a.createdAt.hour.toString().padLeft(2, '0')}:${a.createdAt.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 12),
            ),
          ]),
          title('O que chamou atenção', size: 20),
          panel([
            for (var i = 0; i < a.signals.length; i++)
              Text(
                '${(i + 1).toString().padLeft(2, '0')}  ${a.signals[i]}',
                style: const TextStyle(color: red, fontSize: 15, height: 1.5),
              ),
          ], gap: 14),
          if (a.outcome != null)
            panel([title('Verificação humana', size: 18), Text(a.outcome!)]),
          FilledButton(
            onPressed: () => open(Flutter2Screen.questionnaire),
            child: const Text('Verificar com calma  →'),
          ),
          if (RegExp(r'https?://').hasMatch(a.message))
            OutlinedButton(
              onPressed: () => open(Flutter2Screen.suspiciousLink),
              child: const Text('Ver orientação sobre o link'),
            ),
          TextButton(
            onPressed: () => open(Flutter2Screen.help),
            child: const Text('Pedir ajuda a alguém de confiança'),
          ),
          const Text(
            'Não responda nem envie dados antes de confirmar.',
            style: TextStyle(fontSize: 13),
          ),
        ],
      );
    },
  );
}
