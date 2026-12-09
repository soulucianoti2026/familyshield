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
| 1 | Banco (Postgres no Docker) e EF Core | |
| 2 | Contrato da API (SCRUM-17), a partir das telas do Figma | bloqueado: sem acesso ao Figma |
| 3 | Validação do JWT do Supabase e rota protegida | |
| 4 | Primeiro CRUD (entidade definida pelo contrato) | |
| 5 | Swagger com Bearer (dev) | |
| 6 | Demais endpoints do contrato, um por vez | |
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
