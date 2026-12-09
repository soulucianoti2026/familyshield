# Contrato da API C# (SCRUM-17)

Rascunho montado a partir das 8 telas (`docs/telas/FamilyShield.png`). Regra do projeto: **nenhum endpoint sem tela**. O que a tela não deixa claro está em "Falta esclarecer" e deve ser perguntado ao Luciano no Jira antes de implementar.

Escopo da API C# (SCRUM-15): análise de links, domínios e alertas.

## Convenções

- Rotas em inglês, prefixo `/api`. JSON em `camelCase`. IDs são `Guid`.
- **Autenticação:** `Authorization: Bearer <JWT do Supabase>` em todos os endpoints, exceto `/health`. A API só valida o token; cadastro e login ficam no Supabase Auth.
- **Erros:** `ProblemDetails` (RFC 7807). Códigos esperados: `400` validação, `401` sem token ou token inválido, `404` não encontrado (ou de outro usuário), `500` erro inesperado.
- **Risco:** `riskScore` inteiro de 0 a 100 e `riskLevel`. A tela só mostra `High` (92 e 88). Os demais níveis estão em "Falta esclarecer".
- Todo dado pertence ao usuário logado (`sub` do JWT). Um usuário nunca enxerga dado de outro.

## Endpoints propostos

| # | Tela | Método e rota | Resumo | Situação |
|---|---|---|---|---|
| 1 | 3 Início | `GET /api/home` | Resumo da tela inicial | proposto |
| 2 | 4 Análise da mensagem | `POST /api/analyses/messages` | Analisa um texto de mensagem | proposto |
| 3 | 7 Análise do link | `POST /api/analyses/links` | Analisa um link (com a mensagem que o trouxe) | proposto |
| 4 | 4 e 7 | `GET /api/analyses/{id}` | Reabre uma análise já feita | proposto |
| 5 | 3 Início | `GET /api/alerts` | Alertas de alto risco do usuário | proposto |
| 6 | 5 Verificação guiada | `POST /api/analyses/{id}/verification` | Envia as respostas do questionário | bloqueado (ver dúvidas 5 e 6) |
| 7 | 1 e 8 | `GET /api/me` e `PUT /api/me` | Perfil do usuário (nome, e-mail, celular) | bloqueado (dúvida 1) |
| 8 | 8 Configurações | `GET /api/settings` e `PUT /api/settings` | Preferências e permissões | bloqueado (dúvida 8) |

### 1. `GET /api/home` (tela 3)

Devolve o que o Início mostra.
- Resposta `200`: `userName`, `protectionActive` (bool), `analysesToday` (int, "12"), `attentionRequests` (int, "2"), `latestAlert` (alerta mais recente em aberto, ou `null`).
- Erros: `401`.
- Obs.: "Aprenda em 1 minuto" e a barra de abas não entram aqui (ver dúvida 9).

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

**Formato da análise (resposta dos itens 2, 3 e 4)**

| Campo | Tipo | Exemplo da tela |
|---|---|---|
| `id` | Guid | |
| `type` | `Message` ou `Link` | |
| `riskScore` | int 0-100 | 92 / 88 |
| `riskLevel` | `High` (outros a definir) | "ALTO RISCO" |
| `headline` | texto | "Não pague por enquanto." / "Não abra este link." |
| `summary` | texto | "Há sinais de falsa identidade..." |
| `channel` | texto | "WhatsApp" |
| `sender` | texto ou null | "Número desconhecido" |
| `messageText` | texto | "Pai, sou eu. Troquei de número..." |
| `url` | texto ou null | "https://bit.ly/entrega-demo" |
| `signals` | lista de `{ title, detail }` | "Identidade não confirmada", "Pressão para agir", "Pedido inesperado"; "Destino oculto", "Urgência e cobrança inesperada" |
| `createdAt` | data e hora (UTC) | "Hoje, 09:41" |

### 5. `GET /api/alerts` (tela 3)

- Parâmetro opcional: `status=open`.
- Resposta `200`: lista de `{ id, analysisId, riskLevel, title, summary, createdAt }`. Exemplo da tela: "Alguém diz ser seu filho" com "Ver análise e receber orientação".
- Erros: `401`.

## Falta esclarecer (perguntas para o Luciano, no Jira)

1. **Cadastro (tela 1):** a tela pede nome, e-mail e celular, mas **não pede senha**. Como o usuário entra: código por e-mail/SMS, link mágico ou outro? Isso define o fluxo no Supabase Auth. E nome e celular ficam no Supabase ou na nossa tabela `Usuários`?
2. **Contatos de confiança (tela 2):** cadastrar até 3 contatos (nome, vínculo, telefone) não é análise de link, domínio ou alerta. Quem é o dono, a API C#, a API Java ou o Supabase direto pelo app? Se for a C#, precisamos de uma tabela de contatos (não prevista no `CLAUDE.md`).
3. **Quem calcula o risco:** o `riskScore`, o `riskLevel` e os `signals` vêm da API Java (regras e golpes) e a C# só persiste, ou a C# calcula? Se for a Java, qual é o contrato entre as duas?
4. **Níveis de risco:** além de "Alto risco", quais existem (ex.: `Low`, `Medium`)? Qual a faixa de pontos de cada um?
5. **Verificação guiada (tela 5):** as perguntas ("Esse número já estava salvo?" etc.) são fixas no app ou vêm da API? São sempre 3 passos? Só vimos o passo 2.
6. **Resultado da verificação:** o que muda depois das respostas (a tela 6 "Na dúvida, peça companhia")? A API recalcula o risco ou só registra as respostas?
7. **Pedir ajuda (tela 6):** a contagem de 15 segundos e a ligação são só do app, ou a API precisa registrar o pedido de ajuda (telemetria)?
8. **Configurações (tela 8):** os interruptores (notificações do WhatsApp, alertas de segurança, ligação automática) ficam na API ou só no aparelho? "Conta e cobrança" e "Gerenciar dados e consentimentos" estão no escopo do MVP?
9. **Abas Atividade e Aprender:** não há tela. Atividade seria o histórico de análises (o `CLAUDE.md` diz que histórico faz parte do escopo). Haverá tela? E o conteúdo "Aprenda em 1 minuto" vem da API?
10. **Notificações do WhatsApp:** o app lê as notificações no Android e envia o texto para análise? Se sim, o texto fica guardado ou é descartado após a análise (a tela de privacidade diz "métricas sem identificação pessoal")?
