import 'package:flutter/material.dart';
import '../../core/local_repository.dart';
import '../../core/local_notifications.dart';
import '../../features/contacts/contacts_page.dart';
import '../../features/registration/controller/registration_controller.dart';
import '../../integration/flutter2_contract.dart';
import '../../ui/design.dart';
import 'controller/settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.repository,
    required this.integration,
  });
  final LocalRepository repository;
  final Flutter2Integration integration;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final controller = SettingsController(widget.repository);
  late final keyword = TextEditingController(text: widget.repository.keyword);
  final form = GlobalKey<FormState>();
  bool hidden = true;
  @override
  void dispose() {
    controller.dispose();
    keyword.dispose();
    super.dispose();
  }

  void notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> info(String heading, String body) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(heading),
      content: SingleChildScrollView(child: Text(body)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );
  Future<void> editProfile() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileEditor(repository: widget.repository),
      ),
    );
    if (saved == true) notice('Dados atualizados.');
  }

  Future<void> editContacts() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (routeContext) => ContactsPage(
          repository: widget.repository,
          editing: true,
          onContinue: () => Navigator.pop(routeContext),
        ),
      ),
    );
  }

  Future<void> automatic(bool value) async {
    if (value) {
      final agreed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Programar ajuda?'),
          content: const Text(
            'Ao abrir a tela de ajuda, iniciaremos uma contagem de 15 segundos para abrir o discador com seu contato principal. Você pode cancelar. A ligação só acontece se você confirmar no discador.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Agora não'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Text('Ativar'),
            ),
          ],
        ),
      );
      if (agreed != true || !mounted) return;
    }
    await controller.setAutomaticHelp(value);
  }

  Future<void> capture(bool value) async {
    final service = widget.repository.capture;
    if (value) {
      final agreed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Analisar notificações do WhatsApp?'),
          content: const Text(
            'O Android concederá acesso às notificações. O Family Shield filtra apenas WhatsApp e WhatsApp Business e analisa o texto disponível neste aparelho, sem enviar dados para servidores. Até 200 análises ficam salvas localmente. Não acessamos o histórico de conversas, fotos ou áudios. Você pode desativar a captura a qualquer momento.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Agora não'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      if (agreed != true || !mounted) return;
    }
    if (await service.setEnabled(value) && value && !service.granted) {
      await service.openSettings();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      controller,
      widget.repository,
      widget.repository.capture,
    ]),
    builder: (context, _) => AppPage(
      bottom: widget.integration.navigation(
        context,
        widget.repository,
        selected: 3,
      ),
      children: [
        title('Configurações', size: 29),
        panel(
          [
            title(widget.repository.name, size: 22, color: Colors.white),
            Text(
              widget.repository.email,
              style: const TextStyle(color: Color(0xffc4d0e1), fontSize: 14),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: editProfile,
                child: const Text(
                  'Editar meus dados  →',
                  style: TextStyle(color: Color(0xff60dfe8)),
                ),
              ),
            ),
          ],
          color: dark,
          padding: 20,
          gap: 8,
        ),
        title('Proteção e permissões', size: 19),
        panel([
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Notificações do WhatsApp'),
              subtitle: Text(widget.repository.capture.description),
              value: widget.repository.capture.enabled,
              onChanged:
                  widget.repository.capture.supported &&
                      !widget.repository.capture.busy
                  ? capture
                  : null,
            ),
          ),
          if (widget.repository.capture.enabled)
            TextButton(
              onPressed: widget.repository.capture.openSettings,
              child: const Text('Gerenciar acesso no Android'),
            ),
          if (widget.repository.capture.error != null)
            saveError(widget.repository.capture.error),
          if (widget.repository.capture.storageError)
            const Text(
              'Falha ao salvar uma notificação. Verifique o espaço disponível no aparelho.',
            ),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Alertas de segurança'),
              subtitle: const Text(
                'Sirene e aviso em destaque acima de 30/100',
              ),
              value: widget.repository.alertsEnabled,
              onChanged: controller.busy
                  ? null
                  : (v) => controller.setAlerts(v),
            ),
          ),
          if (widget.repository.capture.supported &&
              !widget.repository.capture.notificationsAllowed)
            TextButton(
              onPressed: () async {
                if (!await widget.repository.capture
                    .requestAlertsPermission()) {
                  await widget.repository.capture.openAlertSettings();
                }
              },
              child: const Text('Autorizar alertas no Android'),
            ),
          TextButton(
            onPressed: !widget.repository.alertsEnabled || controller.busy
                ? null
                : () async {
                    final sent = await LocalNotifications.showDemo();
                    notice(
                      sent
                          ? 'Alerta de teste enviado.'
                          : 'Não enviado. Confira a permissão de notificações no Android.',
                    );
                  },
            child: const Text('Testar alerta com sirene'),
          ),
          if (widget.repository.capture.supported)
            TextButton(
              onPressed: widget.repository.capture.openAlertSettings,
              child: const Text('Configurar som e aviso na tela'),
            ),
          const Text(
            'O som e o aviso na tela dependem do volume, do modo Não Perturbe e das permissões do Android.',
            style: TextStyle(fontSize: 13),
          ),
          if (widget.repository.capture.supported) ...[
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aviso grande sobre outros apps'),
                subtitle: Text(
                  widget.repository.capture.overlayGranted
                      ? 'Painel vermelho com botão de fechar · 30 segundos'
                      : 'Requer autorização de exibição sobre outros apps',
                ),
                value: widget.repository.capture.overlayEnabled,
                onChanged: widget.repository.capture.busy
                    ? null
                    : (value) async {
                        if (value) {
                          final agree = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text(
                                'Exibir aviso sobre outros aplicativos?',
                              ),
                              content: const Text(
                                'Para mensagens com indicador acima de 30/100, o Family Shield mostrará um painel vermelho grande sobre a tela desbloqueada, inclusive no WhatsApp. Você pode fechá-lo ou desativar esta opção. O painel não mostra o conteúdo da mensagem e desaparece após 30 segundos. Autorize a exibição na próxima tela do Android.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Continuar'),
                                ),
                              ],
                            ),
                          );
                          if (agree != true || !mounted) return;
                        }
                        final service = widget.repository.capture;
                        if (await service.setOverlay(value) &&
                            value &&
                            !service.overlayGranted) {
                          await service.openOverlaySettings();
                        }
                      },
              ),
            ),
            if (widget.repository.capture.overlayEnabled &&
                !widget.repository.capture.overlayGranted)
              TextButton(
                onPressed: widget.repository.capture.openOverlaySettings,
                child: const Text('Autorizar aviso sobre outros apps'),
              ),
            const Divider(),
            const Text(
              'Diagnóstico do último recebimento',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(widget.repository.capture.lastAlert),
            if (widget.repository.capture.lastAlertAt != null)
              Text(
                'Atualizado em ${widget.repository.capture.lastAlertAt!.toLocal().toString().split('.').first}',
                style: const TextStyle(fontSize: 12),
              ),
            TextButton(
              onPressed: widget.repository.capture.refresh,
              child: const Text('Atualizar diagnóstico'),
            ),
          ],
        ], gap: 6),
        title('Ajuda de confiança', size: 19),
        panel([
          TextButton(
            onPressed: editContacts,
            child: Text(
              '${widget.repository.contacts.length} de 3 contatos cadastrados  →',
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ajuda programada'),
              subtitle: const Text('Abrir o discador após 15 segundos'),
              value: widget.repository.automaticHelp,
              onChanged: controller.busy ? null : automatic,
            ),
          ),
          const Text(
            'Na tela de ajuda, você poderá cancelar a contagem. Nenhuma ligação é feita sem sua confirmação.',
            style: TextStyle(fontSize: 13),
          ),
        ]),
        panel([
          title('Palavra chave', size: 20),
          const Text(
            'Combine uma palavra com sua família pessoalmente. O pedido pelo WhatsApp nunca inclui a resposta secreta.',
            style: TextStyle(fontSize: 14),
          ),
          Form(
            key: form,
            child: AppField(
              'Palavra chave',
              keyword,
              obscure: hidden,
              validator: (v) =>
                  (v?.trim().length ?? 0) < 3 || (v?.trim().length ?? 0) > 80
                  ? 'Use de 3 a 80 caracteres.'
                  : null,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => hidden = !hidden),
              icon: Icon(
                hidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              label: Text(hidden ? 'Mostrar palavra' : 'Ocultar palavra'),
            ),
          ),
          FilledButton(
            onPressed: controller.busy
                ? null
                : () async {
                    if (form.currentState!.validate() &&
                        await controller.saveKeyword(keyword.text)) {
                      notice('Palavra chave salva neste aparelho.');
                    }
                  },
            child: Text(controller.busy ? 'Salvando…' : 'Salvar palavra chave'),
          ),
          TextButton(
            onPressed: () => widget.integration.open(
              context,
              widget.repository,
              const Flutter2Request(Flutter2Screen.help),
            ),
            child: const Text('Solicitar a palavra a um contato'),
          ),
        ], color: mint),
        if (controller.error != null) saveError(controller.error),
        panel([
          title('Conta e cobrança', size: 17),
          const Text('MVP gratuito · sem assinatura ou cobrança.'),
          TextButton(
            onPressed: () => info(
              'Sobre esta demonstração',
              'Todas as funcionalidades deste MVP são locais. Não há assinatura, cartão cadastrado, cobrança ou compra dentro do aplicativo.',
            ),
            child: const Text('Conhecer o MVP'),
          ),
        ]),
        panel([
          title('Sua privacidade importa', size: 17),
          const Text(
            'Cadastro, contatos e análises ficam neste aparelho. Nenhuma mensagem é enviada automaticamente.',
            style: TextStyle(fontSize: 14),
          ),
          TextButton(
            onPressed: () => info(
              'Dados e consentimentos',
              'Fechar o aplicativo ou reiniciar o aparelho não apaga os registros salvos. Desinstalar ou limpar os dados do app pode removê-los. Não há backup em nuvem.\n\nAo abrir o WhatsApp ou o discador, você escolhe enviar a mensagem ou realizar a ligação. A contra-senha não aparece no pedido. O indicador é experimental e pode errar.',
            ),
            child: const Text('Consultar dados e consentimentos'),
          ),
        ], color: mint),
      ],
    ),
  );
}

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key, required this.repository});
  final LocalRepository repository;
  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  late final controller = SettingsController(widget.repository);
  late final name = TextEditingController(text: widget.repository.name),
      email = TextEditingController(text: widget.repository.email),
      phone = TextEditingController(text: widget.repository.phone);
  final form = GlobalKey<FormState>();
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
      back: 'Configurações',
      children: [
        title('Seus dados'),
        Form(
          key: form,
          child: stack([
            AppField(
              'Nome',
              name,
              validator: RegistrationController.requiredName,
            ),
            AppField(
              'E-mail',
              email,
              type: TextInputType.emailAddress,
              validator: RegistrationController.validEmail,
            ),
            AppField(
              'Celular',
              phone,
              type: TextInputType.phone,
              validator: RegistrationController.validPhone,
            ),
          ]),
        ),
        if (controller.error != null) saveError(controller.error),
        FilledButton(
          onPressed: controller.busy
              ? null
              : () async {
                  if (form.currentState!.validate() &&
                      await controller.saveProfile(
                        name.text,
                        email.text,
                        phone.text,
                      ) &&
                      context.mounted) {
                    Navigator.pop(context, true);
                  }
                },
          child: const Text('Salvar meus dados'),
        ),
      ],
    ),
  );
}
