-- ConectaDoa (Marília/SP) · seed.sql
-- Dados de exemplo para desenvolvimento e demonstração do MVP.
-- Execute sempre depois do database/schema.sql.

SET NAMES utf8mb4;
USE conectadoa;

-- Usuário de demonstração
-- E-mail: voluntario@exemplo.com   Senha: conectadoa123
-- O banco guarda apenas o hash bcrypt da senha, nunca a senha em texto puro.
INSERT INTO usuario (nome, email, senha_hash) VALUES
  ('Voluntário Demo', 'voluntario@exemplo.com',
   '$2b$10$gwz8X12zwrcAoLG.L6MwNeJZ0levIEyMj8LpnGWUyHLGvf4BWF5ay');

-- Categorias de itens
INSERT INTO categoria (nome, descricao) VALUES
  ('Alimentos', 'Alimentos não perecíveis e cestas básicas'),
  ('Higiene', 'Produtos de higiene pessoal e limpeza'),
  ('Roupas', 'Peças de vestuário e agasalhos'),
  ('Essenciais', 'Itens essenciais de apoio às famílias');

-- Catálogo de itens
INSERT INTO item (id_categoria, nome, unidade_medida, quantidade_estoque, estoque_minimo, valor_estimado) VALUES
  (1, 'Arroz 5 kg', 'pacote', 22, 10, 28.90),
  (1, 'Feijão 1 kg', 'pacote', 20, 10, 8.50),
  (1, 'Óleo de soja 900 ml', 'garrafa', 12, 8, 7.20),
  (2, 'Sabonete', 'unidade', 10, 15, 3.50),
  (2, 'Creme dental', 'unidade', 15, 10, 5.90),
  (3, 'Agasalho', 'peça', 8, 5, 45.00),
  (4, 'Cobertor', 'peça', 6, 5, 55.00);

-- Doadores de exemplo
INSERT INTO doador (nome, email, telefone, tipo_doador) VALUES
  ('Ana Souza', 'ana.souza@exemplo.com', '(14) 99999-0001', 'pessoa_fisica'),
  ('Bruno Lima', 'bruno.lima@exemplo.com', NULL, 'pessoa_fisica'),
  ('Mercado Bom Preço', 'contato@bompreco.exemplo.com', '(14) 3333-0000', 'pessoa_juridica'),
  ('Carla Mendes', NULL, '(14) 98888-0002', 'pessoa_fisica');

-- Voluntários e coordenadores
INSERT INTO voluntario (nome, email, telefone, papel) VALUES
  ('Mariana Alves', 'mariana.coord@exemplo.com', '(14) 99811-1001', 'coordenador'),
  ('João Pereira', 'joao.voluntario@exemplo.com', '(14) 99811-1002', 'voluntario');

-- Campanha de arrecadação
INSERT INTO campanha (id_coordenador, titulo, descricao, data_inicio, data_fim, meta_itens, status) VALUES
  (1, 'Campanha Solidária de Alimentos', 'Arrecadação mensal para famílias atendidas em Marília/SP', '2026-10-01', '2026-12-31', 500, 'ativa');

-- Famílias atendidas (LGPD: apenas dados estritamente necessários)
INSERT INTO familia (nome_responsavel, telefone, bairro, cidade, qtd_membros, situacao) VALUES
  ('Maria das Graças', '(14) 99700-2001', 'Jardim Marília', 'Marília/SP', 4, 'ativa'),
  ('José Carlos Silva', '(14) 99700-2002', 'Nova Marília', 'Marília/SP', 3, 'ativa');

-- Doações iniciais
INSERT INTO doacao (id_doador, id_campanha, id_voluntario, data_doacao, status, observacoes) VALUES
  (1, NULL, 2, '2026-10-01', 'armazenada', 'Entregue na sede'),
  (3, 1, 1, '2026-10-10', 'armazenada', 'Campanha do mês');

-- Itens de cada doação
INSERT INTO doacao_item (id_doacao, id_item, quantidade) VALUES
  (1, 1, 2),
  (1, 4, 10),
  (2, 1, 20),
  (2, 2, 20),
  (2, 3, 12);

-- Entrega de exemplo
INSERT INTO entrega (id_familia, id_voluntario, data_entrega, status, observacoes) VALUES
  (1, 2, '2026-10-15', 'entregue', 'Cesta mensal entregue na sede');

INSERT INTO entrega_item (id_entrega, id_item, quantidade) VALUES
  (1, 1, 2),
  (1, 2, 2),
  (1, 4, 4);
