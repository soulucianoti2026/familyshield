# Contrato da API C# (SCRUM-17)

Rascunho montado a partir das 8 telas (`docs/telas/FamilyShield.png`). Regra do projeto: **nenhum endpoint sem tela**. O que a tela não deixa claro está em "Em aberto" e deve ser perguntado ao Luciano antes de implementar.

Escopo da API C# (SCRUM-15) **e da parte que seria da API Java (SCRUM-16)**: análise de links, domínios e alertas, mais regras de risco, catálogo de golpes e telemetria. A decisão de 09/12/2026 é entregar a API completa em C#, sem API Java. O Jira só descreve a parte Java como "regras, golpes e telemetria" (SCRUM-16); o que ela contém aqui foi derivado das telas.

## Escopo do MVP

Decisões de 09/12/2026 (respostas do Luciano em `docs/RESPOSTAS-LUCIANO.md` e esclarecimentos do Marco):

- **Sem login e senha.** O app usa o **login anônimo do Supabase Auth**: cria uma sessão sem senha, e a API valida o token. Não há cadastro completo: o usuário só informa o que a tela 1 pede.
- **As análises estão no MVP.** Análise de mensagem e de link, histórico, alertas e a tela Início, com o motor de análise feito na própria API C# (sem API Java).
- **Dados do usuário e contatos de emergência** também (pedido do Luciano), mais a **palavra-chave, por usuário**.
- **A confirmar:** verificação guiada (endpoint 7) e telemetria (endpoint 14). Ver "Em aberto".
## Convenções

- Rotas em inglês, prefixo `/api`. JSON em `camelCase`. IDs são `Guid`.
- **Autenticação:** `Authorization: Bearer <JWT>` em todos os endpoints, exceto `/health`. O token vem do **login anônimo do Supabase Auth** (sem senha). A API só valida o JWT; o `sub` do token identifica o usuário. Consequência: quem reinstala o app ou troca de aparelho perde a conta.
- **Erros:** `ProblemDetails` (RFC 7807). Códigos esperados: `400` validação, `401` sem token ou token inválido, `404` não encontrado (ou de outro usuário), `500` erro inesperado.
- **Risco:** `riskScore` inteiro de 0 a 100 e `riskLevel`. A tela só mostra `High` (92 e 88). As faixas de cada nível estão propostas em "Em aberto".
- Todo dado pertence ao usuário logado (`sub` do JWT). Um usuário nunca enxerga dado de outro.

## Endpoints propostos

| # | Tela | Método e rota | Resumo | Situação |
| --- | --- | --- | --- | --- |
| 1 | 3 Início | `GET /api/home` | Resumo da tela inicial | no MVP |
| 2 | 4 Análise da mensagem | `POST /api/analyses/messages` | Analisa um texto de mensagem | no MVP |
| 3 | 7 Análise do link | `POST /api/analyses/links` | Analisa um link (com a mensagem que o trouxe) | no MVP |
| 4 | 4 e 7 | `GET /api/analyses/{id}` | Reabre uma análise já feita | no MVP |
| 5 | Aba Atividade (sem tela própria) | `GET /api/analyses` | Histórico de análises, mais recentes primeiro, paginado | no MVP |
| 6 | 3 Início | `GET /api/alerts` | Alertas de alto risco do usuário | no MVP |
| 7 | 5 e 6 Verificação guiada | `POST /api/analyses/{id}/verification` | Registra as respostas do questionário | a confirmar (ver Em aberto) |
| 8 | 1 e 8 | `GET /api/me` | Dados do usuário logado | no MVP |
| 9 | 1 e 8 | `PUT /api/me` | Cria ou atualiza os dados do usuário (nome, celular, e-mail, palavra-chave) | no MVP |
| 10 | 2 e 8 | `GET /api/emergency-contacts` | Lista os contatos de emergência (até 3) | no MVP |
| 11 | 2 | `POST /api/emergency-contacts` | Cadastra um contato de emergência | no MVP |
| 12 | 2 e 8 | `PUT /api/emergency-contacts/{id}` | Edita um contato | no MVP |
| 13 | 2 e 8 | `DELETE /api/emergency-contacts/{id}` | Remove um contato | no MVP |
| 14 | 5, 6 e 8 | `POST /api/telemetry/events` | Recebe eventos anônimos de uso (telemetria) | a confirmar (ver Em aberto) |

Fora da API C#: pedir ajuda (tela 6) e configurações (tela 8) ficam só no app, e o antigo `/api/settings` continua fora da lista. Os contatos de emergência **entram** na API a pedido do Luciano (a tela 2 os cadastra; as telas 6 e 8 os usam).

### 1. `GET /api/home` (tela 3)

Devolve o que o Início mostra.

- Resposta `200`: `userName`, `protectionActive` (bool), `analysesToday` (int, "12"), `attentionRequests` (int, "2"), `latestAlert` (alerta mais recente em aberto, ou `null`).
- Erros: `401`.
- Obs.: "Aprenda em 1 minuto" é conteúdo fixo do app e não entra aqui.

### 2. `POST /api/analyses/messages` (tela 4)

- Recebe: `text` (obrigatório, texto da mensagem), `channel` (opcional, ex.: `WhatsApp`), `sender` (opcional, ex.: número desconhecido).
- Resposta `201`: análise completa (formato abaixo).
- Erros: `400` texto vazio ou grande demais; `401`.
- Origem na tela: o card "Recebeu algo estranho? Cole ou descreva a mensagem" e a lista "O que chamou atenção".

### 3. `POST /api/analyses/links` (tela 7)

- Recebe: `url` (obrigatório), `messageText` (opcional, mensagem em que o link veio), `channel` (opcional).
- Resposta `201`: análise completa.
- Erros: `400` URL inválida; `401`.

### 4. `GET /api/analyses/{id}`

- Resposta `200`: análise completa. `404` se não existir ou for de outro usuário.

### 5. `GET /api/analyses` (histórico, aba Atividade)

- Parâmetros opcionais: `page` (padrão 1) e `pageSize` (padrão 20, máximo 50).
- Resposta `200`: `{ items, page, pageSize, totalItems }`. Cada item é um resumo: `id`, `type`, `riskScore`, `riskLevel`, `headline`, `createdAt`. O detalhe completo vem de `GET /api/analyses/{id}`.
- Erros: `401`.
- Obs.: não há tela da aba Atividade; o formato do item é uma sugestão a confirmar quando a tela existir.

**Formato da análise (resposta dos itens 2, 3 e 4)**

| Campo | Tipo | Exemplo da tela |
| --- | --- | --- |
| `id` | Guid |  |
| `type` | `Message` ou `Link` |  |
| `riskScore` | int 0-100 | 92 / 88 |
| `riskLevel` | `High` (outros a definir) | "ALTO RISCO" |
| `scamType` | `FakeRelative`, `FakeDelivery` ou `Unknown` (lista a definir) | alerta "Alguém diz ser seu filho" (tela 3); link de entrega retida (tela 7). Ver "Em aberto" (catálogo de golpes) |
| `headline` | texto | "Não pague por enquanto." / "Não abra este link." |
| `summary` | texto | "Há sinais de falsa identidade..." |
| `channel` | texto | "WhatsApp" |
| `sender` | texto ou null | "Número desconhecido" |
| `messageText` | texto ou null | "Pai, sou eu. Troquei de número..." (**só vem preenchido se o texto for guardado**; se for descartado após a análise, a resposta de `POST` ainda o devolve, mas `GET` devolve `null`. Ver "Em aberto") |
| `url` | texto ou null | "https://bit.ly/entrega-demo" |
| `signals` | lista de `{ title, detail }` | "Identidade não confirmada", "Pressão para agir", "Pedido inesperado"; "Destino oculto", "Urgência e cobrança inesperada" |
| `createdAt` | data e hora (UTC) | "Hoje, 09:41" |

### 6. `GET /api/alerts` (tela 3)

- Parâmetro opcional: `status=open`.
- Resposta `200`: lista de `{ id, analysisId, riskLevel, title, summary, createdAt }`. Exemplo da tela: "Alguém diz ser seu filho" com "Ver análise e receber orientação".
- Erros: `401`.
- Regra proposta: um alerta é criado **automaticamente** quando uma análise termina com `riskLevel = High`. O app não cria alertas (não há tela para isso). Ver "Em aberto".

### 7. `POST /api/analyses/{id}/verification` (telas 5 e 6)

- Recebe: `answers`, lista de `{ questionKey, answer }`. Exemplos da tela 5: `knownNumber` (`Yes`/`No`) e `confirmedRequest` (`Yes`, `No` ou `NoContact`). As perguntas ficam fixas no app; a API só guarda as respostas e **não recalcula o risco**. O Luciano confirmou que as perguntas são fixas no app.
- Resposta `204` sem corpo. `404` se a análise não existir ou for de outro usuário; `400` se faltar resposta.

### 8. `GET /api/me` (telas 1 e 8)

Devolve os dados do usuário da sessão atual. O Luciano delegou as regras deste endpoint ("pode fazer da sua melhor forma... o frontend consome na regra criada").

- Resposta `200`: `id` (o `sub` do JWT), `fullName`, `phone`, `email` (ou `null`), `keyword` (ou `null`), `createdAt`.
- `404` se o perfil ainda não foi criado. O app entende que precisa mostrar a tela 1 e chamar o `PUT`.
- A `keyword` é tratada como segredo: nunca vai para logs e só é devolvida aqui, ao próprio dono.
- Erros: `401`.

### 9. `PUT /api/me` (tela 1; e tela 8 para editar)

Cria o perfil na primeira vez e atualiza nas seguintes (mesma chamada, para o app não precisar saber se o perfil já existe). No MVP o usuário só informa o que a tela 1 pede.

- Recebe:
  - `fullName`: obrigatório, 2 a 100 caracteres.
  - `phone`: obrigatório, celular brasileiro com DDD.
  - `email`: opcional; se vier, precisa ter formato válido. Não é único (sem login, não há como usá-lo para identificar alguém).
  - `keyword`: opcional, até 50 caracteres. É **uma por usuário**.
- Resposta `200`: o mesmo formato do `GET /api/me`.
- Erros: `400` campo inválido; `401`.
- Origem na tela: "Como você se chama?", "Seu e-mail" e "Seu celular" (tela 1).

### 10. `GET /api/emergency-contacts` (telas 2, 6 e 8)

- Resposta `200`: lista com no máximo 3 itens, do mais antigo para o mais novo. Cada item: `id`, `name`, `phone`, `relationship` (ou `null`), `createdAt`.
- **Todos os contatos têm o mesmo peso**: não existe contato principal. Quando o alarme tocar (tela 6), o app mostra a lista e o usuário escolhe quem chamar.
- Uso: tela 8 ("1 de 3 contatos cadastrados") e tela 6.
- Erros: `401`.

### 11. `POST /api/emergency-contacts` (tela 2)

- Recebe: `name` (obrigatório, 2 a 100 caracteres), `phone` (obrigatório, celular brasileiro com DDD), `relationship` (opcional, até 50 caracteres, ex.: "Filha").
- Resposta `201`: o contato criado.
- Erros: `400` campo inválido ou telefone igual ao de outro contato do mesmo usuário (regra proposta, ainda não confirmada); `409` o usuário já tem 3 contatos; `401`.
- Obs.: a tela 2 salva até 3 contatos de uma vez ("Salvar e proteger meu celular"). O app faz 1 a 3 chamadas a este endpoint. Só um contato é necessário.

### 12. `PUT /api/emergency-contacts/{id}` (telas 2 e 8)

- Recebe: `name`, `phone`, `relationship` (mesmas regras do `POST`).
- Resposta `200`: o contato atualizado. `404` se não existir ou for de outro usuário.

### 13. `DELETE /api/emergency-contacts/{id}`

- Resposta `204`. `404` se não existir ou for de outro usuário.

> A tela 2 rotula o primeiro contato como "Contato principal" e a tela 6 diz "Vou chamar Ana". Pelo esclarecimento de 09/12, não há contato principal; o ajuste dos textos do app fica com o Luciano.
>
> Contatos de emergência não são análise de link, domínio ou alerta. Entram por pedido do Luciano (tech lead) e já constam entre as tabelas do `CLAUDE.md`.
### 14. `POST /api/telemetry/events` (telas 5, 6 e 8)

Telemetria anônima de uso. A tela 8 promete "métricas sem identificação pessoal"; este endpoint é o único lugar onde o app envia métricas.

- Recebe: `events`, lista de 1 a 20 itens `{ type, occurredAt, riskLevel?, scamType? }`. Valores de `type` que as telas sustentam: `HelpCallStarted` e `HelpCallCanceled` (tela 6, contagem de 15 s) e `VerificationCompleted` (tela 5).
- Resposta `202` sem corpo. `400` se o tipo for desconhecido ou a lista passar de 20.
- **Privacidade:** exige o JWT só para evitar abuso, mas **não grava** `sub`, e-mail, telefone nem texto livre. Só `type`, `occurredAt`, `riskLevel` e `scamType`.
- Métricas agregadas (análises por nível de risco e por tipo de golpe) saem das próprias análises salvas, sem endpoint. Não há endpoint de leitura de telemetria, porque nenhuma tela mostra esses dados.

## Motor de análise (parte que seria da API Java)

Não é um endpoint: é um serviço interno (`RiskAnalysisService`) chamado pelos endpoints 2 e 3. Ele recebe o texto ou o link, aplica as regras e devolve `riskScore`, `riskLevel`, `scamType` e `signals`.

**Regras de risco.** Os 5 sinais abaixo são os que aparecem nas telas 4 e 7. Os pesos são um **ponto de partida que reproduz os exemplos das telas (92 e 88)**; não vêm de nenhuma regra de negócio e devem ser calibrados.

| Sinal (`key`) | Título na tela | Vale para | Como detectar (proposta) | Peso inicial |
| --- | --- | --- | --- | --- |
| `IdentityUnconfirmed` | Identidade não confirmada | mensagem | frases como "troquei de número", "sou eu", "novo número" | 40 |
| `PressureToAct` | Pressão para agir | mensagem | "urgente", "agora", "em até N minutos" | 25 |
| `UnexpectedRequest` | Pedido inesperado | mensagem | pedido de pagamento, PIX, boleto, "pague", "taxa" | 27 |
| `HiddenDestination` | Destino oculto | link | domínio de encurtador (bit.ly, tinyurl etc.) em lista fixa | 50 |
| `UrgencyAndUnexpectedCharge` | Urgência e cobrança inesperada | link | combinação de urgência e cobrança no texto que trouxe o link | 38 |

- Cada tipo de análise usa só os sinais da coluna "Vale para" (mensagem ou link), para um mesmo trecho não ser contado duas vezes.
- `riskScore` = soma dos pesos dos sinais encontrados, limitada a 100. Exemplos: os 3 sinais da mensagem (tela 4) somam 92; os 2 sinais do link (tela 7) somam 88.
- `riskLevel` pelas faixas propostas (a confirmar: `Low` 0-39, `Medium` 40-69, `High` 70-100).
- Sem nenhum sinal, o resultado é `Low`, mas o texto **não pode afirmar que é seguro**: a tela 7 diz que "um link não sinalizado também pode ser perigoso".
- As regras ficam em código (uma lista de constantes), não em tabela, no MVP. Não há tela de administração, então não há endpoint para editar regras.

**Análise de link.** A API **não acessa o endereço** enviado pelo usuário (nem segue redirecionamentos). Isso evita expor o servidor a ataques (SSRF) e abrir links perigosos. A análise é só sobre o texto da URL (domínio, encurtador) e da mensagem. Consequência: o destino real de um link encurtado não é descoberto.

**Catálogo de golpes (`scamType`).** Vem das telas: "Alguém diz ser seu filho" (`FakeRelative`) e entrega retida com taxa (`FakeDelivery`). O catálogo é uma lista fixa em código. Não há endpoint de catálogo: a aba Aprender e a tela "Veja como confirmar uma identidade" não foram entregues (ver "Em aberto").

## Respostas e decisões (09/12/2026)

| Assunto | Decisão | Quem |
| --- | --- | --- |
| Login | Sem login e senha; **login anônimo do Supabase** | Luciano (sem login) e Marco (anônimo) |
| Dados do usuário | Só as informações da tela 1. **Nome e telefone obrigatórios; e-mail opcional** | Marco |
| Palavra-chave | **Uma por usuário** (campo `keyword`) | Marco |
| Contatos de emergência | Nome e telefone obrigatórios, **mesmo peso entre todos, sem contato principal**; o usuário escolhe quem chamar quando o alarme tocar | Marco, explicando o que o Luciano quis dizer |
| Análises | **Estão no MVP** (isto corrige a leitura anterior de que ficariam para depois) | Marco |
| Verificação guiada | Perguntas fixas, mockadas no app | Luciano |
| Regras de `/api/me` | "Pode fazer da sua melhor forma... o frontend consome na regra criada" | Luciano |

## Em aberto

1. **Verificação guiada (endpoint 7) e telemetria (endpoint 14) entram no MVP?** Sem eles o app funciona: a API só guardaria as respostas do questionário e eventos anônimos de uso. Proposta: deixar para depois do restante.
2. **Palavra-chave:** é obrigatória? Para que o app a usa (mostrá-la de volta ao usuário, ou comparar com o que alguém diz)? Isso define se ela pode ser guardada com hash (só comparar) ou precisa ficar legível (mostrar). Enquanto isso, o contrato a guarda legível, como segredo. O código da v2 responde isso.
3. **Texto da mensagem analisada:** guardar ou descartar após a análise? Se descartar, quem reabre uma análise pelo histórico não vê a mensagem original (a tela 4 mostra o texto). Proposta atual: `messageText` volta só na resposta do `POST`.
4. **Pré-requisito no Supabase:** o projeto ainda precisa ser criado e o login anônimo ativado nas configurações de autenticação (item que precisa ser conferido no painel).

**Padrões que seguimos, salvo aviso contrário:**
- Faixas de risco `Low` 0-39, `Medium` 40-69, `High` 70-100; pesos e frases das regras como na tabela do motor de análise.
- Eventos de telemetria: os três da tela 5 e 6.
- Catálogo de golpes fixo em código; "Aprenda em 1 minuto" é conteúdo fixo do app.
- Toda análise `High` gera um alerta automaticamente.
- Telefone repetido entre dois contatos do mesmo usuário é rejeitado.
