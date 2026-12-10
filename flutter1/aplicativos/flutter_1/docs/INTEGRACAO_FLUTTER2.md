# Contrato Flutter1 / Flutter2

Flutter1 implementa os frames Figma `4:2`, `4:6`, `4:10`, `4:14` (telas 1–4). O módulo local `lib/flutter2` implementa `4:18`, `4:22`, `4:26`, `4:30` (telas 5–8). Todas as telas estão conectadas no mesmo aplicativo. A pasta irmã `../flutter_2` não foi alterada.

## Composição

Os módulos são compilados no **mesmo APK** e compartilham a instância do repositório. Dois aplicativos independentes não compartilham automaticamente SharedPreferences. Se futuramente separar `../flutter_2` como pacote Dart, extraia `core` e os contratos para um pacote compartilhado, evitando dependência circular.

`FamilyShieldApp` aceita `flutter2Builder` opcional. O builder recebe contexto, o **mesmo** `LocalRepository` e `Flutter2Request`. Sem builder externo, o contrato abre as implementações de `lib/flutter2`. As abas retornam ao início, atividade ou aprendizado, sem empilhar cópias da tela principal.

| Tela | Enum | Dados |
|---|---|---|
| 5, questionário | `questionnaire` | analysisId, perguntas e respostas |
| 6, pedir ajuda | `help` | analysisId, repository.contacts |
| 7, link suspeito | `suspiciousLink` | analysisId, mensagem original |
| 8, configurações | `settings` | cadastro, contatos, palavra chave |

## Regras prontas

- `GuidedVerificationController`: ChangeNotifier com pergunta atual, responder, voltar, restauração de rascunho e finalização persistida. Saltos A–E seguem o enunciado. A13 não existe na especificação.
- `SettingsController`: controla o campo **Palavra chave** (3–80 caracteres), perfil e preferências. A view observa `busy` e `error`; salvamentos com falha restauram o estado anterior.
- `HelpController`: seleciona contato, cancela a contagem e abre `tel:` ou `wa.me`. Launcher injetável para testes. Contagem só inicia se autorizada nas configurações; discador exige confirmação do usuário.
- `LinkController`: extrai URLs e explica sinais locais sem acessar o destino.
- `KeywordService.requestUri`: gera HTTPS `wa.me` com telefone normalizado e texto solicitando a palavra, **sem revelar o segredo**. `openRequest` abre o aplicativo/navegador; o usuário decide enviar. Essa ação externa requer internet.
- `MessageAnalysis.verified`: guarda respostas/conclusão humana. Contexto insuficiente nunca reduz alerta automático.
- `LocalRepository`: snapshot versionado, fila de gravação e até 200 análises recentes. Compartilhar a instância e aguardar gravação antes de navegar.

## Fluxos disponíveis

Alerta → questionário → salvar resultado → ajuda. Alerta com URL → análise do link → questionário. Ajustes → editar dados/contatos → salvar e retornar. Ajustes → palavra chave → ajuda → informar remetente → preparar pedido no WhatsApp. A resposta recebida deve ser conferida pelo usuário; o app não lê respostas do WhatsApp nem confirma identidade automaticamente.

## Score experimental

Base 10; mudança de número +27; urgência/ameaça +25; pagamento +30; credenciais +30; link +15; acesso ao celular +35; “conta segura” +30. Cada regra aplica uma vez, teto 99. Conclusão humana de possível golpe impõe mínimo 85; pedido a verificar impõe mínimo 40. Não é probabilidade calibrada.

## Android

Captura Android implementada via NotificationListenerService, com consentimento, filtro dos dois pacotes, deduplicação e fila SQLite. A interface só indica captura ativa com habilitação, autorização e conexão. Veja CAPTURA_ANDROID.md para limites e validação física.

Referência: https://developer.android.com/develop/ui/compose/notifications/notification-permission
