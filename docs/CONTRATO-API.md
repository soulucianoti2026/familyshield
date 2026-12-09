# Contrato da API C# (SCRUM-17)

Rascunho montado a partir das 8 telas (`docs/telas/FamilyShield.png`). Regra do projeto: **nenhum endpoint sem tela**. O que a tela não deixa claro está em "Falta esclarecer" e deve ser perguntado no Jira antes de implementar: ao Luciano (app e design: perguntas 1, 4 e 5) e ao ewerthon_melo (API Java: perguntas 2 e 3).

Escopo da API C# (SCRUM-15): análise de links, domínios e alertas.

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

## Falta esclarecer

1. **Cadastro (tela 1):** a tela pede nome, e-mail e celular, mas **não pede senha**. Como o usuário entra: código por e-mail/SMS, link mágico ou outro? Isso define o fluxo no Supabase Auth. (Nome e celular ficam na nossa tabela `Usuários`, conforme o pedido do Luciano: endpoints 8 e 9.)
2. **Quem calcula o risco:** o `riskScore`, o `riskLevel` e os `signals` vêm da API Java (regras e golpes) e a C# só persiste, ou a C# calcula? Se for a Java, qual é o contrato entre as duas?
3. **Níveis de risco:** além de "Alto risco", pode confirmar essa faixa? `Low` 0-39, `Medium` 40-69, `High` 70-100.
4. **Verificação guiada (telas 5 e 6):** perguntas fixas no app, a API só recebe as respostas e não recalcula o risco no MVP. Confirma?
5. **O resto fica assim no MVP, sem precisar de endpoint novo:** pedir ajuda só no app, sem registrar na API; configurações só no aparelho; aba Atividade é o histórico que já temos; "Aprenda em 1 minuto" é conteúdo fixo no app; e o texto do WhatsApp é descartado depois da análise, guardando só os sinais sem identificação pessoal.
6. **Palavra-chave dos contatos de emergência:** o pedido menciona uma "palavra-chave", mas ela não aparece em nenhuma das 8 telas, então **não há campo nem endpoint para ela no contrato**. É uma palavra combinada com a família para confirmar identidade (uma por usuário ou uma por contato)? Em qual tela ela é cadastrada e usada? Se for confirmada, a proposta é um campo opcional `keyword` no contato, tratado como segredo (fora dos logs; devolvido só no endpoint do contato, nunca na listagem).
7. **Regras dos contatos:** o contato principal pode ser trocado pelo usuário (hoje é sempre o da posição 1)? O mesmo telefone pode se repetir em dois contatos, ou ser o do próprio usuário? Não há tela para essas situações, então a proposta é: não há troca de principal e telefone repetido é rejeitado com `400`.
