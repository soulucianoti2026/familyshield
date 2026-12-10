<div align="center">
  <img src="caminho/para/sua/logo-digital-protect.png" alt="Digital Protect Logo" width="240"/>
  
  # 🛡️ Family Shield
  **Proteção comportamental e prevenção contra golpes digitais para quem mais precisa.**
  
  *Um produto desenvolvido pela **Digital Protect — Digital Security Apps***

  [![Flutter](https://shields.io)](https://flutter.dev)
  [![AWS](https://shields.io)](https://amazon.com)
  [![Supabase](https://shields.io)](https://supabase.com)
  [![Figma](https://shields.io)](https://www.figma.com/design/GIyruqPGYT1xPPt3nOgrS9/Sem-t%C3%ADtulo?node-id=0-1&t=8sZ5UycOk3x8pn76-1)
</div>

---

## 📋 Índice

1. [Sobre o Projeto](#-sobre-o-projeto)
2. [Contexto e Problemática](#-contexto-e-problemática)
3. [O Desafio e Nossa Solução (MVP)](#-o-desafio-e-nossa-solução-mvp)
4. [Protótipo e Design (UI/UX)](#-protótipo-e-design-uiux)
5. [Arquitetura e Stack Tecnológica](#-arquitetura-e-stack-tecnológica)
6. [Privacidade e Segurança de Dados](#-privacidade-e-segurança-de-dados)
7. [Cenários de Demonstração](#-cenários-de-demonstração)
8. [Como Executar o Projeto Localmente](#-como-executar-o-projeto-localmente)
9. [Equipe — Digital Protect](#-equipe--digital-protect)

---

## 🎯 Sobre o Projeto

O **Family Shield** é um aplicativo mobile desenvolvido durante o Hackathon com o propósito de atuar como um **copiloto de segurança comportamental**. O foco principal da solução é apoiar pessoas com pouca familiaridade ou habilidade digital (como idosos e usuários vulneráveis) a identificarem tentativas de engenharia social e golpes financeiros — especialmente fraudes via WhatsApp envolvendo falsos familiares, pedidos urgentes de PIX, falsos sequestros ou relatos de assaltos.

Em vez de apenas bloquear conteúdos, o aplicativo **educa, desacelera a tomada de decisão impulsiva e guia o usuário** na verificação segura antes de qualquer transferência financeira ou envio de dados.

---

## 🚨 Contexto e Problemática

Golpistas exploram gatilhos emocionais profundos ao se passarem por filhos, netos, empresas ou instituições financeiras para pressionar vítimas a agirem sem pensar. 

> **Cenário Base:** *Carlos recebe uma mensagem no WhatsApp de um número desconhecido. O remetente afirma ser seu filho, diz que trocou de aparelho/número após um imprevisto e pede que Carlos pague um boleto ou faça um PIX com extrema urgência.*

### Dores Identificadas:
* **Pressão psicológica e urgência:** O senso de emergência induz a vítima a agir rapidamente antes de confirmar a veracidade da história.
* **Dificuldade na leitura de sinais:** Mesmo quando desconfia que algo está errado, o usuário sem letramento digital não sabe identificar os padrões clássicos de fraude.
* **Falta de clareza nos próximos passos:** Informações incompletas geram dúvida sobre como validar o pedido sem se expor ainda mais ao golpista.

---

## 💡 O Desafio e Nossa Solução (MVP)

Nosso MVP foi projetado para transformar a dúvida em ação segura por meio de uma interface acessível, acolhedora e livre de jargões técnicos.

### Funcionalidades Principais:
1. **Análise Assistida de Mensagens:** O usuário pode colar o texto suspeito ou descrever a situação ocorrida. Antes da análise, o app exibe um alerta educativo orientando a **remoção de dados pessoais sensíveis** (CPFs, senhas, chaves PIX).
2. **Mapeamento Visual de Sinais de Alerta:** O motor de análise destaca trechos específicos da mensagem e explica, em linguagem simples e direta, o porquê daquele trecho representar um risco (ex.: *"Troca repentina de número somada a pedido de dinheiro"*).
3. **Comunicação Transparente de Incerteza:** Quando a mensagem possui poucas informações para um veredito conclusivo, o aplicativo comunica claramente a incerteza e evita falsos sensos de segurança.
4. **Plano de Verificação Segura:** O app sugere ações práticas e independentes — como ligar para o número antigo salvo na agenda, contatar outro familiar em comum ou buscar o canal oficial da empresa fora do link enviado.
5. **Biblioteca Educativa Interativa:** Exemplos práticos e didáticos sobre falsa identidade, gatilhos de urgência e pedidos inesperados de dinheiro.

*Nota: O protótipo opera de forma independente, sem exigir integração invasiva com aplicativos bancários ou leitura automática de conversas privadas no WhatsApp.*

---

## 🎨 Protótipo e Design (UI/UX)

A interface do **Family Shield** foi pensada com foco em acessibilidade: tipografia legível, alto contraste, botões amplos e fluxo linear para evitar sobrecarga cognitiva.

* 🔗 **Acesse o Protótipo Navegável:** [Figma — Family Shield (Digital Protect)](https://www.figma.com/design/GIyruqPGYT1xPPt3nOgrS9/Sem-t%C3%ADtulo?node-id=0-1&t=8sZ5UycOk3x8pn76-1)

---

## 🏗️ Arquitetura e Stack Tecnológica

A solução foi estruturada em uma arquitetura moderna, escalável, orientada a eventos (*serverless*) e com alto padrão de segurança na gestão de credenciais e dados.

```mermaid
flowchart LR
    subgraph Frontend ["📱 Mobile App - Flutter"]
        UI["Interface Acessível"]
        Local["Armazenamento Local"]
        HTTP["API Client HTTP"]
    end

    subgraph AWS ["☁️ Infraestrutura & Backend - AWS"]
        APIGW["Amazon API Gateway (HTTP API v2)"]
        Lambda["AWS Lambda (Python 3.12)"]
        IAM["AWS IAM (Menor Privilégio)"]
        Secrets["AWS Secrets Manager"]
        Logs["Amazon CloudWatch Logs"]
    end

    subgraph DevOps ["⚙️ IaC & CI/CD"]
        GHA["GitHub Actions"]
        TF["Terraform (IaC)"]
        S3[("Amazon S3 (Remote State)")]
    end

    subgraph BaaS ["🗄️ Dados & Autenticação - Supabase"]
        Auth["Supabase Auth"]
        DB[("PostgreSQL")]
        Storage["Supabase Storage"]
    end

    UI <--> Local
    UI <--> HTTP
    HTTP <-->|HTTPS / JSON| APIGW
    APIGW -->|Rotas /v1/*| Lambda
    IAM -.->|Permissões| Lambda
    Lambda <--> Secrets
    Lambda --> Logs
    APIGW --> Logs
    Lambda <--> DB
    HTTP <--> Auth
    HTTP <--> Storage
    GHA --> TF
    TF <--> S3
    TF -.->|Provisiona| AWS
```

### Detalhamento das Camadas:

#### 1. Frontend (Mobile)
* **Flutter:** Desenvolvimento multiplataforma com foco em fluidez, responsividade e componentes customizados para acessibilidade.
* **UI Camada de Apresentação:** Telas guiadas passo a passo com feedback visual claro (níveis de alerta por cores e ícones intuitivos).
* **API Client (HTTP):** Comunicação segura e assíncrona com o backend na nuvem, com tratamento de timeouts e estados de carregamento amigáveis.
* **Armazenamento Local:** Cache seguro no dispositivo para histórico recente de consultas educativas e preferências do usuário, garantindo funcionamento rápido.

#### 2. Infraestrutura, Backend e DevOps (AWS)
* **Amazon API Gateway (HTTP API v2):** Porta de entrada única e segura (HTTPS/JSON) para as requisições do aplicativo, gerenciando o roteamento de endpoints (`/v1/health`, `/v1/analyze`), CORS e *throttling* (limitação de taxa para proteção contra abuso e controle de custos).
* **AWS Lambda (Python 3.12):** Execução *serverless* do motor de análise de risco e processamento de regras comportamentais, com cache em memória de credenciais, garantindo custo otimizado e escalabilidade automática.
* **AWS IAM:** Controle de acesso baseado no princípio do menor privilégio, restringindo a *Execution Role* da Lambda para acessar apenas logs e o segredo específico da aplicação.
* **AWS Secrets Manager:** Gestão centralizada e proteção criptografada de chaves de API, credenciais do Supabase e tokens de integração, fora do código-fonte e do cliente mobile.
* **Amazon CloudWatch Logs:** Observabilidade com logs estruturados em JSON e retenção curta (7 dias), sem registro do conteúdo sensível das mensagens analisadas.
* **Terraform & Amazon S3 (IaC):** Provisionamento automatizado da infraestrutura como código em `infra/`, com *Remote State* criptografado, versionado e com *state locking* nativo no **Amazon S3** (usando configuração parcial `-backend-config` para não expor identificadores de conta no repositório).
* **GitHub Actions (CI/CD):** Esteira automatizada em `.github/workflows/devops-aws.yml` que executa testes unitários em Python, validação e plano do Terraform (`fmt`, `validate`, `plan`) em Pull Requests, além de deploy (`apply`) e *smoke test* HTTPS na branch principal.

#### 3. Banco de Dados e Serviços (Supabase)
* **PostgreSQL:** Banco de dados relacional robusto para armazenar padrões de golpes catalogados, regras de sinais de alerta, métricas anônimas de uso e trilhas educativas.
* **Supabase Auth:** Gerenciamento simplificado e seguro de autenticação e sessões de usuários.
* **Supabase Storage:** Armazenamento de ativos estáticos, áudios explicativos para usuários com dificuldade de leitura e materiais visuais da central educativa.

---

## 🔒 Privacidade e Segurança de Dados

Em alinhamento total com a **LGPD** e as diretrizes do desafio:
* **Minimização de Dados:** O aplicativo não solicita nem armazena dados bancários, senhas, documentos pessoais ou acesso à lista de contatos do usuário.
* **Sanitização Preventiva:** Antes de enviar qualquer texto para análise no backend, o app orienta o usuário a remover nomes completos, CPFs ou valores específicos.
* **Isolamento de Credenciais:** Nenhuma chave sensível reside no código do cliente Flutter nem no repositório Git; toda comunicação crítica passa pelo **Amazon API Gateway** e utiliza segredos protegidos no **AWS Secrets Manager**.
* **Logs em Conformidade com a LGPD:** Os logs estruturados no **Amazon CloudWatch Logs** registram apenas metadados técnicos (rota, status e classificação de risco) com retenção limitada a 7 dias, sem armazenar o texto das mensagens enviadas pelo usuário.

---

## 🧪 Cenários de Demonstração

Para validação do MVP, o sistema contempla simulações baseadas em três espectros de abordagem:

| Cenário | Contexto Simulado | Comportamento Esperado do App |
| :--- | :--- | :--- |
| 🔴 **Suspeito (Alto Risco)** | *"Oi pai, meu celular quebrou, esse é meu número novo. Preciso pagar um boleto urgente agora, faz um PIX pra mim?"* | Identifica troca de número + urgência + pedido financeiro. Orienta ligar no número antigo antes de agir. |
| 🟡 **Ambíguo (Incerteza)** | *"Olá, estamos com uma pendência no seu cadastro. Entre em contato para regularizar."* | Comunica falta de contexto suficiente, alerta sobre links/contatos desconhecidos e sugere buscar o canal oficial. |
| 🟢 **Legítimo Urgente** | Lembrete real de vencimento de fatura ou aviso escolar sem pedido de transferência direta para terceiros. | Reconhece ausência de gatilhos clássicos de engenharia social, mas reforça boas práticas de checagem no app oficial. |

---

## 🚀 Como Executar o Projeto Localmente

### Pré-requisitos
* [Flutter SDK](https://flutter.dev) (versão 3.19 ou superior)
* Conta/Credenciais de ambiente configuradas (AWS & Supabase)
* Emulador Android/iOS ou dispositivo físico

### Passo a Passo

```bash
# 1. Clone o repositório
git clone https://github.com

# 2. Acesse o diretório do projeto
cd family-shield

# 3. Instale as dependências do Flutter
flutter pub get
