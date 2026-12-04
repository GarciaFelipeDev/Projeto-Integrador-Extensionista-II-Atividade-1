import { cadastrarDoador, editarDoador, excluirDoador, listarDoadores } from "../api.js";
import { celula, mensagem } from "../ui.js";

const ROTULO_TIPO = {
  pessoa_fisica: "Pessoa Física",
  pessoa_juridica: "Pessoa Jurídica",
};

export function telaDoadores(raiz) {
  raiz.innerHTML = `
    <section>
      <h2>Doadores</h2>
      <form id="form-doador" class="cartao grade">
        <input type="hidden" name="id" />
        <label>Nome <input name="nome" required maxlength="150" /></label>
        <label>E-mail <input name="email" type="email" maxlength="100" /></label>
        <label>Telefone <input name="telefone" maxlength="20" /></label>
        <label>Tipo
          <select name="tipo_doador">
            <option value="pessoa_fisica">Pessoa Física</option>
            <option value="pessoa_juridica">Pessoa Jurídica</option>
          </select>
        </label>
        <p id="msg-doador" class="mensagem" hidden></p>
        <div class="acoes">
          <button type="submit">Salvar</button>
          <button type="reset" class="secundario">Limpar</button>
        </div>
      </form>
      <div class="tabela-responsiva">
        <table>
          <thead>
            <tr><th>Nome</th><th>E-mail</th><th>Telefone</th><th>Tipo</th><th></th></tr>
          </thead>
          <tbody id="lista-doadores"></tbody>
        </table>
      </div>
    </section>
  `;

  const form = raiz.querySelector("#form-doador");
  const msg = raiz.querySelector("#msg-doador");
  const corpo = raiz.querySelector("#lista-doadores");

  async function carregar() {
    corpo.innerHTML = "<tr><td colspan='5'>Carregando...</td></tr>";
    try {
      const doadores = await listarDoadores();
      corpo.innerHTML = "";
      if (doadores.length === 0) {
        corpo.innerHTML = "<tr><td colspan='5'>Nenhum doador cadastrado.</td></tr>";
        return;
      }
      for (const d of doadores) {
        const tr = document.createElement("tr");
        celula(tr, d.nome);
        celula(tr, d.email);
        celula(tr, d.telefone);
        celula(tr, ROTULO_TIPO[d.tipo_doador] ?? "Pessoa Física");

        const acoes = celula(tr, "");
        const editar = document.createElement("button");
        editar.type = "button";
        editar.textContent = "Editar";
        editar.className = "secundario";
        editar.onclick = () => {
          form.id.value = d.id_doador;
          form.nome.value = d.nome;
          form.email.value = d.email ?? "";
          form.telefone.value = d.telefone ?? "";
          form.tipo_doador.value = d.tipo_doador ?? "pessoa_fisica";
          form.nome.focus();
        };

        const excluir = document.createElement("button");
        excluir.type = "button";
        excluir.textContent = "Excluir";
        excluir.className = "perigo";
        excluir.onclick = async () => {
          if (!confirm(`Excluir ${d.nome}?`)) return;
          try {
            await excluirDoador(d.id_doador);
            mensagem(msg, "Doador excluído", "sucesso");
            carregar();
          } catch (erro) {
            mensagem(msg, erro.message);
          }
        };

        acoes.append(editar, excluir);
        corpo.append(tr);
      }
    } catch (erro) {
      corpo.innerHTML = "";
      mensagem(msg, erro.message);
    }
  }

  form.addEventListener("submit", async (evento) => {
    evento.preventDefault();
    const dados = {
      nome: form.nome.value.trim(),
      email: form.email.value.trim(),
      telefone: form.telefone.value.trim(),
      tipo_doador: form.tipo_doador.value,
    };
    try {
      if (form.id.value) await editarDoador(form.id.value, dados);
      else await cadastrarDoador(dados);
      mensagem(msg, "Doador salvo", "sucesso");
      form.reset();
      form.id.value = "";
      carregar();
    } catch (erro) {
      mensagem(msg, erro.message);
    }
  });

  form.addEventListener("reset", () => {
    form.id.value = "";
  });

  carregar();
}
