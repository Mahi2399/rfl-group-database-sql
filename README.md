<p align="center">
  <img src="images/banner.svg" alt="banner" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL-0b1030?style=for-the-badge&logo=mysql&logoColor=00f0ff" />
  <img src="https://img.shields.io/badge/MS_SQL_Server-0b1030?style=for-the-badge&logo=databricks&logoColor=7b61ff" />
  <img src="https://img.shields.io/badge/ERD-0b1030?style=for-the-badge&logo=diagramsdotnet&logoColor=ff2bd6" />
</p>

# RFL Management System: Relational Database and SQL Analysis

A 20-table relational database modelling the operations of **RFL Group (Rangpur Foundry Limited)**, one of Bangladesh's largest manufacturing conglomerates. It covers products, sales, customers, employees, inventory, production, quality control, suppliers and marketing. Ten analytical SQL queries turn the data into business insights.

> Final group project for **MSC-443** at **BRAC University** (team of 3).

## Database at a glance

| | |
|---|---|
| Tables | **20** |
| Records | **1,500** sample rows (50–100 per table) |
| Domains | Sales and customers · Products and production · Inventory and warehousing · Quality control · HR · Marketing · Logistics |
| Script | [`sql/01_schema_and_data.sql`](sql/01_schema_and_data.sql) creates the database, the tables and the data |
| Queries | [`sql/02_analysis_queries.sql`](sql/02_analysis_queries.sql) contains the 10 analysis queries |

## Entity-relationship diagram (core tables)

```mermaid
erDiagram
    Categories  ||--o{ Products        : "CategoryID"
    Suppliers   ||--o{ Products        : "SupplierID"
    Products    ||--o{ Inventory       : "ProductID"
    Warehouses  ||--o{ Inventory       : "WarehouseID"
    Products    ||--o{ Production      : "ProductID"
    Products    ||--o{ Quality_Control : "ProductID"
    Customers   ||--o{ Sales           : "CustomerID"
    Employees   ||--o{ Sales           : "SalesPersonID"
    Customers   ||--o{ Orders          : "CustomerID"
    Orders      ||--o{ Shipping        : "OrderID"
    Orders      ||--o{ Returns         : "OrderID"
    Departments ||--o{ Employees       : "DepartmentID"
    Employees   ||--o{ Attendance      : "EmployeeID"

    Products {
        INT ProductID PK
        VARCHAR ProductName
        INT CategoryID
        INT SupplierID
        DECIMAL UnitPrice
        INT StockQuantity
    }
    Sales {
        INT SaleID PK
        INT CustomerID
        INT SalesPersonID
        DATE SaleDate
        DECIMAL TotalAmount
        DECIMAL DiscountAmount
        VARCHAR PaymentMethod
        VARCHAR DeliveryStatus
    }
    Customers {
        INT CustomerID PK
        VARCHAR City
        VARCHAR MembershipLevel
        DECIMAL CreditLimit
    }
    Inventory {
        INT InventoryID PK
        INT ProductID
        INT WarehouseID
        INT QuantityInStock
        INT ReorderLevel
        VARCHAR Location
    }
    Production {
        INT ProductionID PK
        INT ProductID
        INT QuantityProduced
        VARCHAR MachineryUsed
        DECIMAL ProductionCost
    }
    Quality_Control {
        INT QCID PK
        INT ProductID
        VARCHAR Inspector_Name
        VARCHAR TestResults
        DECIMAL DefectRate
        TINYINT ReTestRequired
    }
```

The remaining tables are Marketing, Payments, Maintenance, Training and Assets. They support campaign, finance, equipment and HR analysis.

## Analysis queries and findings

| # | Business question | SQL techniques | Key finding |
|---|-------------------|----------------|-------------|
| 1 | Which payment methods bring in the most revenue? | `GROUP BY`, `SUM`, `AVG`, a calculated column (net revenue) | Bank transfers lead with BDT 84,010 and also have the highest average order (BDT 2,546) |
| 2 | How do membership tiers compare? | `LEFT JOIN`, `COUNT(DISTINCT)` | Gold members generate the most revenue (BDT 94,690). Platinum members have the lowest average order value. |
| 3 | Which warehouse locations hold the most stock, and what needs reordering? | `CASE WHEN` inside `SUM` (conditional count) | Stock is spread evenly across 50 locations, and no item is below its reorder level |
| 4 | Which machinery is cheapest per unit produced? | Ratio of aggregates (`SUM(cost) / SUM(qty)`) | Injection Molding-2 costs **BDT 49 per unit**, compared with BDT 1,600 or more on Woodworking Line-2 |
| 5 | How do quality inspections perform? | Conditional aggregation, `AVG` | 60% of batches pass. Failed batches average an 11.6% defect rate, against 0.6% for passed batches. |
| 6 | Which cities generate the most revenue? | `LEFT JOIN`, `GROUP BY`, `HAVING` | Sylhet leads with BDT 48,880, ahead of Khulna and Dhaka |
| 7 | How many products does each supplier provide? | `LEFT JOIN` that keeps suppliers with no products | All 100 products come from a single supplier, Chittagong Polymer Ltd., which is a supplier-concentration risk |
| 8 | Which marketing channels give the best ROI? | `AVG`, calculated estimated return | Luxury Media (3.7%) and Trade Shows (3.6%) have the highest ROI |
| 9 | What is the order value by delivery status? | `GROUP BY`, `AVG` | 51% of orders are delivered. 49% (BDT 117,710) are still processing or shipping. |
| 10 | Who are the top salespeople? | `LEFT JOIN`, `CONCAT`, `HAVING` | Three salespeople handle all 100 sales. Nusrat Jahan leads with BDT 81,370. |

**Example: production cost per unit by machinery (query 4)**

```sql
SELECT
    p.MachineryUsed,
    COUNT(*)                                   AS TotalBatches,
    SUM(p.QuantityProduced)                    AS TotalProduction,
    AVG(p.ProductionCost)                      AS AverageBatchCost,
    SUM(p.ProductionCost) / SUM(p.QuantityProduced) AS CostPerUnit
FROM Production p
GROUP BY p.MachineryUsed
ORDER BY TotalProduction DESC;
```

## Data preparation

- Removed unused test entries and redundant system-generated columns
- De-duplicated customer emails, product names and employee contacts with `DISTINCT` and `GROUP BY`
- Standardised empty and placeholder values as SQL `NULL`

## How to run

```bash
mysql -u root -p < sql/01_schema_and_data.sql     # creates RFL_Management_System with all the data
mysql -u root -p < sql/02_analysis_queries.sql    # runs the 10 analysis queries
```

The project was originally built in **Microsoft SQL Server**. Both scripts have also been verified end to end on MySQL-compatible MariaDB 10.11.

## Limitations and next steps

- Relationships are logical but **not enforced with `FOREIGN KEY` constraints**. Adding them would let the database itself guarantee referential integrity.
- The sample data is synthetic, so some distributions are artificially uniform (Queries 3, 5 and 7).
- Queries 4 and 8 would make a natural Power BI dashboard.

## Tools

SQL (Microsoft SQL Server / MySQL) · Relational database design · Entity-relationship modelling

---
**Author:** Md. Ridwanul Kabir Mahi, BBA (MIS), BRAC University. Group project with two teammates.
