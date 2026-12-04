/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): Leonardo Correia Damasceno
   TURMA: 2º Ano E.M. | DATA: 04/12/2026
   ARQUIVO: 03_sprint3_automacao_seguranca.sql
   ===================================================================== */

USE db_techmart;

/* =====================================================================
   PARTE 3.1: AUTOMAÇÃO DE PROCESSOS COMERCIAIS
   ===================================================================== */

DELIMITER //

-- 1. Campanha Promocional Automatizada
CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO: O percentual de desconto deve ser maior que 0% e no maximo 50%.';
    ELSE
        UPDATE produtos
        SET preco_unitario = ROUND(preco_unitario * (1 - (p_percentual_desconto / 100)), 2)
        WHERE id_categoria = p_id_categoria;

        INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
        VALUES (
            'DESCONTO_CATEGORIA',
            CONCAT('Desconto de ', p_percentual_desconto, '% na categoria ID ', p_id_categoria, '. Produtos remarcados: ', ROW_COUNT()),
            CURRENT_USER()
        );
    END IF;
END //

-- 2. Classificador Automático de Clientes
CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(12,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    IF v_total_gasto > 10000.00 THEN
        RETURN 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        RETURN 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'PROSPECT (SEM COMPRAS)';
    END IF;
END //

/* =====================================================================
   PARTE 3.2: BLINDAGEM REATIVA DE ESTOQUE E FATURAMENTO
   ===================================================================== */

-- Trigger 1: Barreira Contra Furo de Estoque e Preço Padrão (BEFORE INSERT)
CREATE TRIGGER trg_bl_validar_estoque_produto
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    IF NEW.quantidade > (SELECT estoque FROM produtos WHERE id_produto = NEW.id_produto) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO DE PEDIDO: O pedido não pode ser concluído pois não há estoque suficiente';
    END IF;

    IF NEW.preco_unitario_venda IS NULL OR NEW.preco_unitario_venda <= 0 THEN
        SET NEW.preco_unitario_venda = (SELECT preco_unitario FROM produtos WHERE id_produto = NEW.id_produto);
    END IF;
END //

-- Trigger 2: Baixa de Prateleira, Atualização do Pedido e Auditoria (AFTER INSERT)
CREATE TRIGGER trg_bl_baixar_estoque_faturamento
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = valor_total + (NEW.quantidade * NEW.preco_unitario_venda)
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
    VALUES (
        'BAIXA_ESTOQUE_VENDA',
        CONCAT('Pedido #', NEW.id_pedido, ': baixa de ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto, ' (Subtotal: R$ ', (NEW.quantidade * NEW.preco_unitario_venda), ')'),
        CURRENT_USER()
    );
END //

-- Trigger 3: Devolução de Mercadoria, Abatimento no Pedido e Auditoria (AFTER DELETE)
CREATE TRIGGER trg_bl_devolver_estoque_estorno
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    UPDATE pedidos
    SET valor_total = GREATEST(0.00, valor_total - (OLD.quantidade * OLD.preco_unitario_venda))
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
    VALUES (
        'ESTORNO_ITEM_PEDIDO',
        CONCAT('Pedido #', OLD.id_pedido, ': devolucao de ', OLD.quantidade, ' un. do produto ID ', OLD.id_produto, ' (Estorno: R$ ', (OLD.quantidade * OLD.preco_unitario_venda), ')'),
        CURRENT_USER()
    );
END //

DELIMITER ;

/* =====================================================================
   PARTE 3.3: PERFIS DE ACESSO E SEGURANÇA DA INFORMAÇÃO (DCL)
   ===================================================================== */

-- 1. Administrador do Banco
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- 2. Gerente Comercial
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT INSERT, UPDATE, DELETE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- 3. Operador de Caixa
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

FLUSH PRIVILEGES;

-- Ajuste de Auditoria: Remove alteração direta na tabela produtos do Gerente Comercial
REVOKE INSERT, UPDATE, DELETE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';

FLUSH PRIVILEGES;
