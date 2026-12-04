-- ConectaDoa (Marília/SP) · Projeto Integrador Extensionista II · MVP Local
-- Schema relacional completo para gestão de usuários, doações, campanhas, estoque, famílias e entregas.
-- Conformidade LGPD: armazena apenas dados pessoais estritamente necessários à operação da ONG
-- (sem CPF e sem endereço completo desnecessário).

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS conectadoa;
CREATE DATABASE conectadoa
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE conectadoa;

-- ============================================================================
-- 0. USUARIO
-- Contas de acesso ao sistema (autenticação via JWT e senha armazenada como hash bcrypt).
-- ============================================================================
CREATE TABLE usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  senha_hash CHAR(60) NOT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 1. DOADOR
-- Pessoas físicas ou jurídicas que realizam doações à ConectaDoa.
-- ============================================================================
CREATE TABLE doador (
  id_doador INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  email VARCHAR(100) UNIQUE,
  telefone VARCHAR(20),
  tipo_doador ENUM('pessoa_fisica', 'pessoa_juridica') NOT NULL DEFAULT 'pessoa_fisica',
  data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 2. VOLUNTARIO
-- Voluntários ativos e coordenadores responsáveis por campanhas, estoque e entregas.
-- ============================================================================
CREATE TABLE voluntario (
  id_voluntario INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  telefone VARCHAR(20) NOT NULL,
  papel ENUM('voluntario', 'coordenador') NOT NULL DEFAULT 'voluntario',
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 3. CATEGORIA
-- Classificação dos itens arrecadados (ex.: Alimentos, Roupas, Higiene, Essenciais).
-- ============================================================================
CREATE TABLE categoria (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE,
  descricao VARCHAR(255)
);

-- ============================================================================
-- 4. FAMILIA
-- Famílias beneficiadas em situação de vulnerabilidade social (LGPD: somente dados necessários).
-- ============================================================================
CREATE TABLE familia (
  id_familia INT AUTO_INCREMENT PRIMARY KEY,
  nome_responsavel VARCHAR(150) NOT NULL,
  telefone VARCHAR(20),
  bairro VARCHAR(100) NOT NULL,
  cidade VARCHAR(100) NOT NULL DEFAULT 'Marília/SP',
  qtd_membros INT NOT NULL CHECK (qtd_membros > 0),
  situacao ENUM('ativa', 'atendida', 'inativa') NOT NULL DEFAULT 'ativa',
  data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 5. CAMPANHA
-- Campanhas de arrecadação administradas pelos coordenadores da ONG.
-- ============================================================================
CREATE TABLE campanha (
  id_campanha INT AUTO_INCREMENT PRIMARY KEY,
  id_coordenador INT NOT NULL,
  titulo VARCHAR(150) NOT NULL,
  descricao TEXT,
  data_inicio DATE NOT NULL,
  data_fim DATE,
  meta_itens INT CHECK (meta_itens IS NULL OR meta_itens > 0),
  status ENUM('planejada', 'ativa', 'encerrada') NOT NULL DEFAULT 'ativa',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_campanha_coordenador
    FOREIGN KEY (id_coordenador) REFERENCES voluntario (id_voluntario)
    ON DELETE RESTRICT,
  CONSTRAINT chk_campanha_datas
    CHECK (data_fim IS NULL OR data_fim >= data_inicio)
);

-- ============================================================================
-- 6. ITEM
-- Catálogo e controle de estoque dos itens recebidos e distribuídos.
-- ============================================================================
CREATE TABLE item (
  id_item INT AUTO_INCREMENT PRIMARY KEY,
  id_categoria INT NOT NULL,
  nome VARCHAR(120) NOT NULL,
  unidade_medida VARCHAR(20) NOT NULL DEFAULT 'un',
  quantidade_estoque INT NOT NULL DEFAULT 0 CHECK (quantidade_estoque >= 0),
  estoque_minimo INT NOT NULL DEFAULT 5 CHECK (estoque_minimo >= 0),
  valor_estimado DECIMAL(10, 2) CHECK (valor_estimado IS NULL OR valor_estimado >= 0),
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT uq_item_categoria_nome UNIQUE (id_categoria, nome),
  CONSTRAINT fk_item_categoria
    FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria)
    ON DELETE RESTRICT
);

-- ============================================================================
-- 7. DOACAO
-- Registro de entrada de doações recebidas pela ONG.
-- ============================================================================
CREATE TABLE doacao (
  id_doacao INT AUTO_INCREMENT PRIMARY KEY,
  id_doador INT NOT NULL,
  id_campanha INT,
  id_voluntario INT,
  data_doacao DATE NOT NULL,
  status ENUM('recebida', 'triagem', 'armazenada', 'cancelada') NOT NULL DEFAULT 'recebida',
  observacoes VARCHAR(255),
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_doacao_doador
    FOREIGN KEY (id_doador) REFERENCES doador (id_doador)
    ON DELETE RESTRICT,
  CONSTRAINT fk_doacao_campanha
    FOREIGN KEY (id_campanha) REFERENCES campanha (id_campanha)
    ON DELETE SET NULL,
  CONSTRAINT fk_doacao_voluntario
    FOREIGN KEY (id_voluntario) REFERENCES voluntario (id_voluntario)
    ON DELETE SET NULL
);

-- ============================================================================
-- 8. DOACAO_ITEM (Tabela associativa N:N entre DOACAO e ITEM)
-- Excluir uma doação remove automaticamente seus itens vinculados (ON DELETE CASCADE).
-- ============================================================================
CREATE TABLE doacao_item (
  id_doacao INT NOT NULL,
  id_item INT NOT NULL,
  quantidade INT NOT NULL CHECK (quantidade > 0),
  data_validade DATE,
  observacoes VARCHAR(255),
  PRIMARY KEY (id_doacao, id_item),
  CONSTRAINT fk_doacao_item_doacao
    FOREIGN KEY (id_doacao) REFERENCES doacao (id_doacao)
    ON DELETE CASCADE,
  CONSTRAINT fk_doacao_item_item
    FOREIGN KEY (id_item) REFERENCES item (id_item)
    ON DELETE RESTRICT
);

-- ============================================================================
-- 9. ENTREGA
-- Registro de organização e saída de doações distribuídas às famílias atendidas.
-- ============================================================================
CREATE TABLE entrega (
  id_entrega INT AUTO_INCREMENT PRIMARY KEY,
  id_familia INT NOT NULL,
  id_voluntario INT,
  data_entrega DATE NOT NULL,
  status ENUM('agendada', 'entregue', 'cancelada') NOT NULL DEFAULT 'agendada',
  observacoes VARCHAR(255),
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_entrega_familia
    FOREIGN KEY (id_familia) REFERENCES familia (id_familia)
    ON DELETE RESTRICT,
  CONSTRAINT fk_entrega_voluntario
    FOREIGN KEY (id_voluntario) REFERENCES voluntario (id_voluntario)
    ON DELETE SET NULL
);

-- ============================================================================
-- 10. ENTREGA_ITEM (Tabela associativa N:N entre ENTREGA e ITEM)
-- Excluir uma entrega remove automaticamente seus itens vinculados (ON DELETE CASCADE).
-- ============================================================================
CREATE TABLE entrega_item (
  id_entrega INT NOT NULL,
  id_item INT NOT NULL,
  quantidade INT NOT NULL CHECK (quantidade > 0),
  PRIMARY KEY (id_entrega, id_item),
  CONSTRAINT fk_entrega_item_entrega
    FOREIGN KEY (id_entrega) REFERENCES entrega (id_entrega)
    ON DELETE CASCADE,
  CONSTRAINT fk_entrega_item_item
    FOREIGN KEY (id_item) REFERENCES item (id_item)
    ON DELETE RESTRICT
);
