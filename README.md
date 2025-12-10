# Shopping Cart API

## 🔍 Visão Geral

Este projeto é uma aplicação backend em Ruby on Rails dedicada ao gerenciamento de carrinhos de compras, incluindo produtos, adição, remoção e marcação de carrinhos abandonados. O objetivo principal é demonstrar uma implementação robusta, com foco em:

- **API RESTful**: Estruturação de endpoints claros e consistentes para gerenciar carrinhos e produtos.
- **Boas Práticas**: Código organizado seguindo princípios de Clean Code e convenções Rails.
- **Cobertura de Testes**: Implementação de testes automatizados usando RSpec, garantindo confiabilidade e manutenção futura.
  
### Funcionalidades implementadas

- **Criação de carrinho e adição de produtos** — Criação automática de carrinho na sessão do usuário e adição de produtos com quantidade e preço calculado.
- **Atualização de itens do carrinho** — Se o produto já estiver no carrinho, sua quantidade é incrementada.
- **Remoção de produtos** — Permite remover produtos específicos do carrinho.
- **Marcação de carrinhos abandonados** — Jobs que verificam e marcam carrinhos inativos como abandonados.
- **Atualização de last_interaction_at** — Cada ação que altera o carrinho atualiza a última interação do usuário.
- **Retorno consistente de dados** — O endpoint sempre retorna o carrinho completo, com produtos e total calculado.

## 🚀 Como rodar o projeto  

### 📦 Pré-requisitos
- Ruby 3.x
- Rails 7.x
- PostgreSQL
- Redis (para jobs do Sidekiq, se aplicável)

### 1. Instalação e build

Na raiz do projeto, execute:

`bundle install`

### 2. Configuração do banco de dados

Crie o banco e rode as migrations:

`rails db:create
rails db:migrate`

Para preparar o banco de testes:

`rails db:test:prepare`

### 3. Executando o projeto

Inicie o servidor Rails:

`rails server`

A API estará disponível em: http://localhost:3000

Se estiver usando Sidekiq para jobs:

`bundle exec sidekiq`

### 4. Executando testes

Todos os testes foram implementados em RSpec. Para rodar:

`bundle exec rspec`

O comando irá verificar models, requests e jobs.

## 🏗️ Decisões de Design e Arquitetura

- **Sessão do usuário**: O carrinho é sempre vinculado à sessão do usuário. Caso não exista, é criado automaticamente.
- **Jobs separados**: O job de marcar carrinhos como abandonados e removê-los foi dividido para manter responsabilidade única e fácil manutenção.
- **Testes específicos**: Alguns testes exigiam atributos e comportamento específicos do Rails (ex: last_interaction_at, total_price). Seguindo o requisito do desafio, mantive os testes originais na maioria das situações, adaptando o código quando necessário.
- **last_interaction_at**: Todas as alterações no carrinho (adicionar, criar ou remover itens) atualizam a coluna last_interaction_at diretamente no banco, garantindo consistência.

### Observações sobre desenvolvimento

Durante o desenvolvimento, muitos testes esperavam implementações específicas com colunas e métodos que não estavam inicialmente presentes. Alguns ajustes foram necessários nos controllers e métodos de sessão para que os testes funcionassem sem alterar a lógica de negócios. Alguns testes tiveram que ser modificados também para atender aos requisitos de "carrinhos de sessão".

## 📈 Próximos Passos e Evolução

- **Dockerização do app** — O repositório contém um Dockerfile preparado, mas não houve tempo hábil de configurar o docker-compose.yml para permitir a dockerização.
- **Testes adicionais** — Implementar testes ponta a ponta (E2E) para garantir consistência das rotas da API.
- **Refatoração de Jobs** — Melhorar performance e escalabilidade dos jobs de verificação de carrinhos abandonados.
- **Compartilhamento de estado do carrinho** — Integrar a sessão com autenticação de usuários para permitir persistência entre dispositivos.
- **Autenticação e Autorização** — Adicionar usuários e tokens JWT para proteger endpoints de carrinho e pedidos.


## 🛠️ Tecnologias Utilizadas

- **Ruby on Rails** — Framework principal para desenvolvimento da API.
- **PostgreSQL** — Banco de dados relacional.
- **Redis + Sidekiq** — Para jobs assíncronos.
- **RSpec** — Testes automatizados de models, controllers e jobs.

✌️ _Feito por Felipe Pêpe_
