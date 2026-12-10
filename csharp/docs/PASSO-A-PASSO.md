# FamilyShield: passo a passo do backend

Diário do que foi feito e por quê. Atualizado a cada passo.

## Decisões gerais

- **.NET 10** (SDK já instalado na máquina; LTS).
- **Arquitetura simples em camadas:** `Controllers`, `Services`, `Data`, `Models`, `Dtos`.
- **Entidades nunca saem na API:** sempre DTOs.
- **Banco no desenvolvimento:** PostgreSQL em Docker. Produção: Supabase.
- **Git apenas local** por enquanto (o time ainda não definiu GitHub ou GitLab).
- **Idioma do código:** nomes de classes, variáveis, rotas e propriedades em **inglês**. Somente os **comentários** (e esta documentação) em português.
- **Auth: Supabase Auth** (decisão da equipe, registrada no `CLAUDE.md`). O app Flutter cadastra e loga direto no Supabase, que já devolve o token. A API C# só **valida** esse JWT. Por isso não há `PasswordHasher`, BCrypt nem endpoints de register/login na API. (Substitui a decisão anterior de auth própria.)
- **Escopo da API C#:** análise de links, domínios e alertas (SCRUM-15). Regras, golpes e telemetria são da API Java (SCRUM-16).
- **Ordem do Jira:** SCRUM-17 (contrato a partir das telas) vem antes dos endpoints; Swagger (SCRUM-18/19) por último.
- **Sem endpoint sem tela:** o CRUD de `Familiar` foi descartado. A entidade de exemplo virá do contrato (candidatas: `Url` ou `Alert`).

## Plano

| # | Passo | Status |
|---|---|---|
| 0 | Preparação do projeto | feito |
| 1 | Banco (Postgres no Docker) e EF Core | feito e testado pelo Marco (container e migration funcionando) |
| 2 | Contrato da API (SCRUM-17), a partir das telas do Figma | rascunho pronto em `docs/CONTRATO-API.md`; 10 dúvidas para o Luciano |
| 3 | Autenticação: validação do JWT do login anônimo do Supabase | feito e testado com token real |
| 4 | Dados do usuário: `GET` e `PUT /api/me` | feito e testado com token real |
| 5 | Contatos de emergência (CRUD, sem contato principal) | |
| 6 | Swagger com Bearer (dev) | |
| 6.1 | Análises: motor de risco, histórico, alertas e início | |
| 7 | ProblemDetails e CORS | |
| 8 | `/health` e Dockerfile | |
| 9 | Guia AWS (Secrets Manager, App Runner, API Gateway, IAM) | |

---

## Passo 0: Preparação

**O que foi feito**
- `git init` local e `.gitignore` (ignora `bin/`, `obj/`, `.idea/` e arquivos de segredo).
- Template de exemplo (`weatherforecast`) removido; `Program.cs` agora só registra controllers.
- Pacote `Microsoft.AspNetCore.OpenApi` removido: o Swagger virá com Swashbuckle no Passo 5.
- Pastas criadas: `Controllers`, `Services`, `Data`, `Models`, `Dtos` (com `.gitkeep` para o git versioná-las vazias).

**Por quê**
- Começar de uma base limpa evita código que não entendemos no projeto.

**Como testar**
- `dotnet build` na raiz deve terminar sem erros.

---

## Passo 1: Banco (Postgres no Docker) e EF Core

**O que foi feito**
- `docker-compose.yml` na raiz: Postgres 17 para desenvolvimento, na porta **5433** do computador (a 5432 já estava ocupada por outro Postgres) e com volume nomeado, para os dados sobreviverem a `docker compose down`.
- Senha do banco no arquivo `.env` (ignorado pelo git). O `.env.example` mostra o formato, sem a senha real.
- Pacotes `Npgsql.EntityFrameworkCore.PostgreSQL` 10.0.4 e `Microsoft.EntityFrameworkCore.Design` 10.0.16. Versões fixas na linha 10.x, porque o NuGet oferece por padrão a 11.x, que só serve para .NET 11.
- `Data/AppDbContext.cs`: DbContext ainda sem entidades (elas virão do contrato da API).
- `Program.cs` registra o `AppDbContext` lendo a connection string `DefaultConnection` da configuração. Se ela não existir, a API falha ao iniciar com uma mensagem clara.
- A connection string está em **user-secrets** (guardados fora da pasta do projeto, no perfil do usuário). Em produção será uma variável de ambiente alimentada pelo AWS Secrets Manager; o código não muda.
- Primeira migration `InitialCreate` (vazia, sem tabelas) em `Data/Migrations/`. Serve para validar o caminho código -> banco; as tabelas entram nos próximos passos.

**Por quê**
- Postgres em Docker deixa o ambiente igual ao de produção (Supabase também é Postgres) sem instalar nada na máquina.
- Segredos fora do código evitam vazar senha no git.

**Como testar**
1. Abra o Docker Desktop.
2. Na raiz: `docker compose up -d` e depois `docker compose ps` (o serviço `db` deve estar `running`).
3. Aplicar a migration: `dotnet ef database update --project FamilyShield`.
4. Conferir: `docker exec familyshield-db psql -U familyshield -d familyshield -c "\dt"` deve listar a tabela `__EFMigrationsHistory`.


---

## Passo 2: Contrato da API (SCRUM-17)

**O que foi feito**
- Leitura das 8 telas exportadas em `docs/telas/FamilyShield.png` (o Figma não pôde ser lido por MCP: a conta do Marco é só de visualização).
- `docs/CONTRATO-API.md`: 5 endpoints propostos (início, análise de mensagem, análise de link, consulta de análise, alertas), formato comum da análise e 3 endpoints bloqueados por dúvidas (perfil, verificação guiada, configurações).
- 10 perguntas em "Falta esclarecer", seguindo a regra do `CLAUDE.md` de não inventar requisito.

**Por quê**
- O contrato vem antes do código: ele define entidades e rotas a partir do que o app realmente mostra.

**Como conferir**
- Ler `docs/CONTRATO-API.md` com as telas ao lado e verificar se cada campo e endpoint aparece em alguma tela.

**Atualização do Passo 2 (pedido do Luciano):** incluídos no contrato os dados do usuário (`GET` e `PUT /api/me`) e os contatos de emergência (`GET`, `POST`, `PUT` e `DELETE /api/emergency-contacts`), com limite de 3 contatos e o primeiro como principal. A "palavra-chave" citada no pedido não aparece nas telas e ficou como pergunta (6) em "Falta esclarecer".

**Atualização do Passo 2 (API completa em C#):** a API Java não será entregue, então o contrato passou a incluir a parte que seria dela (SCRUM-16: regras, golpes e telemetria). Como o Jira só tem uma frase sobre isso, o conteúdo foi derivado das telas: motor de análise interno com 5 regras de risco, campo `scamType` e `POST /api/telemetry/events` (anônimo). O risco passa a ser calculado pela própria API C# (pergunta 2 resolvida).

**Atualização do Passo 2 (respostas do Luciano):** o MVP ficou reduzido ao cadastro (tela 1), contatos de emergência (tela 2) e palavra-chave, sem login com senha. Os endpoints de análise, alertas, início, verificação e telemetria foram **adiados** e continuam descritos no contrato. Pendentes: como obter o token sem login, a palavra-chave (código da v2) e a regra do contato principal. O plano acima foi reordenado de acordo.

**Atualização do Passo 2 (decisões do Marco):** as análises **entram no MVP** (isto corrige a leitura anterior de que ficariam para depois). Login anônimo do Supabase; usuário só com os dados da tela 1 (nome e telefone obrigatórios, e-mail opcional); palavra-chave por usuário; contatos de emergência com nome e telefone obrigatórios e o mesmo peso (sem contato principal). Verificação guiada e telemetria aguardam confirmação.

**Atualização do Passo 2 (mais decisões do Marco):** palavra-chave obrigatória e por usuário (o app a usa na confirmação com o contato de segurança e o usuário a diz na ligação); mensagens analisadas ficam **só no aparelho** (a API não guarda texto, remetente nem endereço completo do link, só o domínio); verificação guiada e telemetria ficam para depois. "Contato principal" nas telas é só o rótulo para quando há um único contato.

---

## Passo 3: Autenticação (validação do JWT do Supabase)

**O que foi feito**
- Pacote `Microsoft.AspNetCore.Authentication.JwtBearer` 10.0.16.
- `appsettings.json`: `Supabase:ProjectUrl` com a URL do projeto. Não é segredo.
- `Program.cs`: o app faz o login anônimo no Supabase e recebe um JWT; a API só **confere** o token.
  - `Authority` aponta para `<url>/auth/v1`. A biblioteca descobre sozinha as chaves públicas (JWKS) do projeto e as renova. Nenhum segredo é necessário, porque o projeto usa chaves assimétricas (ES256).
  - Emissor e audiência (`authenticated`) são conferidos.
  - **Política padrão: todo endpoint exige token.** Rotas públicas (como `/health`) precisam de `[AllowAnonymous]`. Assim, esquecer o `[Authorize]` nunca deixa uma rota aberta.
- Endpoint **temporário** `GET /api/dev/whoami` (`Controllers/DevController.cs`): devolve o id do usuário e se ele é anônimo, só no ambiente Development. Será removido no Passo 4.

**Por quê**
- Validar a assinatura localmente é rápido e não depende de chamar o Supabase a cada requisição.
- O `sub` do token é o id do usuário; todo dado nosso vai ser ligado a ele.

**Banco em produção (decisão):** pooler do Supabase em **modo sessão** (porta 5432, host `aws-…pooler.supabase.com`, usuário `postgres.<ref>`), porque funciona por IPv4 e o Npgsql usa prepared statements (que o modo transação, porta 6543, não suporta). A connection string vai para o AWS Secrets Manager. No desenvolvimento continua o Postgres do Docker.

**Como testar**
1. Sem token: `GET http://localhost:5264/api/dev/whoami` deve devolver `401`. (Testado.)
2. Token falso: também `401`. (Testado.)
3. Com um token real do login anônimo:
   - No painel do Supabase, ative o login anônimo (Authentication) e copie a **publishable key** (Project Settings > API Keys). Ela é pública por definição, mas não precisa vir para o repositório.
   - Peça um token anônimo (PowerShell): `Invoke-RestMethod -Method Post -Uri "https://qbsxreaovpwwtxtzldbv.supabase.co/auth/v1/signup" -Headers @{ apikey = "<publishable key>" } -ContentType "application/json" -Body "{}"` e copie o campo `access_token`.
   - Rode a API (`dotnet run --project FamilyShield --launch-profile http`) e chame `GET /api/dev/whoami` com o cabeçalho `Authorization: Bearer <access_token>`. Esperado: `200` com `userId` preenchido e `isAnonymous: true`.

**Pendências**
- O RLS (Row Level Security) precisa ser ligado nas tabelas que o EF criar no Supabase, antes de qualquer dado real. Resolvido na migration do Passo 4 (veja lá).

---

## Passo 4: Dados do usuário (`GET` e `PUT /api/me`)

**O que foi feito**
- `Models/User.cs`: entidade do perfil. O `Id` é o `sub` do JWT (não geramos id), então cada token aponta direto para a sua linha.
- `Data/AppDbContext.cs`: `DbSet<User>` e tamanhos máximos das colunas.
- Migration `CreateUsers`, com `ALTER TABLE "Users" ENABLE ROW LEVEL SECURITY` escrito à mão. Sem isso, a API REST do Supabase (aberta à chave pública) poderia ler a tabela. Nossa API não é afetada, pois conecta como dono da tabela. **Toda migration que criar tabela deve repetir essa linha.**
- `Dtos/UpdateUserRequest.cs` (validações) e `Dtos/UserResponse.cs`: a entidade nunca sai da API.
- `Services/IUserService.cs` e `UserService.cs`: busca o perfil e faz "criar ou atualizar" (upsert) no mesmo método.
- `Controllers/MeController.cs`: `GET` e `PUT /api/me`. O id vem sempre do token, nunca da URL, então um usuário não alcança os dados de outro.
- `Extensions/ClaimsPrincipalExtensions.cs`: `GetUserId()`, reaproveitado nos próximos endpoints.
- Removidos o `DevController` e o `WhoAmIResponse` temporários do Passo 3.

**Decisões**
- O telefone é salvo **só com dígitos** (ex.: `47991234567`); a máscara é do app. Aceita entrada com máscara.
- E-mail em branco vira `null`.
- A palavra-chave é guardada legível (o app precisa mostrá-la) e nunca é escrita em logs.
- Primeiro `PUT` simultâneo do mesmo usuário (duas chamadas no mesmo instante) pode dar erro 500 por chave duplicada. É muito improvável com um app só; fica anotado.

**Como testar** (arquivo `FamilyShield/FamilyShield.http`, com o token do login anônimo)
1. Aplicar a migration no Docker: `dotnet ef database update --project FamilyShield` (já aplicada aqui).
2. `GET /api/me` antes de tudo: `404`.
3. `PUT /api/me` com dados válidos: `200` e telefone só com dígitos. Repetir com outro nome: `200`, mesmo `id` e `createdAt`.
4. `GET /api/me` de novo: `200` com os dados.
5. `PUT` inválido (nome de 1 letra, telefone fixo, palavra-chave vazia): `400` com a lista de campos.
6. Sem token: `401`. (Testado; o `/api/dev/whoami` agora também não existe mais.)

---

## Passos 5 a 9 (feitos em sequência, a pedido do Marco)

**Passo 5: contatos de emergência.** `Models/EmergencyContact`, `EmergencyContactService` e `EmergencyContactsController` (`GET`, `POST`, `PUT`, `DELETE /api/emergency-contacts`). Limite de 3 contatos (`409`), telefone repetido do mesmo usuário (`400`), todos com o mesmo peso. Toda consulta filtra por `UserId` do token: contato de outro usuário responde `404`. Sem chave estrangeira para `User`, porque o app pode cadastrar contatos antes do perfil.

**Passo 6.1: análises, alertas e início.**
- `RiskAnalysisService`: as 5 regras do contrato (pesos 40/25/27 e 50/38). Verificado: o exemplo da tela 4 dá **92** e o da tela 7 dá **88**. O texto é comparado sem acento e sem maiúsculas. Nunca acessa o link enviado.
- `AnalysisService`: `POST /api/analyses/messages`, `POST /api/analyses/links`, `GET /api/analyses/{id}`, `GET /api/analyses` (paginado, `pageSize` até 50). Só o resultado é guardado (nunca o texto, o remetente ou o link completo); o trecho `detail` de cada sinal só vem na resposta do `POST`.
- Análise `High` cria um alerta na mesma gravação. `GET /api/alerts` lista os alertas (`status=open` é o único valor aceito).
- `GET /api/home`: `userName` (ou `null` sem perfil), `analysesToday` (dia de Brasília, UTC-3), `attentionRequests` (alertas de hoje), `protectionActive` (perfil criado e ao menos um contato) e `latestAlert`. As três últimas definições são **propostas minhas**: a tela não as explica (ver "Em aberto" no contrato).
- Migrations `CreateEmergencyContacts` e `CreateAnalysesAndAlerts`, ambas com RLS ligado.

**Passo 6: Swagger.** Swashbuckle com o esquema Bearer (botão "Authorize"), disponível só em Development, em `/swagger`. O Swagger de produção (SCRUM-19) fica desligado de propósito; liga-se depois, se o time quiser.

**Passo 7: erros.** `ApiException` + `ApiExceptionHandler` devolvem `ProblemDetails`; erro inesperado vira `500` genérico e o detalhe só vai para o log. CORS não foi configurado: o app Flutter é nativo e não usa CORS (só seria preciso para um app web).

**Passo 8: `/health` e Dockerfile.** `GET /health` público (não toca no banco), usado pelo App Runner. O `Dockerfile` (na raiz) usa duas etapas e escuta na porta 8080. Construí a imagem e testei no Docker: `/health` 200, `/api/home` 401 e Swagger desligado. O redirecionamento HTTPS só vale em Development, porque o TLS termina na AWS.

**Passo 9: AWS.** `docs/GUIA-AWS.md` com o passo a passo (migrations no Supabase, Secrets Manager, ECR, App Runner, IAM, API Gateway). Nenhum recurso foi criado.

**Como testar tudo** (`FamilyShield/FamilyShield.http`, com um token do login anônimo): `PUT /api/me`; criar contatos e conferir `409` no quarto; `POST /api/analyses/messages` com a mensagem da tela 4 (92, `High`, 3 sinais) e `/links` com `bit.ly` mais a mensagem da tela 7 (88); `GET /api/alerts` (2 alertas); `GET /api/home`; `GET /api/analyses`. Também dá para usar o Swagger em `/swagger`.

**Ainda não feito (combinado):** verificação guiada (endpoint 7) e telemetria (endpoint 14), adiadas.

