-- =====================================================================
-- PayJobs - Trabalho interdisciplinar (Unidade 3) - ARQUIVO 1 DE 2: tabelas
-- Esquema relacional NORMALIZADO (3FN) definido na disciplina de Banco de Dados.
-- MySQL 8.0.16+. Os nomes de tabelas e colunas seguem o documento da disciplina.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS payjobs_bd
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE payjobs_bd;

CREATE TABLE IF NOT EXISTS Usuario (
  id_usuario     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome           VARCHAR(100) NOT NULL,
  email          VARCHAR(120) NOT NULL,
  senha          VARCHAR(255) NOT NULL,
  cpf            CHAR(11)     NOT NULL,
  data_cadastro  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uq_usuario_email (email),
  UNIQUE KEY uq_usuario_cpf (cpf)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Cliente (
  id_cliente  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario  INT UNSIGNED NOT NULL,
  logradouro  VARCHAR(150) NOT NULL,
  bairro      VARCHAR(80)  NOT NULL,
  cidade      VARCHAR(60)  NOT NULL,
  uf          CHAR(2)      NOT NULL,
  cep         CHAR(8)      NOT NULL,
  PRIMARY KEY (id_cliente),
  UNIQUE KEY uq_cliente_usuario (id_usuario),
  KEY idx_cliente_cidade (cidade, uf),
  CONSTRAINT fk_cliente_usuario FOREIGN KEY (id_usuario)
    REFERENCES Usuario (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Prestador (
  id_prestador  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario    INT UNSIGNED NOT NULL,
  biografia     TEXT NULL,
  PRIMARY KEY (id_prestador),
  UNIQUE KEY uq_prestador_usuario (id_usuario),
  CONSTRAINT fk_prestador_usuario FOREIGN KEY (id_usuario)
    REFERENCES Usuario (id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Categoria (
  id_categoria  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome          VARCHAR(50)  NOT NULL,
  descricao     VARCHAR(200) NULL,
  PRIMARY KEY (id_categoria),
  UNIQUE KEY uq_categoria_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Solicitacao (
  id_solicitacao      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cliente          INT UNSIGNED NOT NULL,
  id_categoria        INT UNSIGNED NOT NULL,
  data_hora           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado_solicitacao  VARCHAR(30)  NOT NULL DEFAULT 'Aguardando Orcamento',
  PRIMARY KEY (id_solicitacao),
  KEY idx_solicitacao_cliente (id_cliente, data_hora),
  KEY idx_solicitacao_categoria (id_categoria),
  CONSTRAINT ck_solicitacao_estado CHECK
    (estado_solicitacao IN ('Aguardando Orcamento','Contratada','Cancelada')),
  CONSTRAINT fk_solicitacao_cliente FOREIGN KEY (id_cliente)
    REFERENCES Cliente (id_cliente) ON DELETE RESTRICT,
  CONSTRAINT fk_solicitacao_categoria FOREIGN KEY (id_categoria)
    REFERENCES Categoria (id_categoria) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Proposta (
  id_proposta     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_solicitacao  INT UNSIGNED  NOT NULL,
  id_prestador    INT UNSIGNED  NOT NULL,
  valor_estimado  DECIMAL(10,2) NOT NULL,
  data_e_hora     DATETIME      NOT NULL,
  observacoes     VARCHAR(255)  NULL,
  PRIMARY KEY (id_proposta),
  UNIQUE KEY uq_proposta_prestador (id_solicitacao, id_prestador),
  KEY idx_proposta_prestador (id_prestador),
  CONSTRAINT ck_proposta_valor CHECK (valor_estimado > 0),
  CONSTRAINT fk_proposta_solicitacao FOREIGN KEY (id_solicitacao)
    REFERENCES Solicitacao (id_solicitacao) ON DELETE RESTRICT,
  CONSTRAINT fk_proposta_prestador FOREIGN KEY (id_prestador)
    REFERENCES Prestador (id_prestador) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS OrdemDeServico (
  id_os             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_proposta       INT UNSIGNED NOT NULL,
  inicio_execucao   DATETIME NULL,
  conclusao         DATETIME NULL,
  status            VARCHAR(30) NOT NULL DEFAULT 'Aceita',
  PRIMARY KEY (id_os),
  UNIQUE KEY uq_os_proposta (id_proposta),
  CONSTRAINT ck_os_status CHECK
    (status IN ('Aceita','Em Deslocamento','Em Execucao','Concluida','Cancelada')),
  CONSTRAINT fk_os_proposta FOREIGN KEY (id_proposta)
    REFERENCES Proposta (id_proposta) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Pagamento (
  id_pagamento       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_os              INT UNSIGNED  NOT NULL,
  valor_total        DECIMAL(10,2) NOT NULL,
  forma_pagamento    VARCHAR(20)   NOT NULL,
  status_pagamento   VARCHAR(20)   NOT NULL DEFAULT 'Pendente',
  PRIMARY KEY (id_pagamento),
  UNIQUE KEY uq_pagamento_os (id_os),
  CONSTRAINT ck_pagamento_valor CHECK (valor_total > 0),
  CONSTRAINT ck_pagamento_forma CHECK (forma_pagamento IN ('Pix','Cartao','Dinheiro')),
  CONSTRAINT ck_pagamento_status CHECK (status_pagamento IN ('Pendente','Pago')),
  CONSTRAINT fk_pagamento_os FOREIGN KEY (id_os)
    REFERENCES OrdemDeServico (id_os) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Avaliacao (
  id_avaliacao  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_os         INT UNSIGNED NOT NULL,
  id_cliente    INT UNSIGNED NOT NULL,
  id_prestador  INT UNSIGNED NOT NULL,
  comentario    VARCHAR(500) NULL,
  nota          TINYINT UNSIGNED NOT NULL,
  data          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_avaliacao),
  UNIQUE KEY uq_avaliacao_os (id_os),
  KEY idx_avaliacao_prestador (id_prestador),
  KEY idx_avaliacao_cliente (id_cliente),
  CONSTRAINT ck_avaliacao_nota CHECK (nota BETWEEN 1 AND 5),
  CONSTRAINT fk_avaliacao_os FOREIGN KEY (id_os)
    REFERENCES OrdemDeServico (id_os) ON DELETE RESTRICT,
  CONSTRAINT fk_avaliacao_cliente FOREIGN KEY (id_cliente)
    REFERENCES Cliente (id_cliente) ON DELETE RESTRICT,
  CONSTRAINT fk_avaliacao_prestador FOREIGN KEY (id_prestador)
    REFERENCES Prestador (id_prestador) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
