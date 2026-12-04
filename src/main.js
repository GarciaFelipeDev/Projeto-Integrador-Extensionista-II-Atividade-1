import "./style.css";
import { lerNomeUsuario, lerToken, sair } from "./api.js";
import { telaDoacoes } from "./pages/doacoes.js";
import { telaDoadores } from "./pages/doadores.js";
import { telaLogin } from "./pages/login.js";

const app = document.querySelector("#app");

function mostrarApp() {
  app.innerHTML = `
    <header class="topo">
      <strong>ConectaDoa</strong>
      <nav>
        <button type="button" data-tela="doadores">Doadores</button>
        <button type="button" data-tela="doacoes">Doações</button>
      </nav>
      <span class="usuario"></span>
      <button type="button" id="sair" class="secundario">Sair</button>
    </header>
    <div id="conteudo"></div>
  `;

  app.querySelector(".usuario").textContent = lerNomeUsuario();
  const conteudo = app.querySelector("#conteudo");
  const botoesNav = [...app.querySelectorAll("nav button")];
  const telas = { doadores: telaDoadores, doacoes: telaDoacoes };

  function abrirTela(nome) {
    for (const botao of botoesNav) {
      botao.classList.toggle("ativo", botao.dataset.tela === nome);
    }
    telas[nome](conteudo);
  }

  for (const botao of botoesNav) {
    botao.onclick = () => abrirTela(botao.dataset.tela);
  }

  app.querySelector("#sair").onclick = () => {
    sair();
    iniciar();
  };

  abrirTela("doadores");
}

function iniciar() {
  if (lerToken()) mostrarApp();
  else telaLogin(app, mostrarApp);
}

iniciar();
