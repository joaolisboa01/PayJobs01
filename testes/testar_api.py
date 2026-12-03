"""Teste automático da API do PayJobs (só biblioteca padrão do Python).

Uso (com o sistema rodando e os dados de exemplo carregados):
    python testar_api.py                      -> testa http://localhost:8080
    python testar_api.py http://localhost:8081

Cria uma solicitação de teste e apaga no final. Os testes marcados com (*) dependem dos
dados de exemplo (banco/02_dados_exemplo.sql) e podem falhar se esses dados forem alterados.
"""
import json
import sys
import urllib.error
import urllib.request

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8080").rstrip("/")
resultados = []


def chamar(metodo, caminho, corpo=None):
    dados = json.dumps(corpo).encode() if corpo is not None else None
    req = urllib.request.Request(BASE + caminho, data=dados, method=metodo,
                                 headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            texto = r.read().decode()
            return r.status, (json.loads(texto) if texto else None)
    except urllib.error.HTTPError as e:
        texto = e.read().decode()
        try:
            return e.code, json.loads(texto)
        except ValueError:
            return e.code, texto


def teste(nome, condicao, detalhe=""):
    resultados.append(condicao)
    print(f"{'OK    ' if condicao else 'FALHA '} {nome}" + ("" if condicao else f"   -> {detalhe}"))


def main():
    try:
        s, clientes = chamar("GET", "/api/clientes")
    except OSError as e:
        sys.exit(f"Não consegui conectar em {BASE}. O sistema está rodando? ({e})")

    # ---- listas de apoio ----
    teste("01 GET /api/clientes devolve id e nome", s == 200 and clientes and {"id", "nome"} <= set(clientes[0]), (s, clientes))
    teste("02 (*) 4 clientes de exemplo, incluindo Ana Silva", len(clientes) >= 4 and any(c["nome"] == "Ana Silva" for c in clientes))
    s, categorias = chamar("GET", "/api/categorias")
    teste("03 (*) GET /api/categorias: 10 categorias, com Encanador", s == 200 and len(categorias) >= 10 and any(c["nome"] == "Encanador" for c in categorias))
    s, estados = chamar("GET", "/api/estados")
    teste("04 GET /api/estados: os 3 estados", s == 200 and estados == ["Aguardando Orcamento", "Contratada", "Cancelada"], estados)

    # ---- READ ----
    s, lista = chamar("GET", "/api/solicitacoes")
    campos = {"idSolicitacao", "idCliente", "clienteNome", "idCategoria", "categoriaNome", "dataHora", "estadoSolicitacao"}
    teste("05 GET /api/solicitacoes com os campos esperados pela tela", s == 200 and lista and campos <= set(lista[0]), (s, lista[:1] if lista else lista))
    teste("06 (*) 7 solicitações de exemplo, da mais recente para a mais antiga",
          len(lista) >= 7 and [x["dataHora"] for x in lista] == sorted((x["dataHora"] for x in lista), reverse=True))
    s, do_cliente = chamar("GET", "/api/solicitacoes?idCliente=1")
    teste("07 filtro por cliente devolve só o cliente 1", s == 200 and do_cliente and all(x["idCliente"] == 1 for x in do_cliente), do_cliente)

    # ---- CREATE / READ / UPDATE / DELETE ----
    id_cliente, id_cat = clientes[0]["id"], categorias[0]["id"]
    s, nova = chamar("POST", "/api/solicitacoes", {"idCliente": id_cliente, "idCategoria": id_cat})
    teste("08 CREATE (POST) devolve 201 com estado padrão", s == 201 and nova["estadoSolicitacao"] == "Aguardando Orcamento", (s, nova))
    if s != 201:
        return
    sid = nova["idSolicitacao"]
    s, uma = chamar("GET", f"/api/solicitacoes/{sid}")
    teste("09 READ (GET por id) encontra a solicitação criada", s == 200 and uma["idSolicitacao"] == sid, (s, uma))
    s, atual = chamar("PUT", f"/api/solicitacoes/{sid}", {"idCliente": id_cliente, "idCategoria": categorias[1]["id"],
                                                        "estadoSolicitacao": "Contratada", "dataHora": "2026-12-01T10:30"})
    teste("10 UPDATE (PUT) altera categoria, estado e data", s == 200 and atual["estadoSolicitacao"] == "Contratada"
          and atual["idCategoria"] == categorias[1]["id"] and atual["dataHora"].startswith("2026-12-01T10:30"), (s, atual))
    s, mantido = chamar("PUT", f"/api/solicitacoes/{sid}", {"idCliente": id_cliente, "idCategoria": id_cat})
    teste("11 UPDATE sem estado/data mantém os valores atuais", s == 200 and mantido["estadoSolicitacao"] == "Contratada"
          and mantido["dataHora"].startswith("2026-12-01T10:30"), (s, mantido))
    s, _ = chamar("DELETE", f"/api/solicitacoes/{sid}")
    teste("12 DELETE devolve 204", s == 204, s)
    s, _ = chamar("GET", f"/api/solicitacoes/{sid}")
    teste("13 após excluir, GET devolve 404", s == 404, s)

    # ---- erros e regras ----
    s, r = chamar("DELETE", "/api/solicitacoes/1")
    teste("14 (*) excluir solicitação com propostas vinculadas devolve 409 (chave estrangeira)", s == 409 and "erro" in r, (s, r))
    s, r = chamar("POST", "/api/solicitacoes", {"idCategoria": id_cat})
    teste("15 criar sem cliente devolve 400", s == 400 and "erro" in r, (s, r))
    s, r = chamar("POST", "/api/solicitacoes", {"idCliente": id_cliente, "idCategoria": id_cat, "estadoSolicitacao": "Inventado"})
    teste("16 estado inválido devolve 400", s == 400 and "erro" in r, (s, r))
    s, r = chamar("POST", "/api/solicitacoes", {"idCliente": 999999, "idCategoria": id_cat})
    teste("17 cliente inexistente devolve 400", s == 400 and "erro" in r, (s, r))
    s, r = chamar("PUT", "/api/solicitacoes/999999", {"idCliente": id_cliente, "idCategoria": id_cat})
    teste("18 atualizar inexistente devolve 404", s == 404, (s, r))
    s, r = chamar("DELETE", "/api/solicitacoes/999999")
    teste("19 excluir inexistente devolve 404", s == 404, (s, r))

    # ---- consulta ----
    s, c35 = chamar("GET", "/api/consultas/prestadores-bem-avaliados?mediaMinima=3.5")
    teste("20 consulta devolve sql, mediaMinima e linhas", s == 200 and {"sql", "mediaMinima", "linhas"} <= set(c35), (s, c35))
    teste("21 todas as médias retornadas são maiores que 3,5 e o SQL tem HAVING",
          all(l["mediaNotas"] > 3.5 for l in c35["linhas"]) and "HAVING AVG(nota) > ?" in c35["sql"], c35)
    teste("22 (*) com 3,5 aparecem Eduardo Mendes (5,00) e Fernanda Rocha (4,00)",
          [(l["nome"], l["mediaNotas"]) for l in c35["linhas"]] == [("Eduardo Mendes", 5.0), ("Fernanda Rocha", 4.0)], c35["linhas"])
    s, c2 = chamar("GET", "/api/consultas/prestadores-bem-avaliados?mediaMinima=2")
    teste("23 (*) baixando o filtro para 2, Gustavo Alves (3,00) também aparece", s == 200 and len(c2["linhas"]) == 3, c2)
    s, c5 = chamar("GET", "/api/consultas/prestadores-bem-avaliados?mediaMinima=5")
    teste("24 com 5 não há prestador (média precisa ser MAIOR que 5)", s == 200 and c5["linhas"] == [], c5)
    s, r = chamar("GET", "/api/consultas/prestadores-bem-avaliados?mediaMinima=7")
    teste("25 média fora de 0 a 5 devolve 400", s == 400 and "erro" in r, (s, r))

    ok = sum(resultados)
    print(f"\n{ok} de {len(resultados)} testes passaram.")
    sys.exit(0 if ok == len(resultados) else 1)


main()
