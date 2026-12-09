# Contrato da API C# (SCRUM-17)

Rascunho montado a partir das 8 telas (`docs/telas/FamilyShield.png`). Regra do projeto: **nenhum endpoint sem tela**. O que a tela não deixa claro está em "Em aberto" e deve ser perguntado ao Luciano antes de implementar.

Escopo da API C# (SCRUM-15) **e da parte que seria da API Java (SCRUM-16)**: análise de links, domínios e alertas, mais regras de risco, catálogo de golpes e telemetria. A decisão de 09/12/2026 é entregar a API completa em C#, sem API Java. O Jira só descreve a parte Java como "regras, golpes e telemetria" (SCRUM-16); o que ela contém aqui foi derivado das telas.

## Escopo do MVP (respostas do Luciano, 09/12/2026)

Pelo WhatsApp (`docs/RESPOSTAS-LUCIANO.md`), o Luciano respondeu que no MVP "não precisa ter login e senha, apenas o cadastro do usuário, os nomes e celulares de contato e a palavra chave", e que "teremos apenas os itens da resposta 1. Cadastro".

Leitura adotada neste contrato: **o MVP cobre só as telas 1 e 2 (cadastro e contatos) e a palavra-chave.**
- **No MVP:** endpoints 8 a 13 (dados do usuário e contatos de emergência). A palavra-chave entra quando seus detalhes forem conhecidos (pergunta 2 de "Em aberto").
- **Adiado (fora do MVP):** endpoints 1 a 7 e 14 e o motor de análise. Continuam descritos abaixo para a etapa seguinte, mas **não serão implementados agora**.

Essa leitura é a nossa; a resposta do Luciano é curta. Ela está na pergunta 1 de "Em aberto" para confirmação.

## Convenções

- Rotas em inglês, prefixo `/api`. JSON em `camelCase`. IDs são `Guid`.
- **Autenticação:** `Authorization: Bearer <JWT>` em todos os endpoints, exceto `/health`. Como o MVP não terá login com senha, **como o app obtém o token está em aberto** (pergunta 3). A proposta é o login anônimo do Supabase Auth (sem senha), com a API validando o JWT emitido por ele.
- **Erros:** `ProblemDetails` (RFC 7807). Códigos esperados: `400` validação, `401` sem token ou token inválido, `404` não encontrado (ou de outro usuário), `500` erro inesperado.
- **Risco:** `riskScore` inteiro de 0 a 100 e `riskLevel`. A tela só mostra `High` (92 e 88). As faixas de cada nível estão propostas na lista "Adiado" de "Em aberto".
- Todo dado pertence ao usuário logado (`sub` do JWT). Um usuário nunca enxerga dado de outro.

## Endpoints propostos

| # | Tela | Método e rota | Resumo | Situação |
| --- | --- | --- | --- | --- |
| 1 | 3 Início | `GET /api/home` | Resumo da tela inicial | adiado (fora do MVP) |
| 2 | 4 Análise da mensagem | `POST /api/analyses/messages` | Analisa um texto de mensagem | adiado (fora do MVP) |
| 3 | 7 Análise do link | `POST /api/analyses/links` | Analisa um link (com a mensagem que o trouxe) | adiado (fora do MVP) |
| 4 | 4 e 7 | `GET /api/analyses/{id}` | Reabre uma análise já feita | adiado (fora do MVP) |
| 5 | Aba Atividade (sem tela própria) | `GET /api/analyses` | Histórico de análises, mais recentes primeiro, paginado | adiado (fora do MVP) |
| 6 | 3 Início | `GET /api/alerts` | Alertas de alto risco do usuário | adiado (fora do MVP) |
| 7 | 5 e 6 Verificação guiada | `POST /api/analyses/{id}/verification` | Registra as respostas do questionário | adiado (fora do MVP) |
| 8 | 1 e 8 | `GET /api/me` | Dados do usuário logado | no MVP |
| 9 | 1 e 8 | `PUT /api/me` | Cria ou atualiza nome e celular do usuário | no MVP |
| 10 | 2 e 8 | `GET /api/emergency-contacts` | Lista os contatos de emergência (até 3) | no MVP |
| 11 | 2 | `POST /api/emergency-contacts` | Cadastra um contato de emergência | no MVP |
| 12 | 2 e 8 | `PUT /api/emergency-contacts/{id}` | Edita um contato | no MVP |
| 13 | 2 e 8 | `DELETE /api/emergency-contacts/{id}` | Remove um contato | no MVP |
| 14 | 5, 6 e 8 | `POST /api/telemetry/events` | Recebe eventos anônimos de uso (telemetria) | adiado (fora do MVP) |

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
| `scamType` | `FakeRelative`, `FakeDelivery` ou `Unknown` (lista a definir) | alerta "Alguém diz ser seu filho" (tela 3); link de entrega retida (tela 7). Item adiado (catálogo de golpes) |
| `headline` | texto | "Não pague por enquanto." / "Não abra este link." |
| `summary` | texto | "Há sinais de falsa identidade..." |
| `channel` | texto | "WhatsApp" |
| `sender` | texto ou null | "Número desconhecido" |
| `messageText` | texto ou null | "Pai, sou eu. Troquei de número..." (**só vem preenchido se o texto for guardado**; se for descartado após a análise, a resposta de `POST` ainda o devolve, mas `GET` devolve `null`. Item adiado) |
| `url` | texto ou null | "https://bit.ly/entrega-demo" |
| `signals` | lista de `{ title, detail }` | "Identidade não confirmada", "Pressão para agir", "Pedido inesperado"; "Destino oculto", "Urgência e cobrança inesperada" |
| `createdAt` | data e hora (UTC) | "Hoje, 09:41" |

### 6. `GET /api/alerts` (tela 3)

- Parâmetro opcional: `status=open`.
- Resposta `200`: lista de `{ id, analysisId, riskLevel, title, summary, createdAt }`. Exemplo da tela: "Alguém diz ser seu filho" com "Ver análise e receber orientação".
- Erros: `401`.
- Regra proposta: um alerta é criado **automaticamente** quando uma análise termina com `riskLevel = High`. O app não cria alertas (não há tela para isso). Item adiado.

### 7. `POST /api/analyses/{id}/verification` (telas 5 e 6)

- Recebe: `answers`, lista de `{ questionKey, answer }`. Exemplos da tela 5: `knownNumber` (`Yes`/`No`) e `confirmedRequest` (`Yes`, `No` ou `NoContact`). As perguntas ficam fixas no app; a API só guarda as respostas e **não recalcula o risco**. O Luciano confirmou que as perguntas são fixas no app.
- Resposta `204` sem corpo. `404` se a análise não existir ou for de outro usuário; `400` se faltar resposta.

### 8. `GET /api/me` (telas 1 e 8)

Devolve os dados do usuário logado. A identidade (o token) vem do Supabase Auth; aqui ficam os dados de perfil que o app pede. O Luciano delegou as regras deste endpoint ("pode fazer da sua melhor forma... o frontend consome na regra criada").

- Resposta `200`: `id` (o `sub` do JWT), `fullName`, `email`, `phone`, `createdAt`.
- `email` é informado pelo usuário no cadastro (tela 1) e guardado na nossa tabela, porque sem login o token não traz e-mail. Se um dia houver login, o e-mail passa a vir do token e a ser somente leitura.
- `404` se o perfil ainda não foi criado. O app entende que precisa mostrar a etapa 1 do cadastro (tela 1) e chamar o `PUT`.
- Erros: `401`.

### 9. `PUT /api/me` (telas 1 e 8)

Cria o perfil na primeira vez e atualiza nas seguintes (mesma chamada, para o app não precisar saber se o perfil já existe).

- Recebe: `fullName` (obrigatório, 2 a 100 caracteres), `email` (obrigatório, formato de e-mail válido), `phone` (obrigatório, celular brasileiro com DDD).
- Resposta `200`: o mesmo formato do `GET /api/me`.
- Erros: `400` nome, e-mail ou celular inválidos; `401`.
- Origem na tela: "Como você se chama?", "Seu e-mail" e "Seu celular" (tela 1); "Editar meus dados" (tela 8).

### 10. `GET /api/emergency-contacts` (telas 2 e 8)

- Resposta `200`: lista com no máximo 3 itens, ordenada por `position`. Cada item: `id`, `name`, `relationship`, `phone`, `position` (1 a 3), `isPrimary` (true no contato 1).
- Uso: tela 8 ("1 de 3 contatos cadastrados"), tela 6 (nome e telefone do contato principal, "Vou chamar Ana").
- Erros: `401`.

### 11. `POST /api/emergency-contacts` (tela 2)

- Recebe: `name` (obrigatório, 2 a 100 caracteres), `relationship` (obrigatório, até 50 caracteres, ex.: "Filha"), `phone` (obrigatório, celular brasileiro com DDD).
- Resposta `201`: o contato criado. A `position` é a primeira vaga livre; o contato na posição 1 é o principal.
- Erros: `400` campo inválido; `409` o usuário já tem 3 contatos; `401`.
- Obs.: a tela 2 salva até 3 contatos de uma vez ("Salvar e proteger meu celular"). O app faz 1 a 3 chamadas a este endpoint. Só o contato 1 é obrigatório.

### 12. `PUT /api/emergency-contacts/{id}` (telas 2 e 8)

- Recebe: `name`, `relationship`, `phone` (mesmas regras do `POST`).
- Resposta `200`: o contato atualizado. `404` se não existir ou for de outro usuário.

### 13. `DELETE /api/emergency-contacts/{id}`

- Resposta `204`. `404` se não existir ou for de outro usuário.
- Regra proposta: se o contato principal for removido, o contato seguinte passa a ser o principal (a posição 1 nunca fica vazia enquanto houver contato).

> Contatos de emergência não são análise de link, domínio ou alerta, e a tabela correspondente não está prevista no `CLAUDE.md`. Entram por pedido do Luciano (tech lead); o `CLAUDE.md` deve ser atualizado para listar `Usuários` e `Contatos de emergência` entre as tabelas.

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
- `riskLevel` pelas faixas propostas (adiado: `Low` 0-39, `Medium` 40-69, `High` 70-100).
- Sem nenhum sinal, o resultado é `Low`, mas o texto **não pode afirmar que é seguro**: a tela 7 diz que "um link não sinalizado também pode ser perigoso".
- As regras ficam em código (uma lista de constantes), não em tabela, no MVP. Não há tela de administração, então não há endpoint para editar regras.

**Análise de link.** A API **não acessa o endereço** enviado pelo usuário (nem segue redirecionamentos). Isso evita expor o servidor a ataques (SSRF) e abrir links perigosos. A análise é só sobre o texto da URL (domínio, encurtador) e da mensagem. Consequência: o destino real de um link encurtado não é descoberto.

**Catálogo de golpes (`scamType`).** Vem das telas: "Alguém diz ser seu filho" (`FakeRelative`) e entrega retida com taxa (`FakeDelivery`). O catálogo é uma lista fixa em código. Não há endpoint de catálogo: a aba Aprender e a tela "Veja como confirmar uma identidade" não foram entregues (item adiado).

## Respostas do Luciano (09/12/2026, `docs/RESPOSTAS-LUCIANO.md`)

| Assunto | O que ele respondeu | Como ficou aqui |
| --- | --- | --- |
| Cadastro e login | Sem login e senha no MVP; só cadastro do usuário, contatos e palavra-chave | Escopo do MVP (seção acima) |
| Verificação guiada | Perguntas fixas, mockadas no app | Endpoint 7 continua descrito, mas adiado |
| O que fica fora da API | "Teremos apenas os itens da resposta 1. Cadastro" | Endpoints 1 a 7 e 14 adiados (ver pergunta 1 abaixo) |
| Palavra-chave | Existe no app; ver o código da v2 no GitHub | Pendente (pergunta 2) |
| Regras dos contatos | "Item 5 eu alinho todos os dados são primários" | Resposta ambígua (pergunta 4) |
| Dados do usuário | "Pode fazer da sua melhor forma... o frontend consome na regra criada" | Endpoints 8 e 9 valem como descritos, com o e-mail ajustado |
| Risco e faixas | Sem resposta | Adiado junto com a análise; a API C# calcula (decisão nossa) |

## Em aberto

1. **Confirmar o escopo do MVP.** Lemos "teremos apenas os itens da resposta 1. Cadastro" como: só usuário, contatos e palavra-chave. As análises, alertas, início e telemetria ficariam para depois. O arquivo de respostas registra para o item 3 as decisões da nossa proposta (pedir ajuda só no app, configurações no aparelho, texto da mensagem descartado etc.), mas a frase dele só confirma "apenas o cadastro". Está certo ler assim?
2. **Palavra-chave.** O Luciano diz que ela existe no app da v2. Precisamos do código (link do GitHub ou pasta local) para saber: é uma por usuário ou por contato? Onde é cadastrada e para que é usada? Quando soubermos, ela entra como campo, tratada como segredo (fora dos logs).
3. **Como o app obtém o token sem login?** O contrato foi feito com JWT em todos os endpoints. Sem login com senha, a proposta é o **login anônimo do Supabase Auth**: o app cria uma sessão sem senha e a API valida o token. Limite: se o usuário reinstalar o app, perde a conta. Alternativa: a própria API emitir o token no cadastro (era a ideia original). Precisa de decisão antes de implementar a autenticação.
4. **Contato principal.** A resposta do Luciano ("todos os dados são primários") pode significar que todos os contatos têm o mesmo peso, o que contradiz a regra proposta (o da posição 1 é o principal, como nas telas 2 e 6: "Contato principal"). Qual vale? Enquanto isso, a regra proposta segue: até 3 contatos, o da posição 1 é o principal, o seguinte assume se ele for removido, telefone repetido é rejeitado com `400`.
5. **Telefone e e-mail do usuário:** a tela 1 pede os dois. Ambos são obrigatórios? O e-mail precisa ser único entre usuários?

**Adiado até as análises entrarem no escopo** (sem pergunta ao Luciano por enquanto):
- Faixas de risco (`Low` 0-39, `Medium` 40-69, `High` 70-100) e pesos e frases das regras.
- Eventos e consentimento da telemetria.
- Catálogo de golpes e aba Aprender.
- Alertas automáticos para toda análise `High`.
- O texto da mensagem ser descartado depois da análise (o histórico não mostraria a mensagem original).