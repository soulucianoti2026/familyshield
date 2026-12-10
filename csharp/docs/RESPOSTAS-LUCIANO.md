# Respostas do Luciano — SCRUM-17 / CONTRATO-API.md

- **Quem respondeu:** Luciano Azevedo Almeida, relator no Jira, Tech lead e Flutter Dev
- **Quando:** 2026-12-09
- **Canal:** WhatsApp
- **Sobre:** rascunho do contrato da API C# a partir das 8 telas, em `docs/CONTRATO-API.md`
- **Arquivo relacionado:** `CONTRATO-API.md`

## 1. Cadastro (tela 1)

**Pergunta feita:**
A tela pede nome, e-mail e celular, mas não pede senha. Como o usuário entra: código por e-mail/SMS, link mágico ou outro? Isso define o fluxo no Supabase Auth. (Nome e celular ficam na nossa tabela de Usuários.)

**Resposta do Luciano:**
> Não precisa ter login e senha no MVP ainda apenas o cadastro do usuário, os nomes e celulares de contato e a palavra chave.

**Decisão registrada:**
- No MVP, só cadastro, sem login com senha.
- Nome e celular ficam na nossa tabela de `Usuários`.

## 2. Verificação guiada (telas 5 e 6)

**Pergunta feita:**
Proposta: as perguntas ficam fixas no app; a API só recebe as respostas e não recalcula o risco no MVP. Confirma?

**Resposta do Luciano:**
> As perguntas fixas mockadas no app.

**Decisão registrada:**
- Perguntas fixas, mockadas no app.
- A API só recebe as respostas e não recalcula o risco no MVP.
- Segundo o Luciano, sem atenção para o questionário, somente para os itens 1. Cadastro.

## 3. O que fica fora da API C# no MVP (sem endpoint novo)

**Resposta do Luciano:**
> Não se preocupar com isso teremos apenas os itens da resposta 1. Cadastro.

**Decisão registrada:**
- Pedir ajuda funciona só no app, sem registrar na API.
- Configurações ficam só no aparelho.
- A aba Atividade é o histórico de análises (a API devolve a lista).
- "Aprenda em 1 minuto" é conteúdo fixo no app.
- O texto da mensagem do WhatsApp é descartado depois da análise e guardamos só os sinais, sem identificação pessoal.
- Atenção: com isso, ao reabrir uma análise antiga pelo histórico, o app não consegue mostrar a mensagem original.

## 4. Palavra-chave dos contatos de emergência

**Resposta do Luciano:**
> Ela existe no app que fizemos pede pra IA analisar o código no github da v2 e ai ela vai entender.

**Decisão registrada:**
- A palavra-chave existe no app.
- Detalhes não foram definidos na conversa. Verificar no código da v2 no GitHub antes de implementar.

## 5. Regras dos contatos de emergência

**Proposta feita:**
- Até 3 contatos; o contato da posição 1 é sempre o principal (sem troca de principal).
- Se o principal for removido, o seguinte vira o principal.
- Telefone repetido entre dois contatos (ou igual ao do próprio usuário) é rejeitado com erro 400.
- O app cadastra os contatos da tela 2 com 1 a 3 chamadas a `POST /api/emergency-contacts`.

**Resposta do Luciano:**
> Item 5 eu alinho todos os dados são primários.

**Decisão registrada:**
- Regras acima confirmadas.

## 6. Dados do usuário

**Proposta feita:**
- `PUT /api/me` cria o perfil na primeira vez e atualiza nas seguintes (nome e celular; o e-mail vem do Supabase e não é editável).
- `GET /api/me` devolve 404 se o perfil ainda não foi criado, e o app mostra a etapa 1 do cadastro.

**Resposta do Luciano:**
> Pode fazer da sua melhor forma atualiza tudo no contrato e o frontend consome na regra criada.

**Decisão registrada:**
- Regra acima confirmada. Atualizar o contrato e o frontend consome na regra criada.

## Ainda pendente (não respondido)

- **Quem calcula o risco:** o `riskScore`, o `riskLevel` e os `signals` vêm da API Java e a C# só persiste, ou a C# calcula? Se for a Java, qual é o contrato entre as duas?
- **Níveis de risco:** além de "Alto risco", confirmar a faixa `Low` 0-39, `Medium` 40-69, `High` 70-100.
- **Palavra-chave:** detalhes no código da v2 no GitHub.
