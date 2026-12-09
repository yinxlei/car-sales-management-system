
-- =====================================================
-- 汽车销售管理系统
-- 文件：02_views.sql
-- 数据库：MySQL 8.0
--
-- 包含视图：
-- 1. v_current_inventory   当前库存视图
-- 2. v_purchase_statistics 采购统计视图
-- 3. v_sales_statistics    销售统计视图
-- =====================================================

USE car_sales_management;


-- =====================================================
-- 1. 当前库存视图
-- 展示车型、厂商及当前库存信息
-- =====================================================

CREATE OR REPLACE VIEW v_current_inventory AS
SELECT
    i.inventory_id,
    m.model_id,
    mf.manufacturer_id,
    mf.manufacturer_name,
    m.model_name,
    m.model_year,
    m.color,
    m.guide_price,
    i.quantity AS current_quantity,
    i.updated_at AS inventory_updated_at
FROM inventory i
JOIN car_model m
    ON i.model_id = m.model_id
JOIN manufacturer mf
    ON m.manufacturer_id = mf.manufacturer_id;


-- =====================================================
-- 2. 采购统计视图
-- 按供应商统计采购业务
--
-- 统计内容：
-- 总采购单数
-- 待处理采购单数
-- 已完成采购单数
-- 已取消采购单数
-- 已完成采购金额
-- 已完成采购数量
-- =====================================================

CREATE OR REPLACE VIEW v_purchase_statistics AS
SELECT
    s.supplier_id,
    s.supplier_name,

    COALESCE(o.total_orders, 0)
        AS total_orders,

    COALESCE(o.pending_orders, 0)
        AS pending_orders,

    COALESCE(o.completed_orders, 0)
        AS completed_orders,

    COALESCE(o.cancelled_orders, 0)
        AS cancelled_orders,

    COALESCE(o.completed_amount, 0.00)
        AS completed_amount,

    COALESCE(d.completed_quantity, 0)
        AS completed_quantity

FROM supplier s

LEFT JOIN (
    SELECT
        supplier_id,

        COUNT(*) AS total_orders,

        SUM(status = 'PENDING')
            AS pending_orders,

        SUM(status = 'COMPLETED')
            AS completed_orders,

        SUM(status = 'CANCELLED')
            AS cancelled_orders,

        SUM(
            CASE
                WHEN status = 'COMPLETED'
                THEN total_amount
                ELSE 0
            END
        ) AS completed_amount

    FROM purchase_order
    GROUP BY supplier_id
) o
    ON s.supplier_id = o.supplier_id

LEFT JOIN (
    SELECT
        po.supplier_id,
        SUM(pd.quantity) AS completed_quantity

    FROM purchase_order po
    JOIN purchase_detail pd
        ON po.purchase_id = pd.purchase_id

    WHERE po.status = 'COMPLETED'

    GROUP BY po.supplier_id
) d
    ON s.supplier_id = d.supplier_id;


-- =====================================================
-- 3. 销售统计视图
-- 按客户统计销售业务
--
-- 统计内容：
-- 总销售单数
-- 待处理销售单数
-- 已完成销售单数
-- 已取消销售单数
-- 已完成销售金额
-- 已完成销售数量
-- =====================================================

CREATE OR REPLACE VIEW v_sales_statistics AS
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_type,

    COALESCE(o.total_orders, 0)
        AS total_orders,

    COALESCE(o.pending_orders, 0)
        AS pending_orders,

    COALESCE(o.completed_orders, 0)
        AS completed_orders,

    COALESCE(o.cancelled_orders, 0)
        AS cancelled_orders,

    COALESCE(o.completed_amount, 0.00)
        AS completed_amount,

    COALESCE(d.completed_quantity, 0)
        AS completed_quantity

FROM customer c

LEFT JOIN (
    SELECT
        customer_id,

        COUNT(*) AS total_orders,

        SUM(status = 'PENDING')
            AS pending_orders,

        SUM(status = 'COMPLETED')
            AS completed_orders,

        SUM(status = 'CANCELLED')
            AS cancelled_orders,

        SUM(
            CASE
                WHEN status = 'COMPLETED'
                THEN total_amount
                ELSE 0
            END
        ) AS completed_amount

    FROM sales_order
    GROUP BY customer_id
) o
    ON c.customer_id = o.customer_id

LEFT JOIN (
    SELECT
        so.customer_id,
        SUM(sd.quantity) AS completed_quantity

    FROM sales_order so
    JOIN sales_detail sd
        ON so.sales_id = sd.sales_id

    WHERE so.status = 'COMPLETED'

    GROUP BY so.customer_id
) d
    ON c.customer_id = d.customer_id;


-- =====================================================
-- 文件结束
-- =====================================================
