-- 修复现有 car_sales_management 数据库的字段、约束和索引。
-- 适用于已经执行过最初版本 01_schema.sql 的数据库。

USE `car_sales_management`;

-- 统一车型表的时间字段，并补充常用索引和布尔值约束。
ALTER TABLE `car_model`
  CHANGE COLUMN `create_at` `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  MODIFY COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  ADD INDEX `idx_car_model_name` (`model_name`),
  ADD CONSTRAINT `chk_car_model_active` CHECK (`is_active` IN (0, 1));

-- 由数据库自动维护基础资料的创建时间和修改时间。
ALTER TABLE `customer`
  MODIFY COLUMN `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  MODIFY COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `manufacturer`
  MODIFY COLUMN `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  MODIFY COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `supplier`
  MODIFY COLUMN `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  MODIFY COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

-- 防止采购明细引用不存在的采购单。
ALTER TABLE `purchase_detail`
  ADD CONSTRAINT `fk_purchase_detail_order`
    FOREIGN KEY (`purchase_id`) REFERENCES `purchase_order` (`purchase_id`)
    ON DELETE CASCADE;

-- 先移除旧的小写状态约束，再统一已有数据和新约束。
ALTER TABLE `purchase_order`
  DROP CHECK `chk_purchase_status`;

SET @OLD_SQL_SAFE_UPDATES = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

UPDATE `purchase_order`
SET `status` = UPPER(`status`);

SET SQL_SAFE_UPDATES = @OLD_SQL_SAFE_UPDATES;

ALTER TABLE `purchase_order`
  CHANGE COLUMN `create_at` `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  MODIFY COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  MODIFY COLUMN `status` VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  ADD INDEX `idx_purchase_date` (`purchase_date`),
  ADD CONSTRAINT `chk_purchase_status`
    CHECK (`status` IN ('PENDING', 'COMPLETED', 'CANCELLED'));

ALTER TABLE `sales_order`
  ADD INDEX `idx_sales_date` (`sales_date`);
