# 数据字典

## 1. 设计约定

- 数据库使用 MySQL 8.0，字符集使用 `utf8mb4`。
- 主键统一使用自增 `INT`。
- 金额统一使用 `DECIMAL(12,2)`，不使用 `FLOAT`。
- 业务时间使用 `DATETIME`，仅表示日期时使用 `DATE`。
- 数量使用 `INT`，并限制为非负数或正数。
- 采购单和销售单状态使用 `VARCHAR(20)`，取值限定为 `PENDING`、`COMPLETED` 或 `CANCELLED`。
- 表中金额均以人民币元为单位。
- `created_at` 和 `updated_at` 由系统维护，不由用户手工填写。

标记说明：PK 表示主键，FK 表示外键，UK 表示唯一约束，NN 表示不允许为空。

## 2. 厂商表 `manufacturer`

保存汽车厂商的基础资料。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `manufacturer_id` | `INT` | PK，自增 | 厂商编号 |
| `manufacturer_name` | `VARCHAR(100)` | UK，NN | 厂商名称 |
| `contact_person` | `VARCHAR(50)` | 可为空 | 联系人 |
| `contact_phone` | `VARCHAR(20)` | 可为空 | 联系电话，不参与数值计算 |
| `address` | `VARCHAR(200)` | 可为空 | 厂商地址 |
| `created_at` | `DATETIME` | NN | 创建时间 |
| `updated_at` | `DATETIME` | NN | 最后修改时间 |

业务约束：厂商名称不能重复；已被车型引用的厂商不能直接删除。

## 3. 车型表 `car_model`

保存按车型管理的汽车商品资料，不管理单车 VIN。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `model_id` | `INT` | PK，自增 | 车型编号 |
| `manufacturer_id` | `INT` | FK，NN | 所属厂商编号 |
| `model_name` | `VARCHAR(100)` | NN | 车型名称 |
| `model_year` | `SMALLINT` | NN | 年款，例如 2026 |
| `color` | `VARCHAR(30)` | NN | 车辆颜色 |
| `guide_price` | `DECIMAL(12,2)` | NN | 厂商指导价 |
| `is_active` | `TINYINT(1)` | NN，默认 1 | 是否启用：1 是，0 否 |
| `created_at` | `DATETIME` | NN | 创建时间 |
| `updated_at` | `DATETIME` | NN | 最后修改时间 |

业务约束：`guide_price` 大于或等于 0；同一厂商下的车型名称、年款和颜色组合不能重复。

## 4. 供应商表 `supplier`

保存采购业务中的供应商资料。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `supplier_id` | `INT` | PK，自增 | 供应商编号 |
| `supplier_name` | `VARCHAR(100)` | UK，NN | 供应商名称 |
| `contact_person` | `VARCHAR(50)` | 可为空 | 联系人 |
| `contact_phone` | `VARCHAR(20)` | 可为空 | 联系电话 |
| `address` | `VARCHAR(200)` | 可为空 | 供应商地址 |
| `created_at` | `DATETIME` | NN | 创建时间 |
| `updated_at` | `DATETIME` | NN | 最后修改时间 |

业务约束：供应商名称不能重复；已被采购单引用的供应商不能直接删除。

## 5. 客户表 `customer`

保存购买车辆的客户资料。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `customer_id` | `INT` | PK，自增 | 客户编号 |
| `customer_name` | `VARCHAR(100)` | NN | 客户姓名或单位名称 |
| `customer_type` | `VARCHAR(20)` | NN | 客户类型：个人或单位 |
| `contact_phone` | `VARCHAR(20)` | NN | 联系电话 |
| `address` | `VARCHAR(200)` | 可为空 | 联系地址 |
| `created_at` | `DATETIME` | NN | 创建时间 |
| `updated_at` | `DATETIME` | NN | 最后修改时间 |

业务约束：`customer_type` 仅允许 `PERSONAL` 或 `COMPANY`；已被销售单引用的客户不能直接删除。

## 6. 采购单表 `purchase_order`

保存采购业务的单据表头。一张采购单对应一个供应商，可以包含多条采购明细。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `purchase_id` | `INT` | PK，自增 | 采购单内部编号 |
| `purchase_no` | `VARCHAR(30)` | UK，NN | 采购单号，如 `CG202612010001` |
| `supplier_id` | `INT` | FK，NN | 供应商编号 |
| `purchase_date` | `DATE` | NN | 采购日期 |
| `status` | `VARCHAR(20)` | NN，默认 `PENDING` | 采购单状态 |
| `total_amount` | `DECIMAL(12,2)` | NN，默认 0 | 采购总金额 |
| `remark` | `VARCHAR(255)` | 可为空 | 备注 |
| `created_at` | `DATETIME` | NN | 创建时间 |
| `updated_at` | `DATETIME` | NN | 最后修改时间 |

业务约束：总金额大于或等于 0；采购单号不能重复；只有 `PENDING` 状态可以修改、完成或取消；只有从 `PENDING` 变为 `COMPLETED` 时增加一次库存。

## 7. 采购明细表 `purchase_detail`

保存一张采购单中的车型、数量和成交单价。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `purchase_detail_id` | `INT` | PK，自增 | 采购明细编号 |
| `purchase_id` | `INT` | FK，NN | 所属采购单编号 |
| `model_id` | `INT` | FK，NN | 采购车型编号 |
| `quantity` | `INT` | NN | 采购数量 |
| `unit_price` | `DECIMAL(12,2)` | NN | 实际采购单价 |

业务约束：`quantity` 大于 0，`unit_price` 大于或等于 0；同一采购单中的同一车型只能出现一次；明细金额通过 `quantity × unit_price` 计算，不重复保存。

## 8. 销售单表 `sales_order`

保存销售业务的单据表头。一张销售单对应一个客户，可以包含多条销售明细。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `sales_id` | `INT` | PK，自增 | 销售单内部编号 |
| `sales_no` | `VARCHAR(30)` | UK，NN | 销售单号，如 `XS202612010001` |
| `customer_id` | `INT` | FK，NN | 客户编号 |
| `sales_date` | `DATE` | NN | 销售日期 |
| `status` | `VARCHAR(20)` | NN，默认 `PENDING` | 销售单状态 |
| `total_amount` | `DECIMAL(12,2)` | NN，默认 0 | 销售总金额 |
| `remark` | `VARCHAR(255)` | 可为空 | 备注 |
| `created_at` | `DATETIME` | NN | 创建时间 |
| `updated_at` | `DATETIME` | NN | 最后修改时间 |

业务约束：总金额大于或等于 0；销售单号不能重复；只有 `PENDING` 状态可以修改、完成或取消；只有库存充足时才能从 `PENDING` 变为 `COMPLETED` 并扣减一次库存。

## 9. 销售明细表 `sales_detail`

保存一张销售单中的车型、数量和实际销售单价。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `sales_detail_id` | `INT` | PK，自增 | 销售明细编号 |
| `sales_id` | `INT` | FK，NN | 所属销售单编号 |
| `model_id` | `INT` | FK，NN | 销售车型编号 |
| `quantity` | `INT` | NN | 销售数量 |
| `unit_price` | `DECIMAL(12,2)` | NN | 实际销售单价 |

业务约束：`quantity` 大于 0，`unit_price` 大于或等于 0；同一销售单中的同一车型只能出现一次；明细金额通过 `quantity × unit_price` 计算，不重复保存。

## 10. 库存表 `inventory`

保存每种车型的当前库存数量。

| 字段 | 数据类型 | 约束 | 说明 |
| --- | --- | --- | --- |
| `inventory_id` | `INT` | PK，自增 | 库存记录编号 |
| `model_id` | `INT` | FK，UK，NN | 车型编号，每个车型仅一条库存记录 |
| `quantity` | `INT` | NN，默认 0 | 当前库存数量 |
| `updated_at` | `DATETIME` | NN | 最后变动时间 |

业务约束：库存数量不能小于 0；采购完成时增加库存，销售完成时减少库存；不允许用户在普通页面直接修改库存。

## 11. 外键关系汇总

| 子表字段 | 引用表字段 | 建议删除规则 |
| --- | --- | --- |
| `car_model.manufacturer_id` | `manufacturer.manufacturer_id` | `RESTRICT` |
| `purchase_order.supplier_id` | `supplier.supplier_id` | `RESTRICT` |
| `purchase_detail.purchase_id` | `purchase_order.purchase_id` | `CASCADE` |
| `purchase_detail.model_id` | `car_model.model_id` | `RESTRICT` |
| `sales_order.customer_id` | `customer.customer_id` | `RESTRICT` |
| `sales_detail.sales_id` | `sales_order.sales_id` | `CASCADE` |
| `sales_detail.model_id` | `car_model.model_id` | `RESTRICT` |
| `inventory.model_id` | `car_model.model_id` | `RESTRICT` |

`CASCADE` 仅用于删除尚未完成的整张单据时同步删除其明细；已完成单据在业务层禁止删除。

## 12. 金额计算规则

- 采购明细金额：采购数量 × 采购单价。
- 采购单总金额：该采购单全部明细金额之和。
- 销售明细金额：销售数量 × 销售单价。
- 销售单总金额：该销售单全部明细金额之和。
- 简化毛利：销售收入减去相应车型的采购成本；具体成本口径将在统计视图设计时确定。

明细小计不单独存储，避免数量或单价修改后出现不一致。单据总金额保留，用于保存成交时的金额快照，并要求在同一事务中根据明细重新计算。
