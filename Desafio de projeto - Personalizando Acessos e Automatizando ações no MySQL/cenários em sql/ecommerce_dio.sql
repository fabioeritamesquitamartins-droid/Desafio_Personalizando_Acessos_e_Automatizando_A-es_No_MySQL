USE ecommerce_dio;

SHOW CREATE TABLE produto;
SHOW CREATE TABLE pedido;
SHOW CREATE TABLE item_pedido;
SHOW CREATE TABLE cliente;

SHOW INDEX FROM produto;
SHOW INDEX FROM pedido;
SHOW INDEX FROM item_pedido;

SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, ACTION_TIMING 
FROM information_schema.TRIGGERS 
WHERE TRIGGER_SCHEMA = 'ecommerce_dio';

-- 1. Vê o estoque de um produto antes
SELECT id_produto, nome, estoque FROM produto WHERE id_produto = 1;

-- 2. Pega um pedido existente ou cria um novo
SELECT id_pedido FROM pedido LIMIT 1; 
-- Anota o id_pedido que aparecer

-- 3. Insere item no pedido - isso dispara o trg_item_pedido_insert
INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario, subtotal) 
VALUES (1, 1, 2, 150.00, 300.00); 
-- Troca o id_pedido = 1 pelo que foi anotodo, se precisar

-- 4. Vê o estoque depois - tem que ter diminuído 2 unidades
SELECT id_produto, nome, estoque FROM produto WHERE id_produto = 1;

DESCRIBE produto;

-- 1. Vê estoque ANTES
SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 1;

-- 2. Insere item no pedido - dispara o trg_item_pedido_insert
INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario, subtotal) 
VALUES (1, 1, 2, 150.00, 300.00);

-- 3. Vê estoque DEPOIS - tem que ter diminuído 2
SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 1;

SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 1;
INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES (1, 1, 2, 150.00);
SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 1;

-- 1. Vê qual pedido você pode usar
SELECT id_pedido FROM pedido WHERE id_pedido <> 1 LIMIT 1;

-- 2. Vê estoque ANTES
SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 1;

-- 4. Vê estoque DEPOIS - agora vai mostrar 98
SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 1;

SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 2;

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) 
VALUES (1, 2, 2, 150.00);

SELECT id_produto, nome_produto, estoque FROM produto WHERE id_produto = 2;

UPDATE pedido SET status = 'F' WHERE id_pedido = 1;

SELECT DISTINCT status FROM pedido;

UPDATE pedido SET status = 'ENVIADO' WHERE id_pedido = 1;

CREATE OR REPLACE VIEW vw_produtos_mais_vendidos AS
SELECT 
    p.id_produto,
    p.nome_produto AS Nome_Produto,
    SUM(ip.quantidade) AS Qtd_Total_Vendida,
    SUM(ip.quantidade * ip.preco_unitario) AS Faturamento_Total,
    p.estoque AS Estoque_Atual
FROM produto p
JOIN item_pedido ip ON p.id_produto = ip.id_produto
JOIN pedido pe ON ip.id_pedido = pe.id_pedido
WHERE pe.status = 'ENVIADO'
GROUP BY p.id_produto, p.nome_produto, p.estoque
ORDER BY Qtd_Total_Vendida DESC
LIMIT 5;

SELECT * FROM vw_produtos_mais_vendidos;

CREATE OR REPLACE VIEW vw_clientes_top_faturamento AS
SELECT 
    c.id_cliente,
    c.nome AS Nome_Cliente,
    c.email,
    COUNT(DISTINCT p.id_pedido) AS Qtd_Pedidos,
    ROUND(SUM(ip.quantidade * ip.preco_unitario), 2) AS Valor_Total_Gasto
FROM cliente c
JOIN pedido p ON c.id_cliente = p.id_cliente
JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
WHERE p.status = 'ENVIADO'
GROUP BY c.id_cliente, c.nome, c.email
ORDER BY Valor_Total_Gasto DESC
LIMIT 5;

SELECT * FROM vw_clientes_top_faturamento;

CREATE OR REPLACE VIEW vw_faturamento_mensal AS
SELECT 
    DATE_FORMAT(p.data_pedido, '%Y-%m') AS Mes_Ano,
    COUNT(DISTINCT p.id_pedido) AS Total_Pedidos,
    SUM(ip.quantidade) AS Total_Itens_Vendidos,
    ROUND(SUM(ip.quantidade * ip.preco_unitario), 2) AS Faturamento_Mes
FROM pedido p
JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
WHERE p.status = 'ENVIADO'
GROUP BY DATE_FORMAT(p.data_pedido, '%Y-%m')
ORDER BY Mes_Ano DESC;

SELECT * FROM vw_faturamento_mensal;

-- 1. Mostra o código da sua procedure
SHOW CREATE PROCEDURE sp_gerenciar_produto;

-- 2. Mostra que ela existe
SHOW PROCEDURE STATUS WHERE Db = 'ecommerce_dio';

-- 1. Vê quantos produtos tem antes
SELECT COUNT(*) AS Total_Produtos FROM produto;

-- 2. Chama a procedure pra inserir um novo
CALL sp_gerenciar_produto('INSERIR', NULL, 'Teclado Mecânico RGB', 'Teclado gamer', 299.90, 25, 1);

-- 3. Vê se inseriu mesmo
SELECT COUNT(*) AS Total_Produtos_Depois FROM produto;
SELECT * FROM produto ORDER BY id_produto DESC LIMIT 1;

SHOW CREATE PROCEDURE sp_gerenciar_produto;

-- 1. Conta antes
SELECT COUNT(*) AS Total_Produtos_Antes FROM produto;

-- 2. Chama a procedure - p_opcao = 1 pra INSERIR
CALL sp_gerenciar_produto(1, NULL, 'Teclado Mecânico RGB', 299.90, 25, 1);
-- Remove o 'Teclado gamer' e o último , 1 se der erro de novo

-- 3. Conta depois + mostra o novo produto
SELECT COUNT(*) AS Total_Produtos_Depois FROM produto;
SELECT * FROM produto ORDER BY id_produto DESC LIMIT 1;

CALL sp_gerenciar_produto(1, NULL, 'Teclado Mecânico RGB', 299.90, 25, 1);