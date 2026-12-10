<div align="center">
 <img width="1600" height="900" alt="image" src="https://github.com/user-attachments/assets/06366522-47b5-48db-bf71-f30f8e28e757" />


  
  # 🛡️ Family Shield
  **Proteção comportamental e prevenção contra golpes digitais para quem mais precisa.**
  
  *Um produto desenvolvido pela **Digital Protect — Digital Security Apps***

  <a href="https://flutter.dev"><img src="docs/assets/icons/flutter.svg" alt="Flutter" title="Flutter" width="48" height="48" /></a>
  &nbsp;
  <a href="https://aws.amazon.com"><img src="docs/assets/icons/aws.svg" alt="AWS" title="AWS" width="48" height="48" /></a>
  &nbsp;
  <a href="https://www.java.com"><img src="docs/assets/icons/java.svg" alt="Java" title="Java" width="48" height="48" /></a>
  &nbsp;
  <a href="https://dotnet.microsoft.com/languages/csharp"><img src="docs/assets/icons/csharp.svg" alt="C#" title="C#" width="48" height="48" /></a>
  &nbsp;
  <a href="https://supabase.com"><img src="docs/assets/icons/supabase.svg" alt="Supabase" title="Supabase" width="48" height="48" /></a>
  &nbsp;
  <a href="https://www.figma.com/design/GIyruqPGYT1xPPt3nOgrS9/Sem-t%C3%ADtulo?node-id=0-1&t=8sZ5UycOk3x8pn76-1"><img src="docs/assets/icons/figma.svg" alt="Figma" title="Figma" width="48" height="48" /></a>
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
    subgraph Frontend [📱 Mobile App - Flutter]
        UI[Interface Acessível]
        Local[Armazenamento Local]
        HTTP[API Client HTTP]
    end

    subgraph AWS [☁️ Infraestrutura & DevOps - AWS]
        APIGW[Amazon API Gateway]
        Router[AWS App Router]
        Lambda[AWS Lambda]
        Secrets[AWS Secrets Manager]
    end

    subgraph BaaS [🗄️ Dados & Autenticação - Supabase]
        Auth[Supabase Auth]
        DB[(PostgreSQL)]
        Storage[Supabase Storage]
    end

    UI <--> Local
    UI <--> HTTP
    HTTP <-->|HTTPS / JSON| APIGW
    APIGW --> Router
    Router --> Lambda
    Lambda <--> Secrets
    Lambda <--> DB
    HTTP <--> Auth
    HTTP <--> Storage
```

### Detalhamento das Camadas:

#### 1. Frontend (Mobile)
* **Flutter:** Desenvolvimento multiplataforma com foco em fluidez, responsividade e componentes customizados para acessibilidade.
* **UI Camada de Apresentação:** Telas guiadas passo a passo com feedback visual claro (níveis de alerta por cores e ícones intuitivos).
* **API Client (HTTP):** Comunicação segura e assíncrona com o backend na nuvem, com tratamento de timeouts e estados de carregamento amigáveis.
* **Armazenamento Local:** Cache seguro no dispositivo para histórico recente de consultas educativas e preferências do usuário, garantindo funcionamento rápido.

#### 2. Infraestrutura, Backend e DevOps (AWS)
* **Amazon API Gateway:** Porta de entrada única e segura para as requisições do aplicativo, gerenciando roteamento, throttling (limitação de taxa) e validação de payloads.
* **AWS App Router:** Orquestração inteligente de rotas e direcionamento de fluxos entre os microsserviços de análise heurística/IA e módulos educativos.
* **AWS Lambda:** Execução *serverless* do motor de análise de risco e processamento de regras comportamentais, garantindo custo otimizado e escalabilidade automática.
* **AWS Secrets Manager:** Gestão centralizada, rotação e proteção criptografada de chaves de API, credenciais de banco de dados e tokens de integração.

#### 3. Banco de Dados e Serviços (Supabase)
* **PostgreSQL:** Banco de dados relacional robusto para armazenar padrões de golpes catalogados, regras de sinais de alerta, métricas anônimas de uso e trilhas educativas.
* **Supabase Auth:** Gerenciamento simplificado e seguro de autenticação e sessões de usuários.
* **Supabase Storage:** Armazenamento de ativos estáticos, áudios explicativos para usuários com dificuldade de leitura e materiais visuais da central educativa.

---

## 🔒 Privacidade e Segurança de Dados

Em alinhamento total com a **LGPD** e as diretrizes do desafio:
* **Minimização de Dados:** O aplicativo não solicita nem armazena dados bancários, senhas, documentos pessoais ou acesso à lista de contatos do usuário.
* **Sanitização Preventiva:** Antes de enviar qualquer texto para análise no backend, o app orienta o usuário a remover nomes completos, CPFs ou valores específicos.
* **Isolamento de Credenciais:** Nenhuma chave sensível reside no código do cliente Flutter; toda comunicação crítica passa pelo **AWS API Gateway** e utiliza segredos injetados via **AWS Secrets Manager**.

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
