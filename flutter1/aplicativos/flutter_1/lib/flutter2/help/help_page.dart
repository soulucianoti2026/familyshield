import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../features/registration/controller/registration_controller.dart';
import '../../integration/flutter2_contract.dart';
import '../../ui/design.dart';
import 'controller/help_controller.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({
    super.key,
    required this.repository,
    required this.integration,
    this.launcher,
  });
  final LocalRepository repository;
  final Flutter2Integration integration;
  final ExternalLauncher? launcher;
  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> with WidgetsBindingObserver {
  late final controller = HelpController(
    widget.repository,
    launcher: widget.launcher,
  );
  final phone = TextEditingController();
  final form = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.startCountdown();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) controller.cancel();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> settings() async {
    controller.cancel();
    await widget.integration.open(
      context,
      widget.repository,
      const Flutter2Request(Flutter2Screen.settings),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, widget.repository]),
    builder: (context, _) {
      final person = controller.contact;
      return PopScope<void>(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) controller.cancel();
        },
        child: AppPage(
          back: 'Sua rede de confiança',
          bottom: widget.integration.navigation(
            context,
            widget.repository,
            onLeave: controller.cancel,
          ),
          children: [
            title('Na dúvida,\npeça companhia.'),
            const Text(
              'Se não conseguiu confirmar o pedido, não faça o pagamento nem compartilhe dados.',
            ),
            panel([
              title('Uma decisão em pausa', size: 17),
              const Text(
                'Isso não prova um golpe. Uma pessoa de confiança pode ajudar você a verificar.',
                style: TextStyle(fontSize: 14),
              ),
            ], color: const Color(0xfffff2d5)),
            if (person == null)
              panel([
                title('Sua rede começa aqui.', size: 22),
                const Text(
                  'Cadastre uma pessoa de confiança para pedir ajuda.',
                ),
                FilledButton(
                  onPressed: settings,
                  child: const Text('Cadastrar contatos'),
                ),
              ])
            else ...[
              panel(
                [
                  badge(
                    controller.seconds == null
                        ? 'SUA REDE DE CONFIANÇA'
                        : 'AJUDA PROGRAMADA ATIVADA',
                  ),
                  title(
                    'Chame ${person.name.split(' ').first}\npara ajudar você.',
                    size: 24,
                    color: Colors.white,
                  ),
                  if (controller.seconds != null)
                    Row(
                      children: [
                        title(
                          '${controller.seconds} s',
                          size: 38,
                          color: const Color(0xff60dfe8),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'até abrir o discador.\nVocê pode cancelar.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xffc4d0e1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  FilledButton(
                    onPressed: controller.busy ? null : () => controller.call(),
                    child: Text(
                      'Ligar para ${person.name.split(' ').first} agora',
                    ),
                  ),
                  if (controller.seconds != null)
                    FilledButton.tonal(
                      onPressed: controller.cancel,
                      child: const Text('Cancelar contagem'),
                    ),
                  const Text(
                    'O discador será aberto. Você confirma a ligação no celular.',
                    style: TextStyle(color: Color(0xffc4d0e1), fontSize: 12),
                  ),
                ],
                color: dark,
                padding: 20,
                gap: 14,
              ),
              panel([
                label('CONTATO SELECIONADO'),
                title('${person.name}  ·  ${person.relationship}', size: 19),
                Text(person.phone),
                const Text(
                  'Se não atender, tente outro contato cadastrado.',
                  style: TextStyle(fontSize: 13),
                ),
                if (widget.repository.contacts.length > 1)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (
                        var i = 0;
                        i < widget.repository.contacts.length;
                        i++
                      )
                        ChoiceChip(
                          label: Text(widget.repository.contacts[i].name),
                          selected: controller.selected == i,
                          onSelected: controller.busy
                              ? null
                              : (_) => controller.selectContact(i),
                        ),
                    ],
                  ),
              ]),
            ],
            if (controller.error != null) saveError(controller.error),
            if (controller.notice != null)
              Text(controller.notice!, style: const TextStyle(color: teal)),
            title('O que dizer na ligação', size: 19),
            const Text(
              '“Recebi uma mensagem com um pedido inesperado. Pode me ajudar a confirmar quem enviou e se o pedido é verdadeiro?”',
            ),
            panel([
              title('Confirmar a palavra chave', size: 20),
              const Text(
                'Use somente se vocês já combinaram uma palavra pessoalmente. Não revele a resposta. A mensagem será preparada para você revisar e enviar.',
                style: TextStyle(fontSize: 14),
              ),
              if (widget.repository.keyword.isEmpty)
                TextButton(
                  onPressed: settings,
                  child: const Text('Configurar palavra chave'),
                )
              else ...[
                Form(
                  key: form,
                  child: AppField(
                    'Número que enviou a mensagem',
                    phone,
                    type: TextInputType.phone,
                    validator: RegistrationController.validPhone,
                  ),
                ),
                OutlinedButton(
                  onPressed: controller.busy
                      ? null
                      : () {
                          if (form.currentState!.validate()) {
                            controller.cancel();
                            controller.requestKeyword(phone.text);
                          }
                        },
                  child: const Text('Solicitar palavra pelo WhatsApp'),
                ),
              ],
            ], color: mint),
          ],
        ),
      );
    },
  );
}
