import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../core/models.dart';
import '../../ui/design.dart';
import '../registration/controller/registration_controller.dart';
import 'controller/contacts_controller.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({
    super.key,
    required this.repository,
    required this.onContinue,
    this.editing = false,
  });
  final LocalRepository repository;
  final VoidCallback onContinue;
  final bool editing;
  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final form = GlobalKey<FormState>();
  late final controller = ContactsController(widget.repository);
  late final fields = List.generate(3, (i) {
    final c = i < widget.repository.contacts.length
        ? widget.repository.contacts[i]
        : null;
    return [
      TextEditingController(text: c?.name),
      TextEditingController(text: c?.relationship),
      TextEditingController(text: c?.phone),
    ];
  });
  late int count = widget.repository.contacts.isEmpty
      ? 1
      : widget.repository.contacts.length;
  @override
  void dispose() {
    controller.dispose();
    for (final group in fields) {
      for (final field in group) {
        field.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => AppPage(
      back: widget.editing ? 'Configurações' : 'Criar minha conta',
      bottom: privacyFooter,
      children: [
        title('Quem pode\najudar você?'),
        const Text(
          'Cadastre até 3 pessoas de confiança. Combine com elas antes de pedir ajuda.',
        ),
        label(
          widget.editing
              ? 'SUA REDE DE CONFIANÇA'
              : 'ETAPA 02 DE 02  •  CONTATOS',
        ),
        Form(
          key: form,
          child: stack([
            for (var i = 0; i < count; i++)
              panel([
                Row(
                  children: [
                    Expanded(
                      child: title(
                        '${i + 1}  ·  ${i == 0 ? 'Contato principal' : 'Contato de confiança'}',
                        size: 16,
                      ),
                    ),
                    if (i > 0)
                      IconButton(
                        tooltip: 'Remover contato',
                        onPressed: () {
                          setState(() {
                            for (var j = i; j < count - 1; j++) {
                              for (var k = 0; k < 3; k++) {
                                fields[j][k].text = fields[j + 1][k].text;
                              }
                            }
                            for (final f in fields[count - 1]) {
                              f.clear();
                            }
                            count--;
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
                AppField(
                  'Nome',
                  fields[i][0],
                  validator: RegistrationController.requiredName,
                ),
                AppField(
                  'Vínculo',
                  fields[i][1],
                  validator: RegistrationController.requiredName,
                ),
                AppField(
                  'Telefone',
                  fields[i][2],
                  type: TextInputType.phone,
                  validator: RegistrationController.validPhone,
                ),
              ]),
          ], gap: 20),
        ),
        if (count < 3)
          OutlinedButton.icon(
            onPressed: () => setState(() => count++),
            icon: const Icon(Icons.add),
            label: Text('${count + 1}  ·  Adicionar contato opcional'),
          ),
        panel([
          label('Ajuda sem tirar sua autonomia'),
          const Text(
            'Você decide quando ligar. Nenhuma ligação ou mensagem será enviada automaticamente.',
            style: TextStyle(fontSize: 14),
          ),
        ], color: mint),
        saveError(controller.error),
        FilledButton(
          onPressed: controller.busy
              ? null
              : () async {
                  if (!form.currentState!.validate()) return;
                  final contacts = [
                    for (var i = 0; i < count; i++)
                      TrustedContact(
                        name: fields[i][0].text.trim(),
                        relationship: fields[i][1].text.trim(),
                        phone: fields[i][2].text.trim(),
                      ),
                  ];
                  if (await controller.save(contacts) && mounted) {
                    widget.onContinue();
                  }
                },
          child: Text(
            controller.busy
                ? 'Salvando…'
                : widget.editing
                ? 'Salvar contatos'
                : 'Salvar e proteger meu celular',
          ),
        ),
      ],
    ),
  );
}
