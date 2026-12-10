import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../core/questionnaire.dart';
import '../../integration/flutter2_contract.dart';
import '../../ui/design.dart';
import 'controller/guided_verification_controller.dart';

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({
    super.key,
    required this.repository,
    required this.analysisId,
    required this.integration,
  });
  final LocalRepository repository;
  final String analysisId;
  final Flutter2Integration integration;
  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  late final controller = GuidedVerificationController(
    widget.repository,
    widget.analysisId,
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void help() => widget.integration.open(
    context,
    widget.repository,
    Flutter2Request(Flutter2Screen.help, analysisId: widget.analysisId),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final last = controller.answers.entries.isEmpty
          ? null
          : controller.answers.entries.last;
      return AppPage(
        back: 'Verificação guiada',
        bottom: widget.integration.navigation(context, widget.repository),
        children: [
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color:
                          i <
                              (controller.complete
                                  ? 3
                                  : controller.answers.isEmpty
                                  ? 1
                                  : 2)
                          ? teal
                          : const Color(0xffdae3eb),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          label(
            controller.complete
                ? 'VERIFICAÇÃO CONCLUÍDA'
                : '${controller.current}  •  ${controller.answers.length + 1}ª PERGUNTA',
          ),
          title(
            'Vamos conferir\njuntos, ${widget.repository.name.split(' ').first}.',
            size: 29,
          ),
          const Text(
            'Não é preciso decidir sob pressão. Suas respostas ficam salvas e você pode parar a qualquer momento.',
          ),
          if (last != null)
            panel(
              [
                label('✓  ${questions[last.key]!.text}'),
                Text(
                  'Sua resposta: ${last.value ? 'Sim' : 'Não'}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
              color: mint,
              padding: 14,
              gap: 5,
            ),
          if (!controller.complete)
            panel(
              [
                badge('${controller.current}  ·  CONFIRMAÇÃO'),
                title(controller.question!.text, size: 23),
                const Text(
                  'Responda com o que você conseguiu confirmar. Se ainda tiver dúvida, peça ajuda antes de continuar.',
                ),
                FilledButton(
                  key: const Key('answer_yes'),
                  onPressed: controller.busy
                      ? null
                      : () => controller.answer(true),
                  child: const Text('Sim'),
                ),
                OutlinedButton(
                  key: const Key('answer_no'),
                  onPressed: controller.busy
                      ? null
                      : () => controller.answer(false),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  child: const Text('Não'),
                ),
              ],
              padding: 20,
              gap: 14,
            )
          else
            panel([
              badge('FATOR HUMANO · SUAS RESPOSTAS'),
              title(controller.current, size: 23),
              title('${controller.resultScore}/100', size: 38, color: red),
              const Text(
                'O resultado combina sinais da mensagem com suas respostas. Ele não confirma uma fraude nem garante que o pedido seja legítimo.',
              ),
              if (controller.saved)
                const Text(
                  'Resultado salvo no histórico.',
                  style: TextStyle(color: teal, fontWeight: FontWeight.w600),
                ),
              FilledButton(
                onPressed: controller.busy || controller.saved
                    ? null
                    : () => controller.finish(),
                child: Text(controller.busy ? 'Salvando…' : 'Salvar resultado'),
              ),
            ], padding: 20),
          if (controller.answers.isNotEmpty)
            TextButton(
              onPressed: controller.busy ? null : () => controller.back(),
              child: const Text('Rever resposta anterior'),
            ),
          if (controller.error != null) saveError(controller.error),
          panel([
            title('Por que isso protege você?', size: 15),
            const Text(
              'O nome e a foto podem ser copiados. Falar com a pessoa por um contato conhecido ajuda a confirmar quem está falando.',
              style: TextStyle(fontSize: 14),
            ),
          ], color: const Color(0xfffff2d5)),
          TextButton(
            onPressed: controller.busy ? null : help,
            child: const Text('Preciso de ajuda de alguém de confiança'),
          ),
          if (controller.complete)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Voltar à análise'),
            ),
        ],
      );
    },
  );
}
