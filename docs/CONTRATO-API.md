# Contrato da API C# (SCRUM-17)

Rascunho montado a partir das 8 telas (`docs/telas/FamilyShield.png`). Regra do projeto: **nenhum endpoint sem tela**. O que a tela não deixa claro está em "Falta esclarecer" e deve ser perguntado ao Luciano no Jira antes de implementar.

Escopo da API C# (SCRUM-15) **e da parte que seria da API Java (SCRUM-16)**: análise de links, domínios e alertas, mais regras de risco, catálogo de golpes e telemetria. A decisão de 09/12/2026 é entregar a API completa em C#, sem API Java. O Jira só descreve a parte Java como "regras, golpes e telemetria" (SCRUM-16); o que ela contém aqui foi derivado das telas.

## Convenções

- Rotas em inglês, prefixo `/api`. JSON em `camelCase`. IDs são `Guid`.
- **Autenticação:** `Authorization: Bearer <JWT do Supabase>` em todos os endpoints, exceto `/health`. A API só valida o token; cadastro e login ficam no Supabase Auth.
- **Erros:** `ProblemDetails` (RFC 7807). Códigos esperados: `400` validação, `401` sem token ou token inválido, `404` não encontrado (ou de outro usuário), `500` erro inesperado.
- **Risco:** `riskScore` inteiro de 0 a 100 e `riskLevel`. A tela só mostra `High` (92 e 88). As faixas de cada nível estão propostas na pergunta 3 de "Falta esclarecer".
- Todo dado pertence ao usuário logado (`sub` do JWT). Um usuário nunca enxerga dado de outro.

## Endpoints propostos

| # | Tela | Método e rota | Resumo | Situação |
| --- | --- | --- | --- | --- |
| 1 | 3 Início | `GET /api/home` | Resumo da tela inicial | proposto |
| 2 | 4 Análise da mensagem | `POST /api/analyses/messages` | Analisa um texto de mensagem | proposto |
| 3 | 7 Análise do link | `POST /api/analyses/links` | Analisa um link (com a mensagem que o trouxe) | proposto |
| 4 | 4 e 7 | `GET /api/analyses/{id}` | Reabre uma análise já feita | proposto |
| 5 | Aba Atividade (sem tela própria) | `GET /api/analyses` | Histórico de análises, mais recentes primeiro, paginado | proposto (depende da pergunta 5) |
| 6 | 3 Início | `GET /api/alerts` | Alertas de alto risco do usuário | proposto |
| 7 | 5 e 6 Verificação guiada | `POST /api/analyses/{id}/verification` | Registra as respostas do questionário | proposto (depende da pergunta 4) |
| 8 | 1 e 8 | `GET /api/me` | Dados do usuário logado | proposto (pedido do Luciano) |
| 9 | 1 e 8 | `PUT /api/me` | Cria ou atualiza nome e celular do usuário | proposto (pedido do Luciano) |
| 10 | 2 e 8 | `GET /api/emergency-contacts` | Lista os contatos de emergência (até 3) | proposto (pedido do Luciano) |
| 11 | 2 | `POST /api/emergency-contacts` | Cadastra um contato de emergência | proposto (pedido do Luciano) |
| 12 | 2 e 8 | `PUT /api/emergency-contacts/{id}` | Edita um contato | proposto (pedido do Luciano) |
| 13 | 2 e 8 | `DELETE /api/emergency-contacts/{id}` | Remove um contato | proposto (pedido do Luciano) |
| 14 | 5, 6 e 8 | `POST /api/telemetry/events` | Recebe eventos anônimos de uso (telemetria) | proposto (ex-API Java; depende das perguntas 9 e 10) |

Fora da API C# no MVP, se a pergunta 5 for confirmada: pedir ajuda (tela 6) e configurações (tela 8). Os contatos de emergência **entram** na API a pedido do Luciano (a tela 2 os cadastra; as telas 6 e 8 os usam). O antigo `/api/settings` continua fora da lista.

### 1. `GET /api/home` (tela 3)

Devolve o que o Início mostra.

- Resposta `200`: `userName`, `protectionActive` (bool), `analysesToday` (int, "12"), `attentionRequests` (int, "2"), `latestAlert` (alerta mais recente em aberto, ou `null`).
- Erros: `401`.
- Obs.: "Aprenda em 1 minuto" é conteúdo fixo do app (pergunta 5) e não entra aqui.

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
| `scamType` | `FakeRelative`, `FakeDelivery` ou `Unknown` (lista a definir) | alerta "Alguém diz ser seu filho" (tela 3); link de entrega retida (tela 7). Ver pergunta 11 |
| `headline` | texto | "Não pague por enquanto." / "Não abra este link." |
| `summary` | texto | "Há sinais de falsa identidade..." |
| `channel` | texto | "WhatsApp" |
| `sender` | texto ou null | "Número desconhecido" |
| `messageText` | texto ou null | "Pai, sou eu. Troquei de número..." (**só vem preenchido se o texto for guardado**; se for descartado após a análise, a resposta de `POST` ainda o devolve, mas `GET` devolve `null`. Ver pergunta 5) |
| `url` | texto ou null | "https://bit.ly/entrega-demo" |
| `signals` | lista de `{ title, detail }` | "Identidade não confirmada", "Pressão para agir", "Pedido inesperado"; "Destino oculto", "Urgência e cobrança inesperada" |
| `createdAt` | data e hora (UTC) | "Hoje, 09:41" |

### 6. `GET /api/alerts` (tela 3)

- Parâmetro opcional: `status=open`.
- Resposta `200`: lista de `{ id, analysisId, riskLevel, title, summary, createdAt }`. Exemplo da tela: "Alguém diz ser seu filho" com "Ver análise e receber orientação".
- Erros: `401`.
- Regra proposta: um alerta é criado **automaticamente** quando uma análise termina com `riskLevel = High`. O app não cria alertas (não há tela para isso). Ver pergunta 12.

### 7. `POST /api/analyses/{id}/verification` (telas 5 e 6)

- Recebe: `answers`, lista de `{ questionKey, answer }`. Exemplos da tela 5: `knownNumber` (`Yes`/`No`) e `confirmedRequest` (`Yes`, `No` ou `NoContact`). As perguntas ficam fixas no app; a API só guarda as respostas e **não recalcula o risco** no MVP (pergunta 4).
- Resposta `204` sem corpo. `404` se a análise não existir ou for de outro usuário; `400` se faltar resposta.

### 8. `GET /api/me` (telas 1 e 8)

Devolve os dados do usuário logado. O cadastro e o login ficam no Supabase Auth; aqui ficam só os dados de perfil que o app pede.

- Resposta `200`: `id` (o `sub` do JWT), `fullName`, `email`, `phone`, `createdAt`.
- `email` vem do token do Supabase e **não é editável** por esta API.
- `404` se o perfil ainda não foi criado. O app entende que precisa mostrar a etapa 1 do cadastro (tela 1) e chamar o `PUT`.
- Erros: `401`.

### 9. `PUT /api/me` (telas 1 e 8)

Cria o perfil na primeira vez e atualiza nas seguintes (mesma chamada, para o app não precisar saber se o perfil já existe).

- Recebe: `fullName` (obrigatório, 2 a 100 caracteres), `phone` (obrigatório, celular brasileiro com DDD).
- Resposta `200`: o mesmo formato do `GET /api/me`.
- Erros: `400` nome ou celular inválidos; `401`.
- Origem na tela: "Como você se chama?" e "Seu celular" (tela 1); "Editar meus dados" (tela 8).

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
- `riskLevel` pelas faixas da pergunta 3 (`Low` 0-39, `Medium` 40-69, `High` 70-100).
- Sem nenhum sinal, o resultado é `Low`, mas o texto **não pode afirmar que é seguro**: a tela 7 diz que "um link não sinalizado também pode ser perigoso".
- As regras ficam em código (uma lista de constantes), não em tabela, no MVP. Não há tela de administração, então não há endpoint para editar regras.

**Análise de link.** A API **não acessa o endereço** enviado pelo usuário (nem segue redirecionamentos). Isso evita expor o servidor a ataques (SSRF) e abrir links perigosos. A análise é só sobre o texto da URL (domínio, encurtador) e da mensagem. Consequência: o destino real de um link encurtado não é descoberto.

**Catálogo de golpes (`scamType`).** Vem das telas: "Alguém diz ser seu filho" (`FakeRelative`) e entrega retida com taxa (`FakeDelivery`). O catálogo é uma lista fixa em código. Não há endpoint de catálogo: a aba Aprender e a tela "Veja como confirmar uma identidade" não foram entregues (pergunta 11).

## Falta esclarecer

1. **Cadastro (tela 1):** a tela pede nome, e-mail e celular, mas **não pede senha**. Como o usuário entra: código por e-mail/SMS, link mágico ou outro? Isso define o fluxo no Supabase Auth. (Nome e celular ficam na nossa tabela `Usuários`, conforme o pedido do Luciano: endpoints 8 e 9.)
2. **Quem calcula o risco:** **resolvido em 09/12/2026.** A API C# calcula tudo (seção "Motor de análise"); não haverá API Java.
3. **Níveis de risco** (agora decididos por nós e pelo Luciano, não mais pela Java): além de "Alto risco", pode confirmar essa faixa? `Low` 0-39, `Medium` 40-69, `High` 70-100.
4. **Verificação guiada (telas 5 e 6):** perguntas fixas no app, a API só recebe as respostas e não recalcula o risco no MVP. Confirma?
5. **O resto fica assim no MVP, sem precisar de endpoint novo:** pedir ajuda só no app, sem registrar na API; configurações só no aparelho; aba Atividade é o histórico que já temos; "Aprenda em 1 minuto" é conteúdo fixo no app; e o texto do WhatsApp é descartado depois da análise, guardando só os sinais sem identificação pessoal.
6. **Palavra-chave dos contatos de emergência:** o pedido menciona uma "palavra-chave", mas ela não aparece em nenhuma das 8 telas, então **não há campo nem endpoint para ela no contrato**. É uma palavra combinada com a família para confirmar identidade (uma por usuário ou uma por contato)? Em qual tela ela é cadastrada e usada? Se for confirmada, a proposta é um campo opcional `keyword` no contato, tratado como segredo (fora dos logs; devolvido só no endpoint do contato, nunca na listagem).
7. **Regras dos contatos:** o contato principal pode ser trocado pelo usuário (hoje é sempre o da posição 1)? O mesmo telefone pode se repetir em dois contatos, ou ser o do próprio usuário? Não há tela para essas situações, então a proposta é: não há troca de principal e telefone repetido é rejeitado com `400`.
8. **Pesos e frases das regras:** os pesos e as frases de detecção da seção "Motor de análise" foram escolhidos para reproduzir os exemplos das telas. Alguém do time (Luciano ou quem conhece golpes) pode revisar a lista de sinais e o que cada um detecta?
9. **Eventos de telemetria:** além de iniciar/cancelar a ligação (tela 6) e concluir a verificação (tela 5), quais outros eventos devem ser medidos? Se não houver mais nenhum, a lista fica com esses três.
10. **Consentimento da telemetria:** a tela 8 tem "Gerenciar dados e consentimentos". O app só envia eventos se o usuário permitir? A API aceita eventos sem checar isso (a decisão é do app); confirma?
11. **Catálogo de golpes e aba Aprender:** o conteúdo educativo ("Aprenda em 1 minuto", "Veja como confirmar uma identidade") vem da API ou é fixo no app? Se vier da API, precisamos da tela para definir o endpoint (por exemplo, `GET /api/scams`).
12. **Alertas automáticos:** confirma que um alerta nasce sozinho de toda análise `High`, e que o alerta sai da tela Início quando o usuário abre a análise ou conclui a verificação? Não há tela que mostre como um alerta é encerrado.