
-- =====================================================
-- 汽车进销存管理系统
-- 文件：04_triggers.sql
-- 数据库：MySQL 8.0
--
-- 功能：
-- 1. 保护已完成采购单的明细
-- 2. 保护已完成销售单的明细
--
-- 注意：
-- 库存变化由存储过程负责
-- 本文件不重复维护库存
-- =====================================================

USE car_sales_management;

DELIMITER $$

-- =====================================================
-- 一、采购明细保护
-- =====================================================

-- 1. 新增采购明细前检查采购单状态
DROP TRIGGER IF EXISTS trg_purchase_detail_before_insert$$

CREATE TRIGGER trg_purchase_detail_before_insert
BEFORE INSERT ON purchase_detail
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status
    INTO v_status
    FROM purchase_order
    WHERE purchase_id = NEW.purchase_id;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单不是待处理状态，不能新增采购明细';
    END IF;
END$$


-- 2. 修改采购明细前检查原采购单和目标采购单状态
DROP TRIGGER IF EXISTS trg_purchase_detail_before_update$$

CREATE TRIGGER trg_purchase_detail_before_update
BEFORE UPDATE ON purchase_detail
FOR EACH ROW
BEGIN
    DECLARE v_old_status VARCHAR(20);
    DECLARE v_new_status VARCHAR(20);

    SELECT status
    INTO v_old_status
    FROM purchase_order
    WHERE purchase_id = OLD.purchase_id;

    SELECT status
    INTO v_new_status
    FROM purchase_order
    WHERE purchase_id = NEW.purchase_id;

    IF v_old_status <> 'PENDING'
       OR v_new_status <> 'PENDING' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单不是待处理状态，不能修改采购明细';
    END IF;
END$$


-- 3. 删除采购明细前检查采购单状态
DROP TRIGGER IF EXISTS trg_purchase_detail_before_delete$$

CREATE TRIGGER trg_purchase_detail_before_delete
BEFORE DELETE ON purchase_detail
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status
    INTO v_status
    FROM purchase_order
    WHERE purchase_id = OLD.purchase_id;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单不是待处理状态，不能删除采购明细';
    END IF;
END$$


-- =====================================================
-- 二、销售明细保护
-- =====================================================

-- 4. 新增销售明细前检查销售单状态
DROP TRIGGER IF EXISTS trg_sales_detail_before_insert$$

CREATE TRIGGER trg_sales_detail_before_insert
BEFORE INSERT ON sales_detail
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status
    INTO v_status
    FROM sales_order
    WHERE sales_id = NEW.sales_id;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单不是待处理状态，不能新增销售明细';
    END IF;
END$$


-- 5. 修改销售明细前检查原销售单和目标销售单状态
DROP TRIGGER IF EXISTS trg_sales_detail_before_update$$

CREATE TRIGGER trg_sales_detail_before_update
BEFORE UPDATE ON sales_detail
FOR EACH ROW
BEGIN
    DECLARE v_old_status VARCHAR(20);
    DECLARE v_new_status VARCHAR(20);

    SELECT status
    INTO v_old_status
    FROM sales_order
    WHERE sales_id = OLD.sales_id;

    SELECT status
    INTO v_new_status
    FROM sales_order
    WHERE sales_id = NEW.sales_id;

    IF v_old_status <> 'PENDING'
       OR v_new_status <> 'PENDING' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单不是待处理状态，不能修改销售明细';
    END IF;
END$$


-- 6. 删除销售明细前检查销售单状态
DROP TRIGGER IF EXISTS trg_sales_detail_before_delete$$

CREATE TRIGGER trg_sales_detail_before_delete
BEFORE DELETE ON sales_detail
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status
    INTO v_status
    FROM sales_order
    WHERE sales_id = OLD.sales_id;

    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单不是待处理状态，不能删除销售明细';
    END IF;
END$$


DELIMITER ;

-- =====================================================
-- 文件结束
-- =====================================================
