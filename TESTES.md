# PayJobs - Roteiro de testes e de apresentação

Marque `[x]` conforme for testando. Tire os prints indicados: eles servem para o trabalho escrito.

## 1. Preparação

- [ ] `java -version` mostra 17 ou superior e `mvn -v` funciona
- [ ] MySQL ligado; `banco/01_schema.sql` e `banco/02_dados_exemplo.sql` executados
- [ ] Sistema iniciado (`executar.bat`) e a janela mostra `Started Aplicacao in ... seconds`
- [ ] http://localhost:8080 abre a tela com as duas abas

## 2. Teste automático da API (2 minutos)

Com o sistema rodando, em outro Prompt de Comando, na pasta `PayJobs`:

```
python testes\testar_api.py
```

Resultado esperado: `25 de 25 testes passaram.` Os testes marcados com (*) dependem dos dados de exemplo.
Se algum falhar, a linha mostra o que veio da API. Me mandem essa linha.

## 3. Testes pela interface (CRUD)

| Nº | O que fazer | Resultado esperado |
|---|---|---|
| 1 | Abrir a aba "Solicitações de serviço" | Os campos Cliente, Categoria e Estado vêm preenchidos (4 clientes, 10 categorias, 3 estados) e a tabela mostra 7 solicitações, da mais recente para a mais antiga |
| 2 | Filtrar por cliente "Ana Silva" | Só as solicitações nº 3, 2 e 1 |
| 3 | **Criar:** cliente Diego Lima, categoria Jardineiro, estado padrão, data vazia, "Cadastrar" | Mensagem de sucesso; nova linha no topo com a data de agora e estado "Aguardando Orcamento" |
| 4 | **Criar** de novo escolhendo uma data e hora | A data aparece como escolhida |
| 5 | **Editar** a solicitação criada: trocar a categoria e o estado para "Contratada", "Salvar alterações" | A linha muda; o título do formulário volta para "Nova solicitação" |
| 6 | Clicar em "Editar" e depois em "Cancelar edição" | O formulário limpa e nada é alterado |
| 7 | **Excluir** a solicitação que você criou (confirmar) | A linha some |
| 8 | **Excluir** a solicitação nº 1 (tem propostas) | Mensagem de erro: não é possível excluir, há propostas vinculadas. A linha continua |
| 9 | Excluir a nº 7 (cancelada, sem propostas) | Funciona. Atenção: ela é dado de exemplo, rode o `02_dados_exemplo.sql` de novo para recuperar |

Prints: tela inicial com a lista (3.1), formulário preenchido (3.3), tabela depois de criar (3.3), edição (3.5), mensagem de erro da exclusão (3.8).

## 4. Teste do formulário de consulta

Aba "Consulta: prestadores bem avaliados":

| Média mínima | Resultado esperado |
|---|---|
| 3,5 (padrão) | Eduardo Mendes (5,00) e Fernanda Rocha (4,00), 1 avaliação cada |
| 2 | Também aparece Gustavo Alves (3,00) |
| 4 | Só Eduardo Mendes (é "maior que", então Fernanda com 4,00 não entra) |
| 5 | Nenhum prestador: mensagem de lista vazia |
| 7 (a tela pode bloquear) | Se chegar à API: erro 400 "entre 0 e 5" |

Embaixo da tabela aparece a **consulta SQL executada**, com o `HAVING AVG(nota) > ?`. Tire um print.

## 5. Teste direto no banco (as 20 consultas da disciplina)

No MySQL Workbench, abra `banco/03_consultas.sql` e execute cada consulta (uma por vez, com o raio). Resultado esperado com os dados de exemplo:

| Nº | Consulta | Resultado esperado |
|---|---|---|
| 01 | Usuários por nome | 7 linhas (Ana a Gustavo) |
| 02 | Clientes de Natal/RN | 2 (Ana e Bruno) |
| 03 | Categorias em ordem alfabética | 10 linhas |
| 04 | Nome contém "Silva" | 2 (Ana Silva e Carla Silva) |
| 05 | Solicitações do cliente 1 | 3 (nº 3, 2, 1) |
| 06 | Propostas entre 100 e 500 | 5 (150, 180, 250, 320, 480) |
| 07 | Cidades distintas | Natal, Parnamirim, Recife |
| 08 | Propostas do prestador 2 | 3 (320, 250, 180) |
| 09 | OS não concluídas | 1 (OS 4, Em Execucao) |
| 10 | Total por forma de pagamento | Cartao 250,00 e Pix 630,00 |
| 11 | Menor e maior proposta | 90,00 e 700,00 (corrigida, veja a observação abaixo) |
| 12 | Média por prestador | 1: 5,0; 2: 4,0; 3: 3,0 |
| 13 | Média acima de 3,5 | 2 linhas (prestadores 1 e 2) |
| 14 | Usuários que são prestadores | 3 (Eduardo, Fernanda, Gustavo) |
| 15 | Clientes sem solicitação | 1 (cliente 4, Recife) |
| 16 | Solicitações por estado | Contratada 4, Aguardando Orcamento 2, Cancelada 1 |
| 17 | Propostas por prestador | 3 e 2 com 3 cada (empate), 1 com 2 |
| 18 | UNION de clientes e prestadores | 7 ids (1 a 7) |
| 19 | Pagamento >= todos os pendentes | 2 (pagamento 3, 480, e pagamento 4, 320) |
| 20 | Clientes com mais de 2 avaliações | 1 (cliente 1, com 3) |

**Observação sobre a consulta 11:** no documento da disciplina ela usa `valor_mínimo` e `valor_máximo`, colunas que não existem na tabela Proposta. Aqui está corrigida para `valor_estimado`. Avisem o professor ou corrijam no documento de BD.

Para conferir o efeito do CRUD no banco, depois de cada operação da interface execute:

```sql
SELECT * FROM Solicitacao ORDER BY id_solicitacao DESC LIMIT 5;
```

## 6. Prints para o trabalho escrito

- [ ] Estrutura de pastas do projeto
- [ ] Tela inicial (lista de solicitações)
- [ ] Formulário de cadastro preenchido e o resultado (CREATE)
- [ ] Edição (UPDATE) e exclusão (DELETE), mais a mensagem de erro da exclusão bloqueada
- [ ] Formulário de consulta com resultado e o SQL exibido
- [ ] As consultas 01 a 20 executadas no Workbench (pelo menos as usadas na apresentação)
- [ ] Resultado do `testar_api.py` (25 de 25)
- [ ] Código: `SolicitacaoDao.java`, `ConsultaDao.java` e os dois `pom.xml`

## 7. Roteiro da apresentação (cerca de 8 a 10 minutos; todos os integrantes falam)

1. **Contexto (1 min):** o PayJobs conecta clientes a prestadores de serviço (encanador, eletricista etc.): o cliente pede, o prestador envia proposta, vira ordem de serviço, pagamento e avaliação.
2. **Banco (2 min):** mostrar o DER e o esquema normalizado (3FN). Explicar a separação Usuario, Cliente e Prestador e as chaves estrangeiras.
3. **Arquitetura (1 min):** desenho `Navegador -> Spring Boot -> JDBC -> MySQL`. Spring Boot só recebe HTTP; todo o SQL está em Java puro com JDBC.
4. **Demonstração do CRUD (3 min):** criar, editar, excluir e a exclusão bloqueada pela chave estrangeira. Depois de criar, mostrar o registro no Workbench.
5. **Demonstração da consulta (1 min):** média 3,5, depois 4, e mostrar o SQL exibido na tela (GROUP BY e HAVING).
6. **Código (1 min):** abrir `SolicitacaoDao.java` e mostrar um `PreparedStatement`; abrir `api/pom.xml` mostrando que só há `starter-web` (sem JPA).
7. **Encerramento:** o que ficou fora do escopo (login, propostas, ordens e pagamento na interface) e como seguiria.

Prepare um plano B: os prints do item 6 e o `testar_api.py` já executado, caso o sistema não suba no dia.

## 8. Perguntas prováveis e respostas curtas

- **Onde está o acesso ao banco em JDBC?** No módulo `backend/dados`: `Conexao.java` abre a conexão e os DAOs executam o SQL com `PreparedStatement`.
- **Por que usam Spring Boot?** Só para receber as requisições HTTP e entregar a tela, como o enunciado permite. Ele não acessa o banco.
- **Não usam JPA/`@Entity`?** Não. O `pom.xml` não tem JPA e os dados trafegam em `record`s simples (`Modelos.java`). Para provar: `findstr /s /i /c:"@Entity" /c:"persistence" backend\*.java` não retorna nada (não busquem só "Entity": `ResponseEntity` do Spring contém essa palavra).
- **Como evitam SQL injection?** Todos os valores entram por `?` no `PreparedStatement`, nunca por concatenação de texto.
- **O que acontece ao excluir uma solicitação com propostas?** A chave estrangeira (`ON DELETE RESTRICT`) bloqueia, o DAO captura a exceção e a API devolve 409 com mensagem clara.
- **Qual a diferença entre WHERE e HAVING?** WHERE filtra linhas antes de agrupar; HAVING filtra os grupos depois do `AVG`. Na consulta, só ficam os prestadores com média acima do valor informado.
- **Por que o esquema está em 3FN?** Dados de login ficam em Usuario; o endereço, só em Cliente; a biografia, só em Prestador; nada se repete em várias tabelas.
- **E o pool de conexões?** Não há: cada operação abre e fecha a própria conexão, o suficiente para o protótipo. Em produção usaria um pool (por exemplo HikariCP).
- **Como a data/hora vazia vira "agora"?** O SQL usa `COALESCE(?, NOW())`: com valor nulo, o MySQL grava o horário atual.
