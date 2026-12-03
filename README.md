# PayJobs

Plataforma que conecta clientes a prestadores de serviço. Trabalho interdisciplinar da Unidade 3.

## Estrutura

```
PayJobs/
├── banco/                       MySQL
│   ├── 01_schema.sql              tabelas (esquema normalizado da disciplina de BD)
│   └── 02_dados_exemplo.sql       dados de demonstração
├── backend/                     Java (Maven)
│   ├── pom.xml
│   ├── dados/                     biblioteca Java pura com JDBC (todo o SQL está aqui)
│   │   └── src/main/java/br/payjobs/dados/
│   │       ├── Conexao.java            conexão JDBC (variáveis de ambiente)
│   │       ├── SolicitacaoDao.java     CRUD de solicitações
│   │       ├── ConsultaDao.java        consulta: prestadores bem avaliados
│   │       ├── ApoioDao.java           listas dos campos de seleção
│   │       ├── Modelos.java            records simples (sem @Entity)
│   │       └── DadosException.java, RegraNegocioException.java
│   └── api/                       Spring Boot: somente a camada web
│       └── src/main/java/br/payjobs/api/
│           ├── Aplicacao.java
│           ├── SolicitacaoController.java, ApoioController.java, ConsultaController.java
│           └── TratadorErros.java
├── frontend/                    interface em HTML, CSS e JavaScript puro
│   ├── index.html, styles.css, app.js
├── executar.bat                 inicia o sistema no Windows
└── README.md
```

## Como funciona

```
Navegador ──► Spring Boot (porta 8080) ──► dados (JDBC) ──► MySQL (payjobs_bd)
 frontend/      controllers /api/...         DAOs com SQL
```

- O Spring Boot só recebe as requisições HTTP e entrega a tela. Ao compilar, o Maven publica a pasta `frontend/` dentro da aplicação, então tela e API ficam no mesmo endereço (sem CORS e sem segundo servidor).
- Todo o acesso ao banco está na biblioteca `dados`: Java puro, `java.sql` e o driver `mysql-connector-j`, com `PreparedStatement`. Não há JPA, Hibernate nem `@Entity`.

## Como executar

Pré-requisitos: JDK 17 ou superior, Maven e MySQL 8.0.16 ou superior.

1. Crie o banco, nesta ordem (no **Prompt de Comando**, não no PowerShell, que não aceita o `<`):
   ```
   mysql --default-character-set=utf8mb4 -u root -p < banco\01_schema.sql
   mysql --default-character-set=utf8mb4 -u root -p < banco\02_dados_exemplo.sql
   ```
   Alternativa: no MySQL Workbench, abra cada arquivo (File > Open SQL Script) e execute com o raio.
2. Abra `executar.bat`, preencha `DB_PASSWORD` e execute. Ou, no PowerShell:
   ```
   $env:DB_USER="root"; $env:DB_PASSWORD="sua_senha"
   cd backend
   mvn -pl api -am spring-boot:run
   ```
3. Acesse http://localhost:8080

Variáveis opcionais: `DB_HOST` (localhost), `DB_PORT` (3306), `DB_NAME` (payjobs_bd), `DB_SSL_MODE` (PREFERRED), `DB_URL` (URL JDBC completa, substitui as anteriores) e `PORT` (8080).

## API REST

| Método e rota | Função |
|---|---|
| GET /api/solicitacoes?idCliente= | Lista (da mais recente para a mais antiga) |
| GET /api/solicitacoes/{id} | Busca uma |
| POST /api/solicitacoes | Cria (idCliente, idCategoria, estadoSolicitacao, dataHora) |
| PUT /api/solicitacoes/{id} | Atualiza (estado e data/hora vazios mantêm o valor atual) |
| DELETE /api/solicitacoes/{id} | Exclui (409 se houver propostas vinculadas) |
| GET /api/clientes, /api/categorias, /api/estados | Listas dos campos de seleção |
| GET /api/consultas/prestadores-bem-avaliados?mediaMinima=3.5 | Consulta com GROUP BY e HAVING |

Erros voltam como `{"erro": "mensagem"}` com status 400, 404, 409 ou 500.
