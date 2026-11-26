# ConectaDoa — Projeto Integrador Extensionista II (Atividade 1)

Esqueleto inicial da aplicação web da **ConectaDoa**, criado com **Vite+** (Vanilla JavaScript) e API **Express** com rota de verificação de saúde (`GET /api/health`).

## Sobre a ONG

A **ConectaDoa** é uma organização sem fins lucrativos localizada em **Marília/SP** que atua no apoio a famílias em situação de vulnerabilidade social, promovendo arrecadação e distribuição de alimentos, roupas, produtos de higiene e itens essenciais.

- **Missão:** reduzir os impactos da insegurança alimentar e contribuir para a melhoria da qualidade de vida das comunidades atendidas, conectando doadores voluntários às famílias necessitadas de forma organizada e transparente.
- **Alcance atual:** aproximadamente **250 famílias atendidas por mês**, com **20 voluntários ativos** e **4 coordenadores** responsáveis pela administração das campanhas, controle de estoque e distribuição.
- **Fluxo operacional em modernização:**
  1. Recebimento das doações
  2. Registro dos itens recebidos
  3. Separação e armazenamento dos produtos
  4. Cadastro das famílias atendidas
  5. Organização das entregas
  6. Registro da saída dos itens

## Tecnologias

- **Frontend:** Vite+ (`vp`), Vanilla JavaScript, HTML5 e CSS3
- **Backend:** Node.js, Express e `dotenv`

## Pré-requisitos

- [Node.js](https://nodejs.org/) (v22+)
- [Vite+ (`vp`)](https://viteplus.dev/) ou `npm`

## Como rodar o projeto localmente

1. **Clone o repositório:**

```bash
git clone https://github.com/GarciaFelipeDev/Projeto-Integrador-Extensionista-II-Atividade-1.git
cd Projeto-Integrador-Extensionista-II-Atividade-1
```

2. **Instale as dependências:**

```bash
npm install
```

3. **Configure as variáveis de ambiente:**

Copie o arquivo de exemplo `.env.example` para `.env`:

```bash
cp .env.example .env
```

Conteúdo padrão:

```env
PORT=3333
APP_NAME=ConectaDoa
```

4. **Inicie a API Express (Terminal 1):**

```bash
npm run api
```

A API ficará disponível em `http://localhost:3333` com a rota `GET /api/health`.

5. **Inicie o frontend com Vite+ (Terminal 2):**

```bash
npm run dev
```

_(Ou diretamente com `vp dev`.)_

6. **Acesse no navegador:**

Abra [http://localhost:5173](http://localhost:5173). O proxy configurado em `vite.config.ts` encaminha `/api` para `http://localhost:3333`, exibindo na página inicial **`Status da API: ok`** com data e hora da verificação.

## Comandos úteis

- `npm run dev` — inicia o servidor de desenvolvimento Vite+ (`http://localhost:5173`)
- `npm run api` — inicia a API Express (`http://localhost:3333`)
- `npm run build` — gera o build de produção com Vite+
- `npx vp check` — executa verificação de formatação e lint do Vite+

## Estrutura do projeto

```text
.
├── .env.example        # Modelo de variáveis de ambiente
├── .gitignore          # Ignora .env, node_modules, dist, etc.
├── index.html          # Página HTML principal
├── package.json        # Dependências e scripts (dev, api, build, preview)
├── vite.config.ts      # Configuração Vite+ e proxy /api -> localhost:3333
├── server/
│   └── index.js        # API Express com GET /api/health
└── src/
    ├── main.js         # Interface inicial e consulta à /api/health
    └── style.css       # Estilos da página
```
