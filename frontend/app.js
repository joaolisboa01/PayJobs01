// PayJobs - interface web (HTML/CSS/JS puro). Fala com a API REST em /api.
// Para abrir o HTML separado da API, defina antes: <script>window.PAYJOBS_API = "http://localhost:8080"</script>
const API = (window.PAYJOBS_API || "").replace(/\/$/, "");
let idEditando = null;

const $ = (id) => document.getElementById(id);

function el(tag, texto, classe) {
  const e = document.createElement(tag);
  if (texto !== undefined && texto !== null) e.textContent = texto;
  if (classe) e.className = classe;
  return e;
}

async function chamar(caminho, opcoes = {}) {
  const resp = await fetch(API + caminho, { headers: { "Content-Type": "application/json" }, ...opcoes });
  if (resp.status === 204) return null;
  const corpo = await resp.json().catch(() => ({}));
  if (!resp.ok) throw new Error(corpo.erro || "Erro " + resp.status);
  return corpo;
}

let temporizador;
function avisar(texto, tipo = "ok") {
  const m = $("mensagem");
  m.textContent = texto;
  m.className = "mensagem " + tipo;
  m.hidden = false;
  clearTimeout(temporizador);
  temporizador = setTimeout(() => (m.hidden = true), 5000);
}

function formatarData(iso) {
  const d = new Date(iso);
  return d.toLocaleDateString("pt-BR") + " " + d.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" });
}

function preencherSelect(select, itens, vazio) {
  select.replaceChildren();
  if (vazio) select.append(new Option(vazio, ""));
  itens.forEach((i) => select.append(new Option(i.nome ?? i, i.id ?? i)));
}

// ---------- Abas ----------
document.querySelectorAll(".aba").forEach((botao) =>
  botao.addEventListener("click", () => {
    document.querySelectorAll(".aba").forEach((b) => b.classList.toggle("ativa", b === botao));
    ["aba-solicitacoes", "aba-consulta"].forEach((id) => ($(id).hidden = id !== botao.dataset.alvo));
  })
);

// ---------- CRUD de solicitações ----------
async function carregarApoio() {
  const [clientes, categorias, estados] = await Promise.all([
    chamar("/api/clientes"), chamar("/api/categorias"), chamar("/api/estados"),
  ]);
  preencherSelect($("campo-cliente"), clientes);
  preencherSelect($("campo-categoria"), categorias);
  preencherSelect($("campo-estado"), estados);
  preencherSelect($("filtro-cliente"), clientes, "Todos os clientes");
}

async function listar() {
  const idCliente = $("filtro-cliente").value;
  const lista = await chamar("/api/solicitacoes" + (idCliente ? "?idCliente=" + idCliente : ""));
  const corpo = $("corpo-solicitacoes");
  corpo.replaceChildren();
  if (lista.length === 0) {
    const tr = el("tr");
    const td = el("td", "Nenhuma solicitação encontrada.", "vazio");
    td.colSpan = 6;
    tr.append(td);
    corpo.append(tr);
    return;
  }
  lista.forEach((s) => {
    const tr = el("tr");
    const estado = el("span", s.estadoSolicitacao, "estado " + s.estadoSolicitacao.split(" ")[0].toLowerCase());
    const tdEstado = el("td");
    tdEstado.append(estado);

    const editar = el("button", "Editar", "pequeno");
    editar.addEventListener("click", () => iniciarEdicao(s));
    const excluir = el("button", "Excluir", "pequeno perigo");
    excluir.addEventListener("click", () => excluirSolicitacao(s));
    const tdAcoes = el("td");
    tdAcoes.append(editar, excluir);

    tr.append(el("td", s.idSolicitacao), el("td", s.clienteNome), el("td", s.categoriaNome),
              el("td", formatarData(s.dataHora)), tdEstado, tdAcoes);
    corpo.append(tr);
  });
}

function limparFormulario() {
  idEditando = null;
  $("form-solicitacao").reset();
  $("titulo-form").textContent = "Nova solicitação";
  $("btn-salvar").textContent = "Cadastrar";
  $("btn-cancelar").hidden = true;
}

function iniciarEdicao(s) {
  idEditando = s.idSolicitacao;
  $("campo-cliente").value = s.idCliente;
  $("campo-categoria").value = s.idCategoria;
  $("campo-estado").value = s.estadoSolicitacao;
  $("campo-data").value = s.dataHora.slice(0, 16);
  $("titulo-form").textContent = "Editar solicitação nº " + s.idSolicitacao;
  $("btn-salvar").textContent = "Salvar alterações";
  $("btn-cancelar").hidden = false;
  window.scrollTo({ top: 0, behavior: "smooth" });
}

async function excluirSolicitacao(s) {
  if (!confirm("Excluir a solicitação nº " + s.idSolicitacao + "?")) return;
  try {
    await chamar("/api/solicitacoes/" + s.idSolicitacao, { method: "DELETE" });
    avisar("Solicitação excluída.");
    if (idEditando === s.idSolicitacao) limparFormulario();
    await listar();
  } catch (e) {
    avisar(e.message, "erro");
  }
}

$("form-solicitacao").addEventListener("submit", async (ev) => {
  ev.preventDefault();
  const corpo = {
    idCliente: Number($("campo-cliente").value),
    idCategoria: Number($("campo-categoria").value),
    estadoSolicitacao: $("campo-estado").value,
    dataHora: $("campo-data").value || null,
  };
  try {
    if (idEditando === null) {
      await chamar("/api/solicitacoes", { method: "POST", body: JSON.stringify(corpo) });
      avisar("Solicitação cadastrada.");
    } else {
      await chamar("/api/solicitacoes/" + idEditando, { method: "PUT", body: JSON.stringify(corpo) });
      avisar("Solicitação atualizada.");
    }
    limparFormulario();
    await listar();
  } catch (e) {
    avisar(e.message, "erro");
  }
});

$("btn-cancelar").addEventListener("click", limparFormulario);
$("filtro-cliente").addEventListener("change", () => listar().catch((e) => avisar(e.message, "erro")));

// ---------- Formulário de consulta ----------
$("form-consulta").addEventListener("submit", async (ev) => {
  ev.preventDefault();
  try {
    const r = await chamar("/api/consultas/prestadores-bem-avaliados?mediaMinima=" + $("campo-media").value);
    const corpo = $("corpo-consulta");
    corpo.replaceChildren();
    r.linhas.forEach((l) => {
      const tr = el("tr");
      tr.append(el("td", l.idPrestador), el("td", l.nome),
                el("td", l.mediaNotas.toFixed(2).replace(".", ",")), el("td", l.totalAvaliacoes));
      corpo.append(tr);
    });
    $("sem-resultado").hidden = r.linhas.length > 0;
    $("sql-consulta").textContent = r.sql.replace(/ (FROM|JOIN|GROUP BY|HAVING|ORDER BY) /g, "\n$1 ") +
      "\n\n-- parâmetro (?) = " + r.mediaMinima;
    $("resultado-consulta").hidden = false;
  } catch (e) {
    avisar(e.message, "erro");
  }
});

// ---------- Início ----------
carregarApoio().then(listar).catch((e) => avisar("Não foi possível carregar os dados: " + e.message, "erro"));
