import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../ui/design.dart';
import 'controller/registration_controller.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({
    super.key,
    required this.repository,
    required this.onContinue,
  });
  final LocalRepository repository;
  final VoidCallback onContinue;
  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final form = GlobalKey<FormState>();
  late final controller = RegistrationController(widget.repository);
  late final name = TextEditingController(text: widget.repository.name);
  late final email = TextEditingController(text: widget.repository.email);
  late final phone = TextEditingController(text: widget.repository.phone);
  @override
  void dispose() {
    controller.dispose();
    name.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => AppPage(
      bottom: privacyFooter,
      children: [
        brand(),
        title('Mais calma.\nMais proteção.'),
        const Text(
          'Vamos começar com o essencial para cuidar de você e de quem você confia.',
        ),
        Row(
          children: [
            Expanded(child: label('01  SEUS DADOS')),
            Expanded(child: label('02  CONTATOS', color: muted)),
          ],
        ),
        Form(
          key: form,
          child: stack([
            AppField(
              'Como você se chama?',
              name,
              validator: RegistrationController.requiredName,
            ),
            AppField(
              'Seu e-mail',
              email,
              type: TextInputType.emailAddress,
              validator: RegistrationController.validEmail,
            ),
            AppField(
              'Seu celular',
              phone,
              type: TextInputType.phone,
              validator: RegistrationController.validPhone,
            ),
          ], gap: 20),
        ),
        panel(
          [
            label('Você está no controle'),
            const Text(
              'Seus dados ficam neste aparelho. Este MVP não solicita cartão nem realiza cobranças.',
              style: TextStyle(fontSize: 13),
            ),
          ],
          color: mint,
          padding: 14,
          gap: 6,
        ),
        saveError(controller.error),
        FilledButton(
          onPressed: controller.busy
              ? null
              : () async {
                  if (form.currentState!.validate() &&
                      await controller.save(
                        name.text,
                        email.text,
                        phone.text,
                      ) &&
                      mounted) {
                    widget.onContinue();
                  }
                },
          child: Text(
            controller.busy ? 'Salvando…' : 'Continuar para contatos',
          ),
        ),
        TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Privacidade do MVP'),
              content: const Text(
                'Cadastro, contatos e análises são armazenados localmente. Não há servidor, cobrança ou envio automático de mensagens. A remoção dos dados do aplicativo ou a desinstalação apaga o cadastro. O indicador é experimental e pode errar.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Entendi'),
                ),
              ],
            ),
          ),
          child: const Text(
            'Conheça o uso dos seus dados',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}
