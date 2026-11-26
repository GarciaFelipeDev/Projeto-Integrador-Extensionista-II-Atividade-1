import "./style.css";

const app = document.querySelector("#app");

app.innerHTML = `
  <main class="page">
    <header class="hero">
      <span class="badge">Marília/SP • Organização sem fins lucrativos</span>
      <h1>ConectaDoa</h1>
      <p class="subtitle">
        Conectando doadores voluntários a famílias em situação de vulnerabilidade social,
        com organização, transparência e cuidado no combate à insegurança alimentar.
      </p>

      <section class="status-card" aria-live="polite">
        <div class="status-header">
          <div class="status-indicator">
            <span id="status-dot" class="dot loading"></span>
            <strong id="api-status">Status da API: verificando...</strong>
          </div>
          <button id="refresh-btn" type="button" class="refresh-btn">Atualizar</button>
        </div>
        <p id="api-meta" class="status-meta">Consultando <code>GET /api/health</code>...</p>
      </section>
    </header>

    <section class="metrics" aria-label="Indicadores da ConectaDoa">
      <article class="metric-card">
        <span class="metric-value">~250</span>
        <span class="metric-label">Famílias atendidas por mês</span>
      </article>
      <article class="metric-card">
        <span class="metric-value">20</span>
        <span class="metric-label">Voluntários ativos</span>
      </article>
      <article class="metric-card">
        <span class="metric-value">4</span>
        <span class="metric-label">Coordenadores de campanhas e estoque</span>
      </article>
    </section>

    <section class="workflow">
      <h2>Fluxo operacional em modernização</h2>
      <p class="section-desc">
        Etapas que deixarão de depender de planilhas e anotações manuais para ganhar
        agilidade e rastreabilidade no sistema da ConectaDoa:
      </p>
      <ol class="steps-grid">
        <li>Recebimento das doações</li>
        <li>Registro dos itens recebidos</li>
        <li>Separação e armazenamento</li>
        <li>Cadastro das famílias atendidas</li>
        <li>Organização das entregas</li>
        <li>Registro da saída dos itens</li>
      </ol>
    </section>

    <footer class="footer">
      Projeto Integrador Extensionista II • Atividade 1 • Vite+ &amp; Express
    </footer>
  </main>
`;

const statusEl = document.querySelector("#api-status");
const metaEl = document.querySelector("#api-meta");
const dotEl = document.querySelector("#status-dot");
const refreshBtn = document.querySelector("#refresh-btn");

async function checkApiHealth() {
  dotEl.className = "dot loading";
  statusEl.textContent = "Status da API: verificando...";
  metaEl.textContent = "Consultando GET /api/health...";
  refreshBtn.disabled = true;

  try {
    const response = await fetch("/api/health");
    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const data = await response.json();
    const formattedDate = new Date(data.timestamp).toLocaleString("pt-BR", {
      dateStyle: "short",
      timeStyle: "medium",
    });

    dotEl.className = "dot ok";
    statusEl.textContent = `Status da API: ${data.status}`;
    metaEl.textContent = `Última verificação: ${formattedDate} • Serviço: ${data.service}`;
  } catch (error) {
    dotEl.className = "dot error";
    statusEl.textContent = "Status da API: indisponível";
    metaEl.textContent = `Não foi possível conectar a /api/health (${error.message}). Verifique se o servidor Express está rodando com "npm run api".`;
  } finally {
    refreshBtn.disabled = false;
  }
}

refreshBtn.addEventListener("click", checkApiHealth);
void checkApiHealth();
