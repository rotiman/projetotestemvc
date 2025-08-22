-- Tabela de Clientes
CREATE TABLE IF NOT EXISTS cliente (
    codigo INTEGER PRIMARY KEY AUTOINCREMENT,
    nome VARCHAR(100) NOT NULL,
    cidade VARCHAR(50) NOT NULL,
    uf CHAR(2) NOT NULL,
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_alteracao DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Índices para melhorar performance
CREATE INDEX IF NOT EXISTS idx_cliente_nome ON cliente(nome);
CREATE INDEX IF NOT EXISTS idx_cliente_cidade ON cliente(cidade);
CREATE INDEX IF NOT EXISTS idx_cliente_uf ON cliente(uf);

-- Trigger para atualizar data_alteracao automaticamente
CREATE TRIGGER IF NOT EXISTS trg_cliente_update_data_alteracao
    AFTER UPDATE ON cliente
    FOR EACH ROW
BEGIN
    UPDATE cliente SET data_alteracao = CURRENT_TIMESTAMP WHERE codigo = NEW.codigo;
END;

-- Tabela de Produtos
CREATE TABLE IF NOT EXISTS produtos (
    codigo INTEGER PRIMARY KEY AUTOINCREMENT,
    descricao VARCHAR(200) NOT NULL,
    preco_venda DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_alteracao DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Índices para melhorar performance
CREATE INDEX IF NOT EXISTS idx_produtos_descricao ON produtos(descricao);

-- Trigger para atualizar data_alteracao automaticamente
CREATE TRIGGER IF NOT EXISTS trg_produtos_update_data_alteracao
    AFTER UPDATE ON produtos
    FOR EACH ROW
BEGIN
    UPDATE produtos SET data_alteracao = CURRENT_TIMESTAMP WHERE codigo = NEW.codigo;
END;

-- Inserção de dados de exemplo (opcional)
INSERT OR IGNORE INTO cliente (codigo, nome, cidade, uf) VALUES
(1, 'João Silva', 'São Paulo', 'SP'),
(2, 'Maria Santos', 'Rio de Janeiro', 'RJ'),
(3, 'Pedro Oliveira', 'Belo Horizonte', 'MG'),
(4, 'Ana Costa', 'Porto Alegre', 'RS'),
(5, 'Carlos Ferreira', 'Salvador', 'BA');

-- Tabela de Pedidos
CREATE TABLE IF NOT EXISTS pedido (
    numero_pedido INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_cliente INTEGER NOT NULL,
    data_pedido DATE DEFAULT CURRENT_DATE,
    total_pedido REAL DEFAULT 0,
    FOREIGN KEY(codigo_cliente) REFERENCES cliente(codigo)
);

-- Tabela de Itens do Pedido
CREATE TABLE IF NOT EXISTS item_pedido (
    id_item INTEGER PRIMARY KEY AUTOINCREMENT,
    numero_pedido INTEGER NOT NULL,
    codigo_produto INTEGER NOT NULL,
    quantidade INTEGER NOT NULL CHECK(quantidade > 0),
    valor_unitario REAL NOT NULL CHECK(valor_unitario >= 0),
    total_item REAL GENERATED ALWAYS AS (quantidade * valor_unitario) VIRTUAL,
    FOREIGN KEY(codigo_produto) REFERENCES produtos(codigo),
    FOREIGN KEY(numero_pedido) REFERENCES pedido(numero_pedido)
);

-- Índices para melhorar performance
CREATE INDEX IF NOT EXISTS idx_pedido_cliente ON pedido(codigo_cliente);
CREATE INDEX IF NOT EXISTS idx_pedido_data ON pedido(data_pedido);
CREATE INDEX IF NOT EXISTS idx_item_pedido_numero ON item_pedido(numero_pedido);
CREATE INDEX IF NOT EXISTS idx_item_pedido_produto ON item_pedido(codigo_produto);

-- Inserção de produtos de exemplo (opcional)
INSERT OR IGNORE INTO produtos (codigo, descricao, preco_venda) VALUES
(1, 'Produto A', 10.50),
(2, 'Produto B', 25.00),
(3, 'Produto C', 15.75),
(4, 'Produto D', 30.00),
(5, 'Produto E', 8.90);

-- Inserção de pedidos de exemplo (opcional)
INSERT OR IGNORE INTO pedido (numero_pedido, codigo_cliente, data_pedido, total_pedido) VALUES
(1, 1, '2024-01-15', 36.00),
(2, 2, '2024-01-16', 50.00),
(3, 3, '2024-01-17', 25.75);

-- Inserção de itens de pedido de exemplo (opcional)
INSERT OR IGNORE INTO item_pedido (numero_pedido, codigo_produto, quantidade, valor_unitario) VALUES
(1, 1, 2, 10.50),
(1, 3, 1, 15.00),
(2, 2, 2, 25.00),
(3, 3, 1, 15.75),
(3, 1, 1, 10.00);
