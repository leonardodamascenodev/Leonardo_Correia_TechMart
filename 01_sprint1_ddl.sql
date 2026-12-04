/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): Leonardo Correia Damasceno
   TURMA: 2º Ano E.M. | DATA: 11/11/2026
   ARQUIVO: 01_sprint1_ddl.sql
   ===================================================================== */

CREATE DATABASE db_techmart;
USE db_techmart;

CREATE TABLE regioes (
    id_regiao INT NOT NULL AUTO_INCREMENT,
    nome_regiao VARCHAR(100) NOT NULL,
    CONSTRAINT pk_regioes PRIMARY KEY (id_regiao),
    CONSTRAINT uq_regioes_nome UNIQUE (nome_regiao)
);

CREATE TABLE departamentos (
    id_departamento INT NOT NULL AUTO_INCREMENT,
    nome_departamento VARCHAR(50) NOT NULL,
    CONSTRAINT pk_departamentos PRIMARY KEY (id_departamento),
    CONSTRAINT uq_departamentos_nome UNIQUE (nome_departamento)
);

CREATE TABLE categorias (
    id_categoria INT NOT NULL AUTO_INCREMENT,
    nome_categoria VARCHAR(50) NOT NULL,
    CONSTRAINT pk_categorias PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categorias_nome UNIQUE (nome_categoria)
);

CREATE TABLE clientes (
    id_cliente INT NOT NULL,
    nome_cliente VARCHAR(150) NOT NULL,
    documento  VARCHAR(18) NOT NULL,
    tipo_cliente CHAR(2) NOT NULL,
    cidade VARCHAR(50) NOT NULL,
    CONSTRAINT pk_clientes PRIMARY KEY (id_cliente),
    CONSTRAINT uq_clientes_documento UNIQUE (documento),
    CONSTRAINT ck_clientes_tipo CHECK (tipo_cliente IN ('PF', 'PJ'))
);

CREATE TABLE filiais (
    id_filial INT NOT NULL,
    nome_filial VARCHAR(100) NOT NULL,
    cidade VARCHAR(50) NOT NULL,
    id_regiao INT NOT NULL,
    CONSTRAINT pk_filiais PRIMARY KEY (id_filial)
);

CREATE TABLE colaboradores (
    id_colaborador INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    cargo VARCHAR(50) NOT NULL,
    salario DECIMAL(10,2) NOT NULL,
    id_filial INT NOT NULL,
    id_departamento INT NULL,
    id_supervisor INT NULL,
    CONSTRAINT pk_colaboradores PRIMARY KEY (id_colaborador),
    CONSTRAINT uq_colaboradores_email UNIQUE (email),
    CONSTRAINT ck_colaboradores_salario CHECK (salario > 0),
    CONSTRAINT ck_colaboradores_supervisor CHECK (id_supervisor <> id_colaborador),
    CONSTRAINT fk_colaboradores_filiais FOREIGN KEY (id_filial)
        REFERENCES filiais (id_filial),
    CONSTRAINT fk_colaboradores_departamentos FOREIGN KEY (id_departamento)
        REFERENCES departamentos (id_departamento),
    CONSTRAINT fk_colaboradores_supervisor    FOREIGN KEY (id_supervisor)
        REFERENCES colaboradores (id_colaborador)
);

CREATE TABLE produtos (
    id_produto INT NOT NULL,
    nome_produto VARCHAR(100) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,
    CONSTRAINT pk_produtos PRIMARY KEY (id_produto),
    CONSTRAINT uq_produtos_nome UNIQUE (nome_produto),
    CONSTRAINT ck_produtos_preco CHECK (preco_unitario > 0),
    CONSTRAINT ck_produtos_estoque CHECK (estoque >= 0),
    CONSTRAINT fk_produtos_categorias FOREIGN KEY (id_categoria)
        REFERENCES categorias (id_categoria)
);

-- 5 Operação de Vendas (pedidos)
CREATE TABLE pedidos (
    id_pedido INT NOT NULL,
    data_pedido DATE NOT NULL,
    id_filial INT NOT NULL,
    id_colaborador INT NOT NULL,
    id_cliente INT NULL,
    valor_total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_pedidos PRIMARY KEY (id_pedido),
    CONSTRAINT ck_pedidos_valor CHECK (valor_total >= 0),
    CONSTRAINT fk_pedidos_filiais FOREIGN KEY (id_filial)
        REFERENCES filiais (id_filial),
    CONSTRAINT fk_pedidos_colaboradores FOREIGN KEY (id_colaborador)
        REFERENCES colaboradores (id_colaborador),
    CONSTRAINT fk_pedidos_clientes FOREIGN KEY (id_cliente)
        REFERENCES clientes (id_cliente)
);


-- 5 Operação de Vendas (itens_pedido)
CREATE TABLE itens_pedido (
    id_item INT NOT NULL AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario_venda DECIMAL(10,2) NOT NULL,
    CONSTRAINT pk_itens_pedido PRIMARY KEY (id_item),
    CONSTRAINT uq_itens_pedido_pedido_produto UNIQUE (id_pedido, id_produto),
    CONSTRAINT ck_itens_pedido_quantidade CHECK (quantidade > 0),
    CONSTRAINT ck_itens_pedido_preco CHECK (preco_unitario_venda > 0),
    CONSTRAINT fk_itens_pedido_pedidos FOREIGN KEY (id_pedido)
        REFERENCES pedidos (id_pedido),
    CONSTRAINT fk_itens_pedido_produtos FOREIGN KEY (id_produto)
        REFERENCES produtos (id_produto)
);

-- 6 Rastreabilidade do Sistema
CREATE TABLE log_auditoria_operacoes (
    id_log INT NOT NULL AUTO_INCREMENT,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_operacao VARCHAR(30) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    usuario_bd VARCHAR(100) NOT NULL,
    CONSTRAINT pk_log_auditoria_operacoes PRIMARY KEY (id_log)
);