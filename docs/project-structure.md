# 项目文件框架

以下是计划中的完整项目结构。本阶段只创建规划文档，不创建尚未使用的代码文件。

```text
car-sales-management-system/
├── README.md
├── docs/
│   ├── requirements.md
│   ├── database-design.md
│   ├── data-dictionary.md
│   ├── relational-schema.md
│   ├── development-plan.md
│   ├── project-structure.md
│   ├── test-plan.md
│   └── images/
│       ├── function-structure.png
│       ├── business-flow.png
│       └── er-diagram.png
├── sql/
│   ├── 01_schema.sql
│   ├── 02_constraints_indexes.sql
│   ├── 03_views.sql
│   ├── 04_procedures_triggers.sql
│   └── 05_sample_data.sql
├── app/
│   ├── __init__.py
│   ├── config.py
│   ├── db.py
│   ├── routes/
│   │   ├── basic.py
│   │   ├── purchase.py
│   │   └── sales.py
│   ├── services/
│   │   ├── purchase_service.py
│   │   └── sales_service.py
│   ├── templates/
│   │   ├── base.html
│   │   ├── basic/
│   │   ├── purchase/
│   │   └── sales/
│   └── static/
│       ├── css/
│       └── js/
├── tests/
│   ├── test_basic.py
│   ├── test_purchase.py
│   └── test_sales.py
├── .env.example
├── .gitignore
├── requirements.txt
└── run.py
```

## 分层说明

- `routes/`：接收网页请求并选择返回的页面。
- `services/`：保存采购入库、销售出库等业务规则和事务逻辑。
- `templates/`：保存 HTML 页面模板。
- `static/`：保存页面样式和少量浏览器脚本。
- `sql/`：保存可按顺序执行的数据库脚本。
- `docs/`：保存课程设计过程文档及报告素材。
- `tests/`：保存关键功能测试。

数据库密码只保存在本机环境变量中，不写入代码或提交到 GitHub。
