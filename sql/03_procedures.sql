
-- =====================================================
-- 汽车销售管理系统
-- 文件：03_procedures.sql
-- 数据库：MySQL 8.0
--
-- 存储过程：
-- 1. sp_create_manufacturer  新增厂商
-- 2. sp_create_supplier      新增供应商
-- 3. sp_create_car_model     新增车型
-- 4. sp_complete_purchase    采购入库
-- 5. sp_complete_sales       销售出库
-- =====================================================

USE car_sales_management;

DELIMITER $$


-- =====================================================
-- 1. 新增厂商
-- =====================================================

DROP PROCEDURE IF EXISTS sp_create_manufacturer$$

CREATE PROCEDURE sp_create_manufacturer(
    IN p_manufacturer_name VARCHAR(100),
    IN p_contact_person VARCHAR(50),
    IN p_contact_phone VARCHAR(20),
    IN p_address VARCHAR(200),
    OUT p_manufacturer_id INT
)
BEGIN
    SET p_manufacturer_id = NULL;

    -- 检查厂商名称
    IF p_manufacturer_name IS NULL
       OR TRIM(p_manufacturer_name) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '厂商名称不能为空';
    END IF;

    -- 新增厂商
    INSERT INTO manufacturer (
        manufacturer_name,
        contact_person,
        contact_phone,
        address
    )
    VALUES (
        TRIM(p_manufacturer_name),
        p_contact_person,
        p_contact_phone,
        p_address
    );

    -- 返回新厂商ID
    SET p_manufacturer_id = LAST_INSERT_ID();

END$$


-- =====================================================
-- 2. 新增供应商
-- =====================================================

DROP PROCEDURE IF EXISTS sp_create_supplier$$

CREATE PROCEDURE sp_create_supplier(
    IN p_supplier_name VARCHAR(100),
    IN p_contact_person VARCHAR(50),
    IN p_contact_phone VARCHAR(20),
    IN p_address VARCHAR(200),
    OUT p_supplier_id INT
)
BEGIN
    SET p_supplier_id = NULL;

    -- 检查供应商名称
    IF p_supplier_name IS NULL
       OR TRIM(p_supplier_name) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '供应商名称不能为空';
    END IF;

    -- 新增供应商
    INSERT INTO supplier (
        supplier_name,
        contact_person,
        contact_phone,
        address
    )
    VALUES (
        TRIM(p_supplier_name),
        p_contact_person,
        p_contact_phone,
        p_address
    );

    -- 返回新供应商ID
    SET p_supplier_id = LAST_INSERT_ID();

END$$


-- =====================================================
-- 3. 新增车型
-- =====================================================

DROP PROCEDURE IF EXISTS sp_create_car_model$$

CREATE PROCEDURE sp_create_car_model(
    IN p_manufacturer_id INT,
    IN p_model_name VARCHAR(100),
    IN p_model_year SMALLINT,
    IN p_color VARCHAR(30),
    IN p_guide_price DECIMAL(12,2),
    OUT p_model_id INT
)
BEGIN
    DECLARE v_manufacturer_count INT DEFAULT 0;

    SET p_model_id = NULL;

    -- 检查车型参数
    IF p_manufacturer_id IS NULL
       OR p_model_name IS NULL
       OR TRIM(p_model_name) = ''
       OR p_color IS NULL
       OR TRIM(p_color) = ''
       OR p_model_year IS NULL
       OR p_model_year <= 0
       OR p_guide_price IS NULL
       OR p_guide_price < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '车型信息不合法';
    END IF;

    -- 检查厂商是否存在
    SELECT COUNT(*)
    INTO v_manufacturer_count
    FROM manufacturer
    WHERE manufacturer_id = p_manufacturer_id;

    IF v_manufacturer_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '厂商不存在，请先创建厂商';
    END IF;

    -- 新增车型
    INSERT INTO car_model (
        manufacturer_id,
        model_name,
        model_year,
        color,
        guide_price,
        is_active
    )
    VALUES (
        p_manufacturer_id,
        TRIM(p_model_name),
        p_model_year,
        TRIM(p_color),
        p_guide_price,
        1
    );

    -- 返回新车型ID
    SET p_model_id = LAST_INSERT_ID();

END$$


-- =====================================================
-- 4. 采购入库
--
-- 业务规则：
-- 1. 采购单必须存在
-- 2. 采购单必须处于 PENDING 状态
-- 3. 采购单必须包含采购明细
-- 4. 已有库存记录：增加库存
-- 5. 没有库存记录：自动创建库存记录
-- 6. 任何 SQL 异常：回滚整个事务
-- =====================================================

DROP PROCEDURE IF EXISTS sp_complete_purchase$$

CREATE PROCEDURE sp_complete_purchase(
    IN p_purchase_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_order_count INT DEFAULT 0;
    DECLARE v_detail_count INT DEFAULT 0;

    -- SQL异常处理
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. 检查采购单是否存在
    SELECT COUNT(*)
    INTO v_order_count
    FROM purchase_order
    WHERE purchase_id = p_purchase_id;

    IF v_order_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单不存在';
    END IF;

    -- 2. 查询并锁定采购单
    SELECT status
    INTO v_status
    FROM purchase_order
    WHERE purchase_id = p_purchase_id
    FOR UPDATE;

    -- 3. 检查采购单状态
    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单不是待处理状态，不能重复入库';
    END IF;

    -- 4. 检查采购明细
    SELECT COUNT(*)
    INTO v_detail_count
    FROM purchase_detail
    WHERE purchase_id = p_purchase_id;

    IF v_detail_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '采购单没有采购明细';
    END IF;

    -- 5. 根据采购明细增加库存
    -- 如果库存记录不存在，则自动创建
    -- 如果库存记录存在，则增加原有库存

    INSERT INTO inventory (
        model_id,
        quantity
    )
    SELECT
        model_id,
        SUM(quantity)
    FROM purchase_detail
    WHERE purchase_id = p_purchase_id
    GROUP BY model_id

    ON DUPLICATE KEY UPDATE
        quantity = quantity + VALUES(quantity);

    -- 6. 修改采购单状态
    UPDATE purchase_order
    SET status = 'COMPLETED'
    WHERE purchase_id = p_purchase_id;

    -- 7. 提交事务
    COMMIT;

END$$


-- =====================================================
-- 5. 销售出库
--
-- 业务规则：
-- 1. 销售单必须存在
-- 2. 销售单必须处于 PENDING 状态
-- 3. 销售单必须包含销售明细
-- 4. 所有车型必须存在库存记录
-- 5. 所有车型库存必须充足
-- 6. 任意车型扣减失败：回滚整个事务
-- =====================================================

DROP PROCEDURE IF EXISTS sp_complete_sales$$

CREATE PROCEDURE sp_complete_sales(
    IN p_sales_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_order_count INT DEFAULT 0;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_model_count INT DEFAULT 0;
    DECLARE v_inventory_count INT DEFAULT 0;
    DECLARE v_affected_rows INT DEFAULT 0;

    -- SQL异常处理
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- 1. 检查销售单是否存在
    SELECT COUNT(*)
    INTO v_order_count
    FROM sales_order
    WHERE sales_id = p_sales_id;

    IF v_order_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单不存在';
    END IF;

    -- 2. 查询并锁定销售单
    SELECT status
    INTO v_status
    FROM sales_order
    WHERE sales_id = p_sales_id
    FOR UPDATE;

    -- 3. 检查销售单状态
    IF v_status <> 'PENDING' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单不是待处理状态，不能重复出库';
    END IF;

    -- 4. 检查销售明细
    SELECT COUNT(*)
    INTO v_detail_count
    FROM sales_detail
    WHERE sales_id = p_sales_id;

    IF v_detail_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '销售单没有销售明细';
    END IF;

    -- 5. 统计销售单涉及的车型数量
    SELECT COUNT(DISTINCT model_id)
    INTO v_model_count
    FROM sales_detail
    WHERE sales_id = p_sales_id;

    -- 6. 检查所有车型是否都有库存记录
    SELECT COUNT(*)
    INTO v_inventory_count
    FROM (
        SELECT DISTINCT model_id
        FROM sales_detail
        WHERE sales_id = p_sales_id
    ) d
    JOIN inventory i
        ON d.model_id = i.model_id;

    IF v_inventory_count <> v_model_count THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '存在未建立库存记录的车型，销售出库失败';
    END IF;

    -- 7. 扣减库存
    -- 只有库存充足时才允许扣减
    UPDATE inventory i
    JOIN (
        SELECT
            model_id,
            SUM(quantity) AS total_quantity
        FROM sales_detail
        WHERE sales_id = p_sales_id
        GROUP BY model_id
    ) d
        ON i.model_id = d.model_id
    SET i.quantity = i.quantity - d.total_quantity
    WHERE i.quantity >= d.total_quantity;

    -- 8. 获取实际更新的库存记录数
    SET v_affected_rows = ROW_COUNT();

    -- 9. 检查是否所有车型都成功扣减
    IF v_affected_rows <> v_model_count THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '库存不足，销售出库失败';
    END IF;

    -- 10. 修改销售单状态
    UPDATE sales_order
    SET status = 'COMPLETED'
    WHERE sales_id = p_sales_id;

    -- 11. 提交事务
    COMMIT;

END$$


DELIMITER ;

-- =====================================================
-- 文件结束
-- =====================================================
