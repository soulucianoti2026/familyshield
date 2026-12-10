# Captura de notificações Android

Em Configurações, habilite **Notificações do WhatsApp**, leia o consentimento e conceda acesso ao Family Shield na tela do Android. Retorne ao app e confira o status. Autorize também **Alertas no Android** para receber avisos. Desligar o controle interrompe novas capturas; o acesso do sistema pode ser revogado em Gerenciar acesso no Android.

O NotificationListenerService filtra `com.whatsapp` e `com.whatsapp.w4b` antes de ler o conteúdo. Lê mensagens textuais de MessagingStyle, com fallback para EXTRA_BIG_TEXT/EXTRA_TEXT. Ignora resumos de grupos, chamadas, respostas locais identificáveis, placeholders comuns e mensagens anteriores à ativação. Não acessa histórico do WhatsApp ou arquivos de mídia.

O processamento é local. O serviço Kotlin calcula o indicador experimental e publica um alerta genérico acima de 30/100, sem expor conteúdo na notificação. A permissão de alertas é independente do acesso às notificações. O indicador não é uma probabilidade estatística calibrada.

Os avisos acima de 30/100 usam o canal **Possível golpe · sirene**, de importância alta, com som original de 2,4 segundos incorporado ao APK e vibração. Cada nova mensagem deduplicada recebe um novo identificador de notificação: não é mais uma atualização do ID fixo 411. O alerta anterior é removido para não acumular notificações. Não há reprodução em loop nem alteração forçada do volume ou do modo Não Perturbe. O Android ainda pode limitar sons de notificações consecutivas.

**Aviso grande sobre outros apps** é opcional e requer consentimento dentro do app e autorização Android para exibição sobre outros aplicativos. Mostra um painel vermelho na tela desbloqueada, com identificação Family Shield, indicador de risco, botão de abrir o app e botão de fechar. Desaparece após 30 segundos. Não expõe conteúdo de mensagens, não recebe senhas, não aparece sobre a tela bloqueada e não usa full-screen intents de chamadas/alarmes. Alguns aplicativos podem bloquear sobreposições. Desativar captura, alertas ou essa opção fecha o painel.

**Diagnóstico do último recebimento**, em Ajustes, mostra horário, percentual e motivo do disparo ou da ausência dele. Publicação não comprova reprodução audível: o diagnóstico aponta silêncio, volume zerado, canal sem som/prioridade alta e Não Perturbe, quando identificáveis. Falhas de publicação não são mais engolidas como falhas de armazenamento. O teste manual não substitui esse diagnóstico nem altera o resultado do último recebimento real.

Para teste completo, receba de outro aparelho: `Pai, troquei de número, pague o Pix agora` (92/100). `Me manda um Pix urgente` resulta em 65/100 e dispara sirene. O limite do alarme é estritamente maior que 30: 30/100 não dispara; 31/100 dispara. A pontuação e as faixas de classificação do histórico permanecem independentes do limite do alarme. Receber novamente uma notificação já deduplicada não repete o alerta.

Em Ajustes, **Testar alerta com sirene** publica uma demonstração no mesmo canal dos alertas reais. **Configurar som e aviso na tela** abre diretamente as opções desse canal no Android: confira som, vibração e exibição na tela. O sistema pode impedir banners ou sons por permissões, volume, Não Perturbe ou limitação de alertas repetidos. Não é uma janela de tela cheia que toma o controle do celular.

A atualização usa um novo identificador de canal porque o Android não permite trocar programaticamente o som de um canal existente. Preserva a importância anterior, inclusive bloqueio; no Android 11 ou superior, preserva também o som que o usuário escolheu explicitamente no canal antigo. Não apaga nem recria canais para desfazer preferências. O áudio pode ser reproduzido a partir de `tools/generate_siren.py`.

SQLite mantém uma fila de até 200 mensagens e 2.000 identificadores SHA-256 para deduplicação. Cada texto é limitado a 4.000 caracteres. Ao abrir ou retomar o Flutter, a fila é incorporada ao histórico persistente (200 análises) e só então confirmada ao Android. Uma repetição preserva respostas já dadas no questionário. Dados ficam no armazenamento privado do app, sem API ou backup em nuvem; não há criptografia adicional do banco neste MVP.

O serviço pode operar com a interface fechada. Forçar parada, restrições de bateria, revogação de acesso, prévias ocultas, conteúdo censurado pelo Android e notificações não publicadas pelo WhatsApp podem impedir capturas. Após reinício, depende da reconexão do serviço pelo Android. Não há garantia de monitoramento contínuo. A deduplicação do fallback depende do timestamp disponibilizado pelo aplicativo emissor.

## Validação em aparelho

1. Com captura desligada, receber uma mensagem e confirmar ausência de nova análise.
2. Ativar, autorizar e receber um texto de teste no WhatsApp e no Business; conferir origem, conteúdo e indicador no histórico.
3. Receber uma mensagem de teste com Pix urgente e mudança de número; conferir alerta, quando autorizado.
4. Receber várias mensagens na mesma conversa; conferir que atualizações não repetem entradas.
5. Fechar a interface, receber novas mensagens, reabrir e verificar a persistência; repetir após reiniciar o aparelho e desbloqueá-lo.
6. Negar/revogar acesso e alertas separadamente; conferir status e comportamento.
7. Desativar captura e confirmar que novas mensagens não são armazenadas.

Testes automatizados cobrem regras nativas, identidade, sincronização, falha de escrita, repetição e estados de autorização. Entrega real de notificações e comportamento de fabricantes exigem teste físico.

Referência: https://developer.android.com/reference/android/service/notification/NotificationListenerService
