# Guia de publicação na AWS

Fluxo: app Flutter → **API Gateway** → **App Runner** (container da API) → Postgres do Supabase.
Nada aqui foi executado: cada etapa cria um recurso (e pode gerar custo), então **faça com o Marco acompanhando**. Os nomes de menus podem mudar na tela da AWS; confira na hora.

## 0. Antes de tudo
1. Crie um **orçamento de alerta** (Billing > Budgets, por exemplo US$ 5). Evita susto na fatura.
2. Escolha **uma região** e use sempre ela (sugestão: `sa-east-1`, São Paulo, ou `us-east-1`, mais barata e com mais recursos; confirme que o App Runner existe na região escolhida).
3. Não use o usuário root no dia a dia: crie um usuário IAM (ou IAM Identity Center) com permissões para ECR, App Runner, Secrets Manager e API Gateway.

## 1. Banco de produção (Supabase) e migrations
1. No painel do Supabase: **Connect** > **Session pooler** e copie a connection string (porta 5432, usuário `postgres.<ref>`). Troque a senha pelo valor real.
2. Monte no formato do Npgsql: `Host=aws-...pooler.supabase.com;Port=5432;Database=postgres;Username=postgres.<ref>;Password=<senha>;SSL Mode=Require;Trust Server Certificate=true`
3. Aplique as migrations **da sua máquina**, uma vez (não pelo container, para não rodar em várias instâncias ao mesmo tempo):
   `dotnet user-secrets set "ConnectionStrings:DefaultConnection" "<string acima>" --project FamilyShield` e `dotnet ef database update --project FamilyShield`.
   Depois **volte o user-secrets para o Docker local** para não apontar o desenvolvimento para produção sem querer.
4. Confira no Supabase (Table Editor) que as tabelas aparecem com o selo de **RLS ativo**.

## 2. Secrets Manager (guarda a connection string)
Por quê: a senha do banco nunca vai no código nem na imagem.
1. Secrets Manager > **Store a new secret** > tipo **Other type of secret** > **Plaintext**.
2. Cole só a connection string do passo 1.2. Nome: `familyshield/prod/db`.
3. Guarde o **ARN** do segredo (precisa dele no passo 4).

## 3. Imagem no ECR
Por quê: o App Runner puxa a imagem de um repositório da AWS.
1. ECR > **Create repository** (privado), nome `familyshield-api`.
2. Na raiz do projeto (com o AWS CLI configurado e o Docker aberto), os comandos "View push commands" do próprio ECR mostram o login e o `docker push` exatos. Em resumo: `docker build -t familyshield-api .`, tag com o endereço do repositório e `docker push`.

## 4. App Runner
1. App Runner > **Create service** > origem **Container registry > Amazon ECR** e escolha a imagem. Deploy manual está bom para o MVP.
2. **Porta:** `8080`. **Health check:** protocolo HTTP, caminho `/health`.
3. **Variáveis de ambiente** (aba de configuração do serviço):
   - `ConnectionStrings__DefaultConnection`: tipo **Secrets Manager**, apontando para o ARN do passo 2.
   - `ASPNETCORE_ENVIRONMENT`: `Production` (mantém o Swagger desligado).
   A URL do Supabase já está no `appsettings.json`.
4. **IAM** (o console oferece criar os dois):
   - *Access role* do ECR: permite ao App Runner puxar a imagem (política `AWSAppRunnerServicePolicyForECRAccess`).
   - *Instance role*: permite ler o segredo. Política mínima: `secretsmanager:GetSecretValue` apenas no ARN do `familyshield/prod/db`.
5. Tamanho mínimo (1 vCPU, 2 GB) basta no MVP. Ao terminar, teste `https://<url do app runner>/health` (deve responder `{"status":"ok"}`) e `/api/home` sem token (deve dar 401).

## 5. API Gateway
Por quê: é a porta de entrada que o Luciano usa no app e onde dá para limitar abuso.
1. API Gateway > **Create API** > **HTTP API** > Build.
2. Integração: **HTTP**, método `ANY`, URL `https://<url do app runner>/{proxy}`.
3. Rotas: `ANY /{proxy+}` (e `ANY /` se quiser). Stage `$default` com deploy automático.
4. **Sem authorizer** no gateway: o JWT é conferido pela própria API.
5. Ative o **throttling** do stage (ex.: 20 req/s, rajada 40) para limitar abuso.
6. A URL final do gateway é a que o app usa como base (`https://<id>.execute-api.<região>.amazonaws.com`).

## 6. Teste final
Com um token do login anônimo: `GET <url do gateway>/api/me` (404 antes do primeiro `PUT`, depois 200).

## Atualizar a API depois
Novo `docker build`, `docker push` e, no App Runner, **Deploy**. Se houver migration nova, aplique-a primeiro (passo 1.3).

## Pendências para o time
- Rotacionar a senha do banco se ela chegou a ser colada em chat ou arquivo.
- Decidir se o Luciano precisa de domínio próprio (Route 53 + domínio personalizado no API Gateway).
