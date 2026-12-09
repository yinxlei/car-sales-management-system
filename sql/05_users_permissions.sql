
-- =====================================================
-- 汽车销售管理系统
-- 文件：05_users_permissions.sql
-- 数据库：MySQL 8.0
--
-- 功能：
-- 1. 创建应用运行账号
-- 2. 配置业务数据查询权限
-- 3. 配置基础资料维护权限
-- 4. 配置采购、销售明细维护权限
-- 5. 配置存储过程执行权限
--
-- 原则：最小权限原则
-- =====================================================

USE car_sales_management;


-- =====================================================
-- 一、创建应用运行账号
-- =====================================================

-- 注意：
-- 请先将下面的密码替换为自己设置的强密码。
-- localhost 表示仅允许本机连接。

CREATE USER IF NOT EXISTS
    'car_sales_app'@'localhost'
IDENTIFIED BY '123456';


-- =====================================================
-- 二、授予查询权限
-- =====================================================

-- 允许查询当前数据库中的业务表和统计视图

GRANT SELECT
ON car_sales_management.*
TO 'car_sales_app'@'localhost';


-- =====================================================
-- 三、基础资料维护权限
-- =====================================================

-- 厂商
GRANT INSERT, UPDATE
ON car_sales_management.manufacturer
TO 'car_sales_app'@'localhost';

-- 供应商
GRANT INSERT, UPDATE
ON car_sales_management.supplier
TO 'car_sales_app'@'localhost';

-- 车型
GRANT INSERT, UPDATE
ON car_sales_management.car_model
TO 'car_sales_app'@'localhost';

-- 客户
GRANT INSERT, UPDATE
ON car_sales_management.customer
TO 'car_sales_app'@'localhost';


-- =====================================================
-- 四、采购业务权限
-- =====================================================

-- 允许创建采购单
-- 不允许直接修改采购单状态

GRANT INSERT
ON car_sales_management.purchase_order
TO 'car_sales_app'@'localhost';


-- 允许维护采购明细
-- 已完成采购单由触发器保护

GRANT INSERT, UPDATE, DELETE
ON car_sales_management.purchase_detail
TO 'car_sales_app'@'localhost';


-- =====================================================
-- 五、销售业务权限
-- =====================================================

-- 允许创建销售单
-- 不允许直接修改销售单状态

GRANT INSERT
ON car_sales_management.sales_order
TO 'car_sales_app'@'localhost';


-- 允许维护销售明细
-- 已完成销售单由触发器保护

GRANT INSERT, UPDATE, DELETE
ON car_sales_management.sales_detail
TO 'car_sales_app'@'localhost';


-- =====================================================
-- 六、存储过程执行权限
-- =====================================================

-- 新增厂商
GRANT EXECUTE
ON PROCEDURE car_sales_management.sp_create_manufacturer
TO 'car_sales_app'@'localhost';

-- 新增供应商
GRANT EXECUTE
ON PROCEDURE car_sales_management.sp_create_supplier
TO 'car_sales_app'@'localhost';

-- 新增车型
GRANT EXECUTE
ON PROCEDURE car_sales_management.sp_create_car_model
TO 'car_sales_app'@'localhost';

-- 采购入库
GRANT EXECUTE
ON PROCEDURE car_sales_management.sp_complete_purchase
TO 'car_sales_app'@'localhost';

-- 销售出库
GRANT EXECUTE
ON PROCEDURE car_sales_management.sp_complete_sales
TO 'car_sales_app'@'localhost';


-- =====================================================
-- 七、检查账号权限
-- =====================================================

SHOW GRANTS FOR 'car_sales_app'@'localhost';


-- =====================================================
-- 文件结束
-- =====================================================
