DROP DATABASE IF EXISTS logistica_detalhada;
CREATE DATABASE logistica_detalhada CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE logistica_detalhada;

-- ETAPA 1: CRIAÇÃO DAS TABELAS (DDL)

CREATE TABLE Pessoa (
    cpf CHAR(11) NOT NULL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL
);

CREATE TABLE N_Celular (
    id_celular INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    numero_celular VARCHAR(30) UNIQUE
);

CREATE TABLE Endereco (
    id_endereco INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    logradouro VARCHAR(255),
    cep VARCHAR(10)
);

CREATE TABLE Transportadora (
    id_transportadora INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome_transportadora VARCHAR(150) NOT NULL,
    contato_trans VARCHAR(100)
);

CREATE TABLE Produtos (
    id_produto INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    qtd_disponivel INT DEFAULT 0,
    valor_unitario DECIMAL(10,2) NOT NULL
);

CREATE TABLE ID_Item (
    id_item INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    codigo_rastreio VARCHAR(100) UNIQUE
);

CREATE TABLE Polo (
    id_polo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_endereco INT UNSIGNED NOT NULL,
    nome_polo VARCHAR(150),
    FOREIGN KEY (id_endereco) REFERENCES Endereco(id_endereco) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Cliente (
    id_cliente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cpf CHAR(11) NOT NULL UNIQUE,
    id_celular INT UNSIGNED NULL,
    id_endereco INT UNSIGNED NULL,
    FOREIGN KEY (cpf) REFERENCES Pessoa(cpf) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_celular) REFERENCES N_Celular(id_celular) ON UPDATE CASCADE ON DELETE SET NULL,
    FOREIGN KEY (id_endereco) REFERENCES Endereco(id_endereco) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE Entrega_Pedido (
    id_entrega INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    id_polo INT UNSIGNED NOT NULL,
    id_transportadora INT UNSIGNED NOT NULL,
    data_hora_pedido DATETIME NOT NULL,
    data_estimada DATETIME,
    data_real_entrega DATETIME NULL,
    meio_transporte VARCHAR(50),
    qtd_produtos INT UNSIGNED,
    status_geral ENUM('processando', 'em_transito', 'entregue', 'cancelado') DEFAULT 'processando',
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (id_polo) REFERENCES Polo(id_polo) ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (id_transportadora) REFERENCES Transportadora(id_transportadora) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Pedido_Item_Produto (
    id_pedido_item INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_entrega INT UNSIGNED NOT NULL,
    id_produto INT UNSIGNED NOT NULL,
    quantidade INT UNSIGNED NOT NULL DEFAULT 1,
    valor_unitario_venda DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_entrega) REFERENCES Entrega_Pedido(id_entrega) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Item_Entrega (
    id_item_entrega INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_entrega INT UNSIGNED NOT NULL,
    id_item INT UNSIGNED NOT NULL UNIQUE,
    status_item ENUM('aguardando', 'em_transito', 'entregue', 'falha') DEFAULT 'aguardando',
    FOREIGN KEY (id_entrega) REFERENCES Entrega_Pedido(id_entrega) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (id_item) REFERENCES ID_Item(id_item) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ETAPA 2: INSERÇÃO DE DADOS INICIAIS (DML)

INSERT INTO Pessoa (cpf, nome) VALUES ('11122233344', 'Brendon Russell Mendes'), ('55566677788', 'Carlos Eduardo Carvalho');
INSERT INTO N_Celular (numero_celular) VALUES ('(61)99999-1111'), ('(61)98888-2222');
INSERT INTO Endereco (logradouro, cep) VALUES ('Quadra 1, Lote 2, Valparaíso de Goiás', '72870-000'), ('Quadra 10, Lote 5, Brasília', '71000-000');
INSERT INTO Transportadora (nome_transportadora, contato_trans) VALUES ('Loggi', 'contato@loggi.com');
INSERT INTO Produtos (nome, qtd_disponivel, valor_unitario) VALUES ('Teclado Gamer', 50, 299.90), ('Mousepad Grande', 100, 79.90);
INSERT INTO Polo (id_endereco, nome_polo) VALUES (2, 'Polo Brasília');
INSERT INTO Cliente (cpf, id_celular, id_endereco) VALUES ('11122233344', 1, 1), ('55566677788', 2, 2);

INSERT INTO Entrega_Pedido (id_cliente, id_polo, id_transportadora, data_hora_pedido, data_estimada, meio_transporte, qtd_produtos, status_geral)
VALUES (1, 1, 1, '2025-10-01 17:00:00', '2025-10-04 18:00:00', 'terrestre', 2, 'em_transito');

INSERT INTO Pedido_Item_Produto (id_entrega, id_produto, quantidade, valor_unitario_venda) VALUES
(1, 1, 1, 299.90),
(1, 2, 1, 79.90);

INSERT INTO ID_Item (codigo_rastreio) VALUES ('BR2025XYZTECLADO'), ('BR2025XYZMOUSEPAD');
INSERT INTO Item_Entrega (id_entrega, id_item, status_item) VALUES (1, 1, 'em_transito'), (1, 2, 'aguardando');


-- ETAPA 3: MANIPULAÇÃO E VERIFICAÇÃO DE DADOS


INSERT INTO Entrega_Pedido (id_cliente, id_polo, id_transportadora, data_hora_pedido, data_estimada, meio_transporte, qtd_produtos, status_geral)
VALUES (2, 1, 1, NOW(), '2025-10-06 18:00:00', 'terrestre', 1, 'processando');

INSERT INTO Pedido_Item_Produto (id_entrega, id_produto, quantidade, valor_unitario_venda) VALUES (2, 2, 1, 79.90);

SELECT * FROM Entrega_Pedido;

UPDATE Entrega_Pedido SET status_geral = 'em_transito' WHERE id_entrega = 2;

SELECT * FROM Entrega_Pedido;

UPDATE Entrega_Pedido SET status_geral = 'entregue', data_real_entrega = NOW() WHERE id_entrega = 2;

SELECT * FROM Entrega_Pedido;

SELECT
    Entrega_Pedido.id_entrega,
    Entrega_Pedido.data_hora_pedido,
    Entrega_Pedido.status_geral,
    Pessoa.nome AS nome_cliente,
    Endereco.logradouro AS endereco_entrega,
    N_Celular.numero_celular,
    Produtos.nome AS nome_produto,
    Pedido_Item_Produto.quantidade,
    Pedido_Item_Produto.valor_unitario_venda
FROM 
    Entrega_Pedido
JOIN Cliente ON Entrega_Pedido.id_cliente = Cliente.id_cliente
JOIN Pessoa ON Cliente.cpf = Pessoa.cpf
JOIN Endereco ON Cliente.id_endereco = Endereco.id_endereco
JOIN N_Celular ON Cliente.id_celular = N_Celular.id_celular
JOIN Pedido_Item_Produto ON Entrega_Pedido.id_entrega = Pedido_Item_Produto.id_entrega
JOIN Produtos ON Pedido_Item_Produto.id_produto = Produtos.id_produto
WHERE 
    Entrega_Pedido.id_entrega = 1;
    
    SELECT
    Item_Entrega.id_item_entrega,
    Item_Entrega.id_entrega,
    Produtos.nome AS produto,
    ID_Item.codigo_rastreio,
    Item_Entrega.status_item
FROM
    Item_Entrega
JOIN
    ID_Item ON Item_Entrega.id_item = ID_Item.id_item
JOIN
    Produtos ON ID_Item.id_item = Produtos.id_produto
WHERE
    Item_Entrega.id_entrega = 1; 
UPDATE Entrega_Pedido
SET 
    status_geral = 'entregue'
WHERE 
    id_entrega = 1;

-- Comando para VERIFICAR a atualização
SELECT 
    id_entrega, 
    data_hora_pedido, 
    status_geral 
FROM 
    Entrega_Pedido 
WHERE 
    id_entrega = 1;

