
USE car_sales_management;

DELIMITER $$

-- =============================================
-- 1. 采购入库存储过程
-- =============================================

DROP PROCEDURE IF EXISTS sp_complete_purchase$$

CREATE PROCEDURE sp_complete_purchase(
    IN p_purchase_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_model_count INT DEFAULT 0;
    DECLARE v_affected_rows INT DEFAULT 0;

    -- 异常处理：回滚事务
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_status = NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 检查并锁定采购单
    SELECT status
    INTO v_status
    FROM purchase_order
    WHERE purchase_id = p_purchase_id
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单不存在';
    END IF;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单状态不正确或已经处理';
    END IF;

    -- 检查采购明细
    SELECT COUNT(*)
    INTO v_detail_count
    FROM purchase_detail
    WHERE purchase_id = p_purchase_id;

    IF v_detail_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单没有采购明细';
    END IF;

    SELECT COUNT(*)
    INTO v_model_count
    FROM (
        SELECT model_id
        FROM purchase_detail
        WHERE purchase_id = p_purchase_id
        GROUP BY model_id
    ) AS d;

    -- 根据采购明细增加库存
    UPDATE inventory i
    JOIN (
        SELECT
            model_id,
            SUM(quantity) AS total_quantity
        FROM purchase_detail
        WHERE purchase_id = p_purchase_id
        GROUP BY model_id
    ) d ON i.model_id = d.model_id
    SET i.quantity = i.quantity + d.total_quantity;

    SET v_affected_rows = ROW_COUNT();

    IF v_affected_rows <> v_model_count THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '库存记录缺失，采购入库失败';
    END IF;

    -- 修改采购单状态
    UPDATE purchase_order
    SET status = 'COMPLETED'
    WHERE purchase_id = p_purchase_id;

    COMMIT;
END$$


-- =============================================
-- 2. 销售出库存储过程
-- =============================================

DROP PROCEDURE IF EXISTS sp_complete_sales$$

CREATE PROCEDURE sp_complete_sales(
    IN p_sales_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_model_count INT DEFAULT 0;
    DECLARE v_affected_rows INT DEFAULT 0;

    -- 异常处理：回滚事务
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_status = NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 检查并锁定销售单
    SELECT status
    INTO v_status
    FROM sales_order
    WHERE sales_id = p_sales_id
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单不存在';
    END IF;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单状态不正确或已经处理';
    END IF;

    -- 检查销售明细
    SELECT COUNT(*)
    INTO v_detail_count
    FROM sales_detail
    WHERE sales_id = p_sales_id;

    IF v_detail_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单没有销售明细';
    END IF;

    SELECT COUNT(*)
    INTO v_model_count
    FROM (
        SELECT model_id
        FROM sales_detail
        WHERE sales_id = p_sales_id
        GROUP BY model_id
    ) AS d;

    -- 扣减库存，只允许库存充足时更新
    UPDATE inventory i
    JOIN (
        SELECT
            model_id,
            SUM(quantity) AS total_quantity
        FROM sales_detail
        WHERE sales_id = p_sales_id
        GROUP BY model_id
    ) d ON i.model_id = d.model_id
    SET i.quantity = i.quantity - d.total_quantity
    WHERE i.quantity >= d.total_quantity;

    SET v_affected_rows = ROW_COUNT();

    IF v_affected_rows <> v_model_count THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '库存不足或库存记录缺失，销售出库失败';
    END IF;

    -- 修改销售单状态
    UPDATE sales_order
    SET status = 'COMPLETED'
    WHERE sales_id = p_sales_id;

    COMMIT;
END$$

DELIMITER ;
