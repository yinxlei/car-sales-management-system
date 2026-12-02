# 关系模式与规范化说明

## 1. 关系模式

下列关系模式由系统 E-R 模型转换得到。带下划线含义在纯文本中分别用 `PK`、`FK` 和 `UK` 标注。

### 1.1 厂商关系

```text
MANUFACTURER(
  manufacturer_id PK,
  manufacturer_name UK,
  contact_person,
  contact_phone,
  address,
  created_at,
  updated_at
)
```

函数依赖：

```text
manufacturer_id → manufacturer_name, contact_person, contact_phone,
                  address, created_at, updated_at
manufacturer_name → manufacturer_id, contact_person, contact_phone,
                    address, created_at, updated_at
```

### 1.2 车型关系

```text
CAR_MODEL(
  model_id PK,
  manufacturer_id FK,
  model_name,
  model_year,
  color,
  guide_price,
  is_active,
  created_at,
  updated_at,
  UK(manufacturer_id, model_name, model_year, color)
)
```

函数依赖：

```text
model_id → manufacturer_id, model_name, model_year, color,
           guide_price, is_active, created_at, updated_at
(manufacturer_id, model_name, model_year, color)
         → model_id, guide_price, is_active, created_at, updated_at
```

### 1.3 供应商关系

```text
SUPPLIER(
  supplier_id PK,
  supplier_name UK,
  contact_person,
  contact_phone,
  address,
  created_at,
  updated_at
)
```

### 1.4 客户关系

```text
CUSTOMER(
  customer_id PK,
  customer_name,
  customer_type,
  contact_phone,
  address,
  created_at,
  updated_at
)
```

### 1.5 采购单关系

```text
PURCHASE_ORDER(
  purchase_id PK,
  purchase_no UK,
  supplier_id FK,
  purchase_date,
  status,
  total_amount,
  remark,
  created_at,
  updated_at
)
```

函数依赖：

```text
purchase_id → purchase_no, supplier_id, purchase_date, status,
              total_amount, remark, created_at, updated_at
purchase_no → purchase_id, supplier_id, purchase_date, status,
              total_amount, remark, created_at, updated_at
```

### 1.6 采购明细关系

```text
PURCHASE_DETAIL(
  purchase_detail_id PK,
  purchase_id FK,
  model_id FK,
  quantity,
  unit_price,
  UK(purchase_id, model_id)
)
```

函数依赖：

```text
purchase_detail_id → purchase_id, model_id, quantity, unit_price
(purchase_id, model_id) → purchase_detail_id, quantity, unit_price
```

### 1.7 销售单关系

```text
SALES_ORDER(
  sales_id PK,
  sales_no UK,
  customer_id FK,
  sales_date,
  status,
  total_amount,
  remark,
  created_at,
  updated_at
)
```

函数依赖：

```text
sales_id → sales_no, customer_id, sales_date, status,
           total_amount, remark, created_at, updated_at
sales_no → sales_id, customer_id, sales_date, status,
           total_amount, remark, created_at, updated_at
```

### 1.8 销售明细关系

```text
SALES_DETAIL(
  sales_detail_id PK,
  sales_id FK,
  model_id FK,
  quantity,
  unit_price,
  UK(sales_id, model_id)
)
```

函数依赖：

```text
sales_detail_id → sales_id, model_id, quantity, unit_price
(sales_id, model_id) → sales_detail_id, quantity, unit_price
```

### 1.9 库存关系

```text
INVENTORY(
  inventory_id PK,
  model_id FK UK,
  quantity,
  updated_at
)
```

函数依赖：

```text
inventory_id → model_id, quantity, updated_at
model_id → inventory_id, quantity, updated_at
```

## 2. 关系之间的参照联系

| 子关系 | 外键 | 父关系 | 联系类型 |
| --- | --- | --- | --- |
| `CAR_MODEL` | `manufacturer_id` | `MANUFACTURER` | 厂商 1:N 车型 |
| `PURCHASE_ORDER` | `supplier_id` | `SUPPLIER` | 供应商 1:N 采购单 |
| `PURCHASE_DETAIL` | `purchase_id` | `PURCHASE_ORDER` | 采购单 1:N 采购明细 |
| `PURCHASE_DETAIL` | `model_id` | `CAR_MODEL` | 车型 1:N 采购明细 |
| `SALES_ORDER` | `customer_id` | `CUSTOMER` | 客户 1:N 销售单 |
| `SALES_DETAIL` | `sales_id` | `SALES_ORDER` | 销售单 1:N 销售明细 |
| `SALES_DETAIL` | `model_id` | `CAR_MODEL` | 车型 1:N 销售明细 |
| `INVENTORY` | `model_id` | `CAR_MODEL` | 车型 1:1 库存 |

## 3. 从 E-R 模型到关系模式的转换

1. 厂商、车型、供应商、客户、采购单、销售单和库存等实体分别转换为独立关系。
2. 厂商与车型、供应商与采购单、客户与销售单之间的 1:N 联系，通过在 N 端保存外键实现。
3. 采购单与车型之间原本是 M:N 联系，转换为 `PURCHASE_DETAIL` 中间关系，并在其中保存数量和采购单价。
4. 销售单与车型之间原本是 M:N 联系，转换为 `SALES_DETAIL` 中间关系，并在其中保存数量和销售单价。
5. 车型与库存之间是 1:1 联系，通过 `INVENTORY.model_id` 的唯一外键实现。

## 4. 规范化分析

### 4.1 第一范式（1NF）

所有关系的字段均保存不可再分的原子值，没有在一个字段中保存车型列表、电话号码列表或多条明细，因此满足第一范式。

### 4.2 第二范式（2NF）

大部分关系使用单字段主键，不存在非主属性对组合主键的部分依赖。采购明细和销售明细虽然另设自增主键，但 `(单据编号, 车型编号)` 同时构成候选键，数量和单价依赖于完整候选键，而不是只依赖其中一部分，因此满足第二范式。

### 4.3 第三范式（3NF）

基础资料、单据表头和明细分别保存，供应商名称、客户名称、厂商名称及车型属性没有重复写入采购单或销售单。各关系中的非主属性直接依赖候选键，不通过其他非主属性产生传递依赖，因此整体满足第三范式。

`total_amount` 可以由明细计算，`inventory.quantity` 可以由进销记录推导，二者属于为业务查询和成交快照保留的受控冗余。系统必须在同一事务中维护这些字段，防止其与明细数据不一致。

## 5. 完整性设计

- 实体完整性：所有表均设置非空主键并自动增长。
- 参照完整性：所有业务关联均使用外键约束。
- 用户定义完整性：数量必须为正数或非负数，价格和金额不得为负数，状态和启用标志只能取指定值。
- 唯一性：厂商名、供应商名、业务单号、车型业务组合及每种车型的库存记录均不得重复。
- 事务完整性：采购完成时统一更新采购状态、总金额和库存；销售完成时统一检查并扣减库存、更新销售状态和总金额。

## 6. 结论

当前 9 个关系能够覆盖基础信息、采购、销售和库存业务，关系划分清楚，基本达到第三范式。设计没有依靠增加无关数据表扩大规模，适合作为单人数据库课程设计的核心关系模型。
