# ConectaDoa

Sistema web de gestão de doações para a ONG **ConectaDoa** (Marília/SP), desenvolvido no **Projeto Integrador Extensionista II (ADS)**.

O MVP implementa login de voluntário com JWT e hash bcrypt, cadastro completo de doadores (CRUD), registro de doações com múltiplos itens e atualização de estoque, rodando em ambiente local com frontend em **Vite+** (Vanilla JavaScript), API **Node.js + Express** e banco **MySQL/MariaDB**.

## Sobre a ONG

A **ConectaDoa** é uma organização sem fins lucrativos localizada em **Marília/SP** que atua no apoio a famílias em situação de vulnerabilidade social, promovendo arrecadação e distribuição de alimentos, roupas, produtos de higiene e itens essenciais (~250 famílias atendidas por mês, 20 voluntários ativos e 4 coordenadores).

## Pré-requisitos

- [Node.js](https://nodejs.org/) 22 ou mais recente
- [Vite+ (`vp`)](https://viteplus.dev/guide/) (ou `npm`)
- MySQL 8 ou MariaDB 10.6 (ou mais recentes) rodando localmente
- Git

## Como rodar o projeto

1. **Clone o repositório e entre na pasta:**

   ```bash
   git clone https://github.com/GarciaFelipeDev/Projeto-Integrador-Extensionista-II-Atividade-1.git
   cd Projeto-Integrador-Extensionista-II-Atividade-1
   ```

2. **Instale as dependências:**

   ```bash
   vp install
   ```

   _(Ou `npm install` caso prefira usar o npm diretamente.)_

3. **Crie o banco e carregue os dados de exemplo.** No cliente MySQL (`mysql -u root -p`):

   ```sql
   SOURCE database/schema.sql;
   SOURCE database/seed.sql;
   ```

   Também funciona executando os dois arquivos, nessa ordem, no MySQL Workbench, HeidiSQL ou DBeaver.

4. **Configure as variáveis de ambiente:**

   Copie `.env.example` para `.env`:

   ```bash
   cp .env.example .env
   ```

   No Windows (PowerShell):

   ```powershell
   Copy-Item .env.example .env
   ```

   Edite o `.env` preenchendo `DB_PASSWORD` com a senha do seu MySQL e `JWT_SECRET` com um segredo aleatório gerado por:

   ```bash
   node -e "console.log(crypto.randomBytes(32).toString('hex'))"
   ```

5. **Inicie a API Express (Terminal 1):**

   ```bash
   vp run api
   ```

   _(Ou `npm run api`. A API sobe por padrão em `http://localhost:3333`.)_

6. **Inicie o frontend Vite+ (Terminal 2):**

   ```bash
   vp dev
   ```

   _(Ou `npm run dev`. O proxy configurado em `vite.config.ts` encaminha `/api` para `http://localhost:3333`.)_

7. **Acesse no navegador:**

   Abra [http://localhost:5173](http://localhost:5173) e entre com o usuário de demonstração abaixo.

## Usuário de demonstração

| E-mail                 | Senha         |
| ---------------------- | ------------- |
| voluntario@exemplo.com | conectadoa123 |

Para gerar o hash bcrypt de uma nova senha:

```bash
node server/gerar-hash.js NOVA_SENHA
```

Depois substitua o valor de `senha_hash` no arquivo `database/seed.sql` e reimporte o banco.

## Variáveis de ambiente

| Variável                 | Para que serve                                             |
| ------------------------ | ---------------------------------------------------------- |
| `PORT`                   | Porta da API Express (padrão `3333`)                       |
| `APP_NAME`               | Nome do serviço exibido em `/api/health` (`ConectaDoa`)    |
| `DB_HOST`, `DB_PORT`     | Endereço do banco MySQL (use `127.0.0.1` e porta `3306`)   |
| `DB_USER`, `DB_PASSWORD` | Usuário e senha do banco                                   |
| `DB_NAME`                | Nome do banco de dados (`conectadoa`)                      |
| `JWT_SECRET`             | Segredo que assina e valida os tokens JWT                  |
| `JWT_EXPIRES_IN`         | Validade do token de acesso (padrão `8h`)                  |

## Rotas da API

| Método           | Rota              | Token? | Descrição                                  |
| ---------------- | ----------------- | ------ | ------------------------------------------ |
| GET              | /api/health       | não    | Verifica saúde da API e conexão com banco  |
| POST             | /api/auth/login   | não    | Autentica usuário e retorna token JWT      |
| GET, POST        | /api/doadores     | sim    | Lista ou cadastra doadores                 |
| GET, PUT, DELETE | /api/doadores/:id | sim    | Consulta, edita ou exclui um doador        |
| GET              | /api/itens        | sim    | Lista catálogo de itens ativos e estoque   |
| GET, POST        | /api/doacoes      | sim    | Lista ou registra doação com vários itens  |

O contrato completo está documentado em [`openapi.yaml`](./openapi.yaml) e as requisições de teste manual estão em [`api.http`](./api.http).

## Backup e restauração do banco

Gerar backup com `mysqldump` (arquivos `backup*.sql` são ignorados pelo `.gitignore` por conterem dados pessoais):

```bash
mysqldump -u root -p conectadoa > backup.sql
```

Restaurar em Linux/macOS:

```bash
mysql -u root -p conectadoa < backup.sql
```

Restaurar no Windows (PowerShell):

```powershell
Get-Content backup.sql | mysql -u root -p conectadoa
```

## Estrutura do projeto

```text
.
├── .env.example            # Modelo de variáveis de ambiente
├── .gitignore              # Ignora .env, node_modules, dist e backup*.sql
├── api.http                # Requisições manuais para testar a API e autenticação
├── index.html              # Página HTML principal
├── openapi.yaml            # Especificação OpenAPI 3.0.3 da API
├── package.json            # Dependências e scripts (dev, api, build, preview)
├── vite.config.ts          # Configuração Vite+ e proxy /api -> localhost:3333
├── database/
│   ├── schema.sql          # Estrutura relacional completa (usuário, doadores, doações, estoque, famílias, entregas)
│   └── seed.sql            # Usuário de demonstração e dados iniciais
├── server/
│   ├── index.js            # Entrada da API Express e middleware de autenticação
│   ├── db.js               # Pool de conexão MySQL (mysql2/promise)
│   ├── auth.js             # Rota POST /api/auth/login e middleware autenticar
│   ├── validacao.js        # Validações de entrada (login, doadores e doações)
│   ├── gerar-hash.js       # Utilitário CLI para gerar hashes bcrypt
│   └── routes/
│       ├── doadores.js     # CRUD de doadores
│       ├── itens.js        # Catálogo de itens com categoria e estoque
│       └── doacoes.js      # Listagem e registro transacional de doações
└── src/
    ├── main.js             # Controle de sessão (login vs sistema) e navegação
    ├── api.js              # Cliente HTTP centralizado com envio de Bearer token
    ├── ui.js               # Utilitários de mensagens e células seguras (textContent)
    ├── style.css           # Estilos responsivos da aplicação
    └── pages/
        ├── login.js        # Tela de autenticação
        ├── doadores.js     # Tela de cadastro, edição e exclusão de doadores
        └── doacoes.js      # Tela de registro e listagem de doações com múltiplos itens
```
