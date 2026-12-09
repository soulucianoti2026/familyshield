# FamilyShield - Core — CLAUDE.md (rascunho pronto para copiar)

> Copiar este arquivo para a raiz da pasta do projeto local com o nome
> `CLAUDE.md`. Ele é o contexto do agente de código (Claude Code) para o
> trabalho do Marco. Trabalho local por enquanto; o repositório remoto
> ainda não está definido.

## Projeto

- Hackathon +Devs2Blu — equipe FamilyShield - Core.
- API em C# — Serviço de Análise de Links, Domínios e Alertas, incluindo
  regras de risco, catálogo de golpes e telemetria (a API Java prevista na
  SCRUM-16 não será entregue; decisão de 09/12/2026, a API é toda em C#).
- Marco Antônio da Silva Fernandes — Backend Dev / API C#.
- Relator das tarefas no Jira: Luciano Azevedo Almeida (Tech lead e Flutter Dev).
- Telas do app: Luciano, no Figma — são a base do contrato.

## Ordem das tarefas (Jira — FamilyShield - Core)

1. **SCRUM-17** — Criar o contrato da API a partir das telas e funções do app.
2. **SCRUM-15** — Desenvolver a API C# em si (História-pai; a SCRUM-17 é subtarefa dela).
3. **SCRUM-18** — Swagger de Dev.
4. **SCRUM-19** — Swagger de Prod.

Não começar pelo Swagger (SCRUM-18/19): ele documenta uma API que ainda
não existe.

## Regra principal da SCRUM-17

- Contrato por tela/fluxo do Figma: endpoint, método, o que recebe,
  o que devolve, campos obrigatórios e erros esperados.
- **Não inventar endpoint sem tela.** Se uma tela não deixar claro o que
  a API deve fazer — regra, validação ou fluxo que não aparece na tela —
  anotar em "Falta esclarecer" e perguntar ao Luciano no Jira antes de
  definir o endpoint.
- Domínios da API: análise de links, domínios e alertas (com regras de
  risco, golpes e telemetria), mais dados do usuário e contatos de
  emergência, estes dois a pedido do Luciano. Se um endpoint não se
  encaixar nesses domínios, desconfiar — pode estar fora do escopo.
- O contrato vigente fica em `docs/CONTRATO-API.md`.

## Arquitetura decidida para o MVP

- Fluxo: App Flutter (iOS/Android) → AWS API Gateway → AWS Lambda / App Runner (API C#) → Supabase PostgreSQL.
- Banco de dados: **PostgreSQL no Supabase**. Tabelas: Usuários, Contatos de emergência, URLs, Análise de Links, Alertas, Eventos de telemetria (anônimos, sem identificação do usuário).
- Auth: Supabase Auth para gestão de usuários e sessões. Storage: Supabase Storage para anexos, imagens e arquivos, se precisar.
- Credenciais e conexão com o banco via AWS Secrets Manager. Não commitar connection string, senha ou chave no código.
- A API persiste análises, links e alertas no PostgreSQL. Histórico e consulta de análises antigas fazem parte do escopo.
- A API em si continua stateless (sem sessão guardada em memória no servidor); a persistência fica no PostgreSQL.
- Não há serviço Java: regras, golpes e telemetria ficam dentro da API C#.
  Se algum serviço externo voltar a existir, a integração é por
  **REST, HTTP e JSON**, sem compartilhar o mesmo banco e sem chamar código
  de uma linguagem dentro da outra. Com o Swagger/OpenAPI pronto, o outro
  lado pode gerar o cliente automaticamente.

## Como trabalhar

- Responder e explicar em português.
- Código em inglês (nomes de classes, métodos, variáveis, endpoints e mensagens de erro). Só os comentários no código serão em português.
- Trabalhar passo a passo, um endpoint por vez.
- Depois de implementar, rodar `dotnet build` e corrigir os erros antes
  de considerar a tarefa pronta.
- Quando faltar informação (tela, regra, validação), avisar o que falta
  em vez de inventar requisito.
