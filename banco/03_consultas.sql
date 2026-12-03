-- PayJobs - consultas da disciplina de Banco de Dados (20 consultas), prontas para executar.
-- Execute no MySQL Workbench (um comando por vez, com o raio) ou no terminal: mysql -u root -p < 03_consultas.sql
-- Para a apresentação e o trabalho escrito: tire um print do resultado de cada consulta.

USE payjobs_bd;

-- 01. Listar todos os usuários ordenados alfabeticamente pelo nome
SELECT id_usuario, nome, email, data_cadastro
FROM Usuario
ORDER BY nome ASC;

-- 02. Buscar clientes de uma cidade específica ou estado usando operadores lógicos
SELECT id_cliente, logradouro, bairro, cidade, uf
FROM Cliente
WHERE cidade = 'Natal' AND uf = 'RN';

-- 03. Listar todas as categorias registradas em ordem alfabética
SELECT id_categoria, nome, descricao
FROM Categoria
ORDER BY nome ASC;

-- 04. Buscar usuários cujo nome contenha um determinado termo
SELECT id_usuario, nome, email, cpf
FROM Usuario
WHERE nome LIKE '%Silva%';

-- 05. Listar todas as solicitações de um cliente, da mais recente para a mais antiga (cliente 1 como exemplo)
SELECT *
FROM Solicitacao
WHERE id_cliente = 1
ORDER BY data_hora DESC;

-- 06. Listar propostas com valor estimado dentro de uma faixa de preço
SELECT id_proposta, id_solicitacao, id_prestador, valor_estimado
FROM Proposta
WHERE valor_estimado BETWEEN 100.00 AND 500.00
ORDER BY valor_estimado ASC;

-- 07. Listar as diferentes cidades onde há clientes cadastrados, sem repetição
SELECT DISTINCT cidade, uf
FROM Cliente
ORDER BY cidade ASC;

-- 08. Encontrar propostas de um prestador ordenadas pelo maior valor (prestador 2 como exemplo)
SELECT id_proposta, id_solicitacao, valor_estimado, data_e_hora
FROM Proposta
WHERE id_prestador = 2
ORDER BY valor_estimado DESC;

-- 09. Listar ordens de serviço que ainda não foram concluídas
SELECT id_os, id_proposta, inicio_execucao, status
FROM OrdemDeServico
WHERE status <> 'Concluida';

-- 10. Calcular a soma total arrecadada por cada forma de pagamento
SELECT forma_pagamento, SUM(valor_total) AS total_arrecadado
FROM Pagamento
WHERE status_pagamento = 'Pago'
GROUP BY forma_pagamento;

-- 11. Obter o menor e o maior valor estimado entre todas as propostas enviadas (corrigida: o documento usa valor_minimo e valor_maximo, colunas que não existem em Proposta)
SELECT MIN(valor_estimado) AS menor_proposta, MAX(valor_estimado) AS maior_proposta
FROM Proposta;

-- 12. Calcular a média das notas de cada prestador, dos mais bem avaliados para os menos
SELECT id_prestador, AVG(nota) AS media_notas
FROM Avaliacao
GROUP BY id_prestador
ORDER BY media_notas DESC;

-- 13. Listar prestadores que possuem média de avaliação superior a 3.5  <<< consulta usada no formulário da interface
SELECT id_prestador, AVG(nota) AS media_notas, COUNT(*) AS total_avaliacoes
FROM Avaliacao
GROUP BY id_prestador
HAVING AVG(nota) > 3.5;

-- 14. Listar usuários que também estão cadastrados como prestadores
SELECT id_usuario, nome, email
FROM Usuario
WHERE id_usuario IN (SELECT id_usuario FROM Prestador);

-- 15. Listar clientes que ainda não realizaram nenhuma solicitação
SELECT id_cliente, id_usuario, cidade
FROM Cliente
WHERE id_cliente NOT IN (SELECT id_cliente FROM Solicitacao);

-- 16. Contar a quantidade de solicitações agrupadas por estado, da maior demanda para a menor
SELECT estado_solicitacao, COUNT(*) AS quantidade
FROM Solicitacao
GROUP BY estado_solicitacao
ORDER BY quantidade DESC;

-- 17. Listar o total de propostas enviadas por cada prestador
SELECT id_prestador, COUNT(id_proposta) AS total_propostas
FROM Proposta
GROUP BY id_prestador
ORDER BY total_propostas DESC;

-- 18. Unir os IDs de usuários que são clientes ou prestadores em uma única lista
(SELECT id_usuario FROM Cliente)
UNION
(SELECT id_usuario FROM Prestador);

-- 19. Encontrar o(s) pagamento(s) com valor maior ou igual a todos os pagamentos pendentes
SELECT id_pagamento, id_os, valor_total, forma_pagamento
FROM Pagamento
WHERE valor_total >= ALL (
  SELECT valor_total
  FROM Pagamento
  WHERE status_pagamento = 'Pendente');

-- 20. Contar quantas avaliações cada cliente já realizou, exibindo só quem fez mais de 2
SELECT id_cliente, COUNT(id_avaliacao) AS total_avaliacoes
FROM Avaliacao
GROUP BY id_cliente
HAVING COUNT(id_avaliacao) > 2
ORDER BY total_avaliacoes DESC;
