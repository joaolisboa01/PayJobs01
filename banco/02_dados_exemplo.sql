-- PayJobs - ARQUIVO 2 DE 2: dados de exemplo para a demonstração (senhas fictícias).
-- Execute DEPOIS de 01_schema.sql. Pode ser executado de novo: INSERT IGNORE ignora o que já existe.
-- No terminal do Windows use:  mysql --default-character-set=utf8mb4 -u root -p < 02_dados_exemplo.sql

USE payjobs_bd;
SET NAMES utf8mb4;
INSERT IGNORE INTO Usuario (id_usuario, nome, email, senha, cpf) VALUES
 (1, 'Ana Silva',      'ana@exemplo.com',      'senha123', '11111111111'),
 (2, 'Bruno Souza',    'bruno@exemplo.com',    'senha123', '22222222222'),
 (3, 'Carla Silva',    'carla@exemplo.com',    'senha123', '33333333333'),
 (4, 'Diego Lima',     'diego@exemplo.com',    'senha123', '44444444444'),
 (5, 'Eduardo Mendes', 'eduardo@exemplo.com',  'senha123', '55555555555'),
 (6, 'Fernanda Rocha', 'fernanda@exemplo.com', 'senha123', '66666666666'),
 (7, 'Gustavo Alves',  'gustavo@exemplo.com',  'senha123', '77777777777');

INSERT IGNORE INTO Cliente (id_cliente, id_usuario, logradouro, bairro, cidade, uf, cep) VALUES
 (1, 1, 'Rua das Flores, 100',   'Tirol',     'Natal',      'RN', '59020000'),
 (2, 2, 'Av. Prudente, 200',     'Centro',    'Natal',      'RN', '59025000'),
 (3, 3, 'Rua do Sol, 50',        'Cohabinal', 'Parnamirim', 'RN', '59140000'),
 (4, 4, 'Rua da Aurora, 300',    'Boa Vista', 'Recife',     'PE', '50050000');

INSERT IGNORE INTO Prestador (id_prestador, id_usuario, biografia) VALUES
 (1, 5, 'Encanador e pedreiro com 10 anos de experiência.'),
 (2, 6, 'Eletricista residencial e predial.'),
 (3, 7, 'Pintor e jardineiro.');

INSERT IGNORE INTO Categoria (nome, descricao) VALUES
 ('Encanador',                  'Vazamentos, instalações hidráulicas, desentupimento'),
 ('Eletricista',                'Instalações elétricas, tomadas, chuveiros, quadros'),
 ('Pedreiro',                   'Reformas, alvenaria, reboco, pisos e azulejos'),
 ('Pintor',                     'Pintura de paredes, portões e fachadas'),
 ('Jardineiro',                 'Poda, corte de grama, paisagismo e manutenção de jardins'),
 ('Marceneiro',                 'Móveis sob medida, portas, consertos em madeira'),
 ('Diarista',                   'Limpeza residencial e pós-obra'),
 ('Chaveiro',                   'Abertura de portas, cópias e troca de fechaduras'),
 ('Técnico de ar-condicionado', 'Instalação, limpeza e manutenção de ar-condicionado'),
 ('Montador de móveis',         'Montagem e desmontagem de móveis');

INSERT IGNORE INTO Solicitacao (id_solicitacao, id_cliente, id_categoria, data_hora, estado_solicitacao) VALUES
 (1, 1, 1, '2026-11-01 10:00:00', 'Contratada'),
 (2, 1, 2, '2026-11-03 09:30:00', 'Contratada'),
 (3, 1, 4, '2026-11-05 14:00:00', 'Contratada'),
 (4, 2, 2, '2026-11-06 08:15:00', 'Contratada'),
 (5, 2, 5, '2026-11-08 16:40:00', 'Aguardando Orcamento'),
 (6, 3, 3, '2026-11-09 11:00:00', 'Aguardando Orcamento'),
 (7, 3, 1, '2026-11-10 13:20:00', 'Cancelada');

INSERT IGNORE INTO Proposta (id_proposta, id_solicitacao, id_prestador, valor_estimado, data_e_hora, observacoes) VALUES
 (1, 1, 1, 150.00, '2026-11-02 09:00:00', 'Troca de sifão e vedação'),
 (2, 1, 2, 180.00, '2026-11-02 10:00:00', NULL),
 (3, 2, 2, 250.00, '2026-11-04 09:00:00', 'Inclui material'),
 (4, 3, 3, 480.00, '2026-11-06 09:00:00', 'Duas demãos de tinta'),
 (5, 4, 2, 320.00, '2026-11-07 09:00:00', NULL),
 (6, 5, 3,  90.00, '2026-11-09 09:00:00', 'Poda e limpeza'),
 (7, 6, 1, 700.00, '2026-11-10 09:00:00', NULL),
 (8, 6, 3, 650.00, '2026-11-10 10:00:00', 'Material por conta do cliente');

INSERT IGNORE INTO OrdemDeServico (id_os, id_proposta, inicio_execucao, conclusao, status) VALUES
 (1, 1, '2026-11-03 08:00:00', '2026-11-03 11:00:00', 'Concluida'),
 (2, 3, '2026-11-05 08:00:00', '2026-11-05 12:00:00', 'Concluida'),
 (3, 4, '2026-11-07 08:00:00', '2026-11-08 17:00:00', 'Concluida'),
 (4, 5, '2026-11-09 08:00:00', NULL,                  'Em Execucao');

INSERT IGNORE INTO Pagamento (id_pagamento, id_os, valor_total, forma_pagamento, status_pagamento) VALUES
 (1, 1, 150.00, 'Pix',    'Pago'),
 (2, 2, 250.00, 'Cartao', 'Pago'),
 (3, 3, 480.00, 'Pix',    'Pago'),
 (4, 4, 320.00, 'Cartao', 'Pendente');

INSERT IGNORE INTO Avaliacao (id_avaliacao, id_os, id_cliente, id_prestador, comentario, nota, data) VALUES
 (1, 1, 1, 1, 'Serviço rápido e limpo.',     5, '2026-11-03 18:00:00'),
 (2, 2, 1, 2, 'Bom trabalho.',               4, '2026-11-05 19:00:00'),
 (3, 3, 1, 3, 'Atrasou um dia.',             3, '2026-11-08 20:00:00');
