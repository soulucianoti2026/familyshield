# FamilyShield: passo a passo do backend

Diário do que foi feito e por quê. Atualizado a cada passo.

## Decisões gerais

- **.NET 10** (SDK já instalado na máquina; LTS).
- **Arquitetura simples em camadas:** `Controllers`, `Services`, `Data`, `Models`, `Dtos`.
- **Entidades nunca saem na API:** sempre DTOs.
- **Banco no desenvolvimento:** PostgreSQL em Docker. Produção: Supabase.
- **Git apenas local** por enquanto (o time ainda não definiu GitHub ou GitLab).
- **Idioma do código:** nomes de classes, variáveis, rotas e propriedades em **inglês**. Somente os **comentários** (e esta documentação) em português.
- **Hash de senha:** `PasswordHasher<T>` do próprio .NET (`Microsoft.Extensions.Identity.Core`) no lugar do BCrypt, por escolha do Marco (é o que foi usado no curso). Ele gera salt automaticamente e guarda tudo em uma única string.
- **Cadastro já devolve o token JWT**, para o usuário ficar logado logo após se cadastrar.
- **Entidade de exemplo:** `Familiar`, com Id `Guid`.

## Plano

| # | Passo | Status |
|---|---|---|
| 0 | Preparação do projeto | feito |
| 1 | Banco (Postgres no Docker) e EF Core | |
| 2 | Usuário, BCrypt, JWT e cadastro (devolve token) | |
| 3 | Login | |
| 4 | Rota protegida `GET /api/auth/me` | |
| 5 | Swagger com Bearer | |
| 6 | CRUD de Familiar | |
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
