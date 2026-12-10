# Family Shield — Flutter1

MVP local em Dart/Flutter com as **oito telas do Figma** conectadas e site institucional estático. Cadastro, contatos, início, alerta, questionário, ajuda, análise de link e configurações.

## Executar

```powershell
flutter pub get
flutter run
```

Para gerar APK, instalar/configurar Android SDK, executar `flutter doctor` e `flutter build apk --debug`. Saída: `build/app/outputs/flutter-apk/app-debug.apk`. A entrega real de notificações deve ser validada em aparelho; veja docs/CAPTURA_ANDROID.md.

Site institucional: abra `site/index.html`, ou execute `python -m http.server 8080` na raiz e acesse `http://localhost:8080/site/`. O site funciona sem API, rastreadores ou bibliotecas remotas. `flutter run -d chrome` executa a demonstração web do app, sem notificações Android.

## Implementado

- Controllers ChangeNotifier em `lib/features/<tela>/controller` (telas 1–4) e `lib/flutter2/<tela>/controller` (telas 5–8).
- Cadastro validado, até três contatos, análise manual, seis cenários fictícios, histórico e orientações educativas.
- SharedPreferencesAsync para cadastro, contatos, palavra chave, histórico, respostas e rascunho. Persistência após fechamento/reinício normal; limpeza dos dados/desinstalação pode removê-los. Sem backup em nuvem ou criptografia própria. Histórico limitado às 200 análises mais recentes.
- Motor determinístico com sinais explicáveis, score experimental de 0–99, sem alegação de probabilidade estatística.
- Questionário binário completo de 27 perguntas A–E, retomada das respostas, revisão e conclusão persistida no histórico.
- Ajuda com seleção de contatos, abertura do discador e contagem opcional de 15 segundos, autorizada nos ajustes. A contagem pode ser cancelada e é interrompida ao sair da tela ou colocar o app em segundo plano. A ligação depende de confirmação no discador.
- Análise local de URLs e sinais de encurtamento, sem visitar o endereço suspeito.
- Configurações com edição de perfil/contatos, preferências persistidas e campo Palavra chave ocultável. Na ajuda, o usuário informa o número do remetente e abre `wa.me` para solicitar a contra-senha, sem revelar a resposta.
- Assets do Figma e fonte Inter locais, licença em `assets/fonts/OFL.txt`.
- Notificação Android de demonstração por botão. Não lê WhatsApp.
- Site institucional responsivo com exemplos interativos fictícios.

## Divisão e pendências

As telas 5–8 estão implementadas no módulo **`lib/flutter2` deste aplicativo**, compartilhando o mesmo repositório com as telas 1–4. Não dependem da pasta irmã `../flutter_2`. O contrato em `lib/integration` mantém a possibilidade de substituir o módulo por um builder externo. Consulte `docs/INTEGRACAO_FLUTTER2.md`.

A captura Android de WhatsApp e WhatsApp Business está implementada com consentimento e autorização do sistema, além de simulação e análise manual. Veja docs/CAPTURA_ANDROID.md. O desenho Excalidraw não carregou na ferramenta disponível; sua aderência permanece pendente. Foram aplicados os conceitos descritos no enunciado: controllers por tela, estado observável, fluxo binário e persistência.

Figma: https://www.figma.com/design/GIyruqPGYT1xPPt3nOgrS9/FamilyShield?node-id=0-1

## Validação

```powershell
flutter analyze
flutter test
flutter build web --release
```

Testes: árvore de decisão, sinais de risco, URL da contra-senha, restauração com armazenamento simulado, falha de escrita, cadastro, navegação entre as oito telas, edição de perfil/contatos, preferências, cancelamento da contagem e abertura de aplicativos externos simulada. Layouts renderizados e conferidos em `test/goldens/`, incluindo telas estreitas com texto ampliado. Atualizar referências apenas após revisão visual: `flutter test --update-goldens`. Testes simulados não substituem reinicialização e ações externas reais em aparelho. O site ainda não teve revisão visual em navegador, indisponível nesta sessão.
