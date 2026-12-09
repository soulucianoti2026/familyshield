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
| 8 | 1 e 8 | `GET /api/me` e `PUT /api/me` | Perfil do usuário (nome, e-mail, celular) | bloqueado (pergunta 1) |

Fora da API C# no MVP, se a pergunta 5 for confirmada: contatos de confiança (tela 2), pedir ajuda (tela 6) e configurações (tela 8). Por isso o antigo `/api/settings` saiu da lista.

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

### 8. `GET /api/me` e `PUT /api/me`

- Bloqueado até a pergunta 1 ser respondida (onde ficam nome e celular).

## Falta esclarecer

1. **Cadastro (tela 1):** a tela pede nome, e-mail e celular, mas **não pede senha**. Como o usuário entra: código por e-mail/SMS, link mágico ou outro? Isso define o fluxo no Supabase Auth. E nome e celular ficam no Supabase ou na nossa tabela `Usuários`?
2. **Quem calcula o risco:** o `riskScore`, o `riskLevel` e os `signals` vêm da API Java (regras e golpes) e a C# só persiste, ou a C# calcula? Se for a Java, qual é o contrato entre as duas?
3. **Níveis de risco:** além de "Alto risco", pode confirmar essa faixa? `Low` 0-39, `Medium` 40-69, `High` 70-100.
4. **Verificação guiada (telas 5 e 6):** perguntas fixas no app, a API só recebe as respostas e não recalcula o risco no MVP. Confirma?
5. **O resto fica assim no MVP, sem precisar de endpoint novo:** contatos de confiança fora da API C#; pedir ajuda só no app, sem registrar na API; configurações só no aparelho; aba Atividade é o histórico que já temos; "Aprenda em 1 minuto" é conteúdo fixo no app; e o texto do WhatsApp é descartado depois da análise, guardando só os sinais sem identificação pessoal.