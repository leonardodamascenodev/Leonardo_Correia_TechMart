/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): Leonardo Correia Damasceno
   TURMA: 2º Ano E.M. | DATA: 25/11/2026
   ARQUIVO: 02_sprint2_dml.sql
   ===================================================================== */

USE db_techmart;

INSERT INTO regioes (id_regiao, nome_regiao) VALUES 
    (1, 'Sudeste'),
    (2, 'Sul'),
    (3, 'Nordeste');

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
    (10, 'TechMart SP Paulista', 'São Paulo', 1),
    (20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
    (30, 'TechMart PR Curitiba', 'Curitiba', 2),
    (40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO departamentos (id_departamento, nome_departamento) VALUES 
    (1, 'TI & Inovação'),
    (2, 'Comercial & Vendas'),
    (3, 'Recursos Humanos'),
    (4, 'Logística & Suprimentos');

INSERT INTO colaboradores (id_colaborador, nome, email, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES
    (1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
    (2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
    (3, 'Mariana Souza', 'mariana@techmart.com', "Analista de Sistemas", 5800.00, 10, 1, 1),
    (4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
    (5, 'Camila Rocha', 'camila@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
    (6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 3, 5),
    (7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
    (8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);

INSERT INTO clientes (id_cliente, nome_cliente, documento, tipo_cliente, cidade) VALUES
    (101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
    (102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
    (103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
    (104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
    (105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
    (106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

INSERT INTO categorias (id_categoria, nome_categoria) VALUES
    (1, 'Hardware & Notebooks'),
    (2, 'Periféricos & Acessórios'),
    (3, 'Redes & Servidores'),
    (4, 'Mobiliário Corporativo');

INSERT INTO produtos (id_produto, nome_produto, preco_unitario, estoque, id_categoria) VALUES
    (1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
    (1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
    (1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
    (1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
    (1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
    (1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

INSERT INTO pedidos (id_pedido, data_pedido, id_filial, id_colaborador, id_cliente, valor_total) VALUES 
    (5001, '2026-10-01', 10, 4, 101, 13000.00),
    (5002, '2026-10-03', 10, 4, 102, 600.00),
    (5003, '2026-10-05', 20, 6, 103, 3000.00),
    (5004, '2026-10-10', 30, 7, 104, 1600.00),
    (5005, '2026-10-12', 10, 4, 101, 1500.00),
    (5006, '2026-10-15', 20, 6, NULL, 400.00);


INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario_venda) VALUES
    (5001, 1001, 2, 6000.00),
    (5001, 1002, 2, 500.00),
    (5002, 1003, 1, 200.00),
    (5002, 1004, 1, 400.00),
    (5003, 1005, 2, 1500.00),
    (5004, 1006, 2, 800.00),
    (5005, 1002, 3, 500.00),
    (5006, 1003, 2, 200.00);

-- 1 Desempenho das Lojas
SELECT 
    f.nome_filial,
    COUNT(p.id_pedido) AS total_pedidos,
    COALESCE(SUM(p.valor_total), 0.00) AS faturamento_total,
    COALESCE(AVG(p.valor_total), 0.00) AS ticket_medio
FROM filiais f
LEFT JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY faturamento_total DESC;

-- 2 Capital parado em estoque 
SELECT 
    c.nome_categoria,
    COUNT(pr.id_produto) AS qtd_produtos_diferentes,
    SUM(pr.preco_unitario * pr.estoque) AS valor_total_estoque
FROM categorias c
INNER JOIN produtos pr ON c.id_categoria = pr.id_categoria
GROUP BY c.id_categoria, c.nome_categoria
HAVING SUM(pr.preco_unitario * pr.estoque) > 25000.00;

-- 3 Auditoria de vendas identificadas
SELECT 
    p.id_pedido AS numero_pedido,
    p.data_pedido,
    cl.nome_cliente,
    cl.tipo_cliente,
    f.nome_filial,
    co.nome AS nome_vendedor,
    p.valor_total
FROM pedidos p
INNER JOIN clientes cl ON p.id_cliente = cl.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores co ON p.id_colaborador = co.id_colaborador;

-- 4 Custo de pessoal por área
SELECT 
    d.nome_departamento,
    COUNT(co.id_colaborador) AS qtd_funcionarios,
    COALESCE(SUM(co.salario), 0.00) AS custo_folha_salarial
FROM departamentos d
LEFT JOIN colaboradores co ON d.id_departamento = co.id_departamento
GROUP BY d.id_departamento, d.nome_departamento;

-- 5 Revisão do catalogo de categorias
SELECT 
    c.nome_categoria,
    pr.nome_produto,
    pr.preco_unitario
FROM produtos pr
RIGHT JOIN categorias c ON pr.id_categoria = c.id_categoria;


-- 6 Mapa de liderança
SELECT 
    sub.nome AS colaborador,
    sub.cargo AS cargo_colaborador,
    sub.salario,
    sup.nome AS supervisor,
    sup.cargo AS cargo_supervisor
FROM colaboradores sub
LEFT JOIN colaboradores sup ON sub.id_supervisor = sup.id_colaborador;


-- 7 Salários acima do padrão da empresa
SELECT 
    co.nome,
    co.cargo,
    co.salario,
    f.nome_filial
FROM colaboradores co
INNER JOIN filiais f ON co.id_filial = f.id_filial
WHERE co.salario > (SELECT AVG(salario) FROM colaboradores);

-- 8 Campanha de marketing
-- Relatorio 8a
SELECT 
    cl.id_cliente,
    cl.nome_cliente,
    cl.cidade
FROM clientes cl
WHERE EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = cl.id_cliente
);

-- Relatorio 8b
SELECT 
    cl.id_cliente,
    cl.nome_cliente,
    cl.cidade
FROM clientes cl
WHERE NOT EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = cl.id_cliente
);

-- 9 Mapeamento geográfico unificado
SELECT 
    nome_cliente AS nome,
    cidade,
    'Cliente' AS tipo_registro
FROM clientes

UNION ALL

SELECT 
    nome_filial AS nome,
    cidade,
    'Filial' AS tipo_registro
FROM filiais;

-- 10 Premiação de vendedores destaque
WITH VendasPorVendedor AS (
    SELECT 
        co.id_colaborador,
        co.nome,
        SUM(p.valor_total) AS total_vendido
    FROM colaboradores co
    INNER JOIN pedidos p ON co.id_colaborador = p.id_colaborador
    GROUP BY co.id_colaborador, co.nome
)
SELECT 
    id_colaborador,
    nome,
    total_vendido
FROM VendasPorVendedor
WHERE total_vendido > (SELECT AVG(total_vendido) FROM VendasPorVendedor);

