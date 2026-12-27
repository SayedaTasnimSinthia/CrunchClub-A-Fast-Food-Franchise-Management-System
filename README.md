# CrunchClub : Fast-Food Franchise Management System


## 1. Project Overview
**Crunch Club** is a relational database management system designed to manage the operations of a fast-food franchise business. It stores and organizes franchisees, branches, franchise agreements, employees, suppliers, products, branch-level inventory, supply orders, order items, inventory transactions, monthly sales, royalty payments, quality audits and support tickets.


Developed for **CSE 384: Database Design Lab (Group G09)**, using MySQL and phpMyAdmin.


## 2. Project Objectives
- Manage franchisee profiles and multi-branch franchise ownership.
- Track branch-level franchise agreements, initial fees and royalty rates.
- Maintain employee assignments, roles, salaries and bonuses.
- Store supplier directories and product catalogs with reorder thresholds.
- Track branch inventory, supply orders, order items and recorded stock movements.
- Record monthly sales and royalty payment invoices/statuses.
- Monitor hygiene and food-safety compliance through quality audits.
- Track and resolve branch support tickets.
- Surface overdue royalties and low-stock alerts via SQL views and decision-support queries.


## 3. Scope and Business Requirements
- **BR-1 (Franchisee & Branch Management):** One franchisee can operate multiple branches; each branch belongs to one franchisee (`Status`: `Active`, `Inactive`, `Closed`).
- **BR-2 (Franchise Agreement Management):** Agreements belong to branches (`AgreementStatus`: `Active`, `Expired`, `Terminated`), require `EndDate > StartDate`, start on day 1 of the month, end on the last day of a month, enforce `InitialFee > 0` and cap `RoyaltyRate` between `0` (exclusive) and `30` (inclusive).
- **BR-3 (Employee Management):** Tracks branch assignments, roles (`Branch Manager`, `Head Chef`, `Kitchen Staff`, `Cashier`, `Delivery Rider`), minimum salary of `12000` and optional non-negative bonuses.
- **BR-4 (Supplier Management):** Stores supplier names, contact persons, phones, cities and categories.
- **BR-5 (Product Management):** Links products to suppliers with `SupplyPrice > 0`, `RetailPrice > 0`, units and default `ReorderLevel` of `20`.
- **BR-6 (Branch Inventory & Transactions):** Tracks stock per `(BranchID, ProductID)` and enforces movement rules on `Received` (requires `OrderID`, `Quantity > 0`), `Used` / `Damaged` (`OrderID IS NULL`, `Quantity < 0`) and `Adjusted` (`OrderID IS NULL`, non-zero quantity).
- **BR-7 (Supply Order Management):** Stores orders (`Pending`, `Approved`, `Delivered`, `Cancelled`) with `DeliveryDate >= OrderDate` when present, plus line items in `G09_Supply_Order_Item`.
- **BR-8 (Monthly Sales Management):** Tracks `TotalRevenue` and `TotalOrders` per branch, month (`1–12`) and year (`>= 2020`), unique per `(BranchID, SaleMonth, SaleYear)`.
- **BR-9 (Royalty Payment Management):** Tracks billing periods, due dates, `AmountDue`, `AmountPaid`, `PaymentDate` and `PaymentStatus` (`Unpaid`, `Partially Paid`, `Paid`) with consistency checks between status, amount and payment date.
- **BR-10 (Quality Audit Management):** Records inspector names, `HygieneScore` (`0–100`), `AuditResult` (`Pass`, `Warning`, `Fail`) and remarks.
- **BR-11 (Support Ticket Management):** Tracks `IssueCategory`, `Priority` (`Low`, `Medium`, `High`, `Critical`), `CreatedDate`, `ResolvedDate >= CreatedDate` and `TicketStatus` (`Open`, `In Progress`, `Resolved`, `Closed`).
- **BR-12 (Operational Monitoring):** Provides `G09_Overdue_Royalties_View` and `G09_Low_Stock_Alert_View` alongside 30 analytical SQL queries.


## 4. Database Design
- **Database Name:** `CrunchClubDB`
- **Table Count:** 14 relational tables (all prefixed with `G09_`)
- **Referential Integrity:** All foreign keys use `ON DELETE RESTRICT ON UPDATE RESTRICT`.


### Database Tables


| No. | Table Name | Primary Key | Description |
|---|---|---|---|
| 1 | `G09_Franchisee` | `FranchiseeID` | Franchisee profiles, unique email and unique NID |
| 2 | `G09_Branch` | `BranchID` | Branch details, status and franchisee link |
| 3 | `G09_Franchise_Agreement` | `AgreementID` | Branch-linked agreements, fees, dates and royalty rates |
| 4 | `G09_Employee` | `EmpID` | Employee roles, pay, bonuses and branch assignments |
| 5 | `G09_Supplier` | `SupplierID` | Supplier contact and category directory |
| 6 | `G09_Product` | `ProductID` | Product catalog, pricing and reorder levels |
| 7 | `G09_Branch_Inventory` | `(BranchID, ProductID)` | Current stock and last-updated timestamp per branch/product |
| 8 | `G09_Supply_Order` | `OrderID` | Supply orders, statuses and delivery dates |
| 9 | `G09_Supply_Order_Item` | `(OrderID, ProductID)` | Order line quantities and unit prices |
| 10 | `G09_Inventory_Transaction` | `TransactionID` | Recorded `Received`, `Used`, `Damaged` and `Adjusted` stock events |
| 11 | `G09_Monthly_Sales` | `SaleID` | Monthly branch revenue and order counts |
| 12 | `G09_Royalty_Payment` | `PaymentID` | Monthly royalty invoices, payments and statuses |
| 13 | `G09_Quality_Audit` | `AuditID` | Hygiene scores, inspectors and pass/warning/fail results |
| 14 | `G09_Support_Ticket` | `TicketID` | Support issues, priorities, resolution dates and statuses |


### Key Relationships
- `G09_Franchisee` (1) → (N) `G09_Branch` via `FranchiseeID`.
- `G09_Branch` (1) → (N) `G09_Franchise_Agreement` via `BranchID`.
- `G09_Branch` (1) → (N) `G09_Employee`, `G09_Supply_Order`, `G09_Monthly_Sales`, `G09_Quality_Audit` and `G09_Support_Ticket`.
- `G09_Supplier` (1) → (N) `G09_Product` via `SupplierID`.
- `G09_Branch_Inventory` maps `(BranchID, ProductID)` to `G09_Branch` and `G09_Product`.
- `G09_Supply_Order_Item` maps `(OrderID, ProductID)` to `G09_Supply_Order` and `G09_Product`.
- `G09_Inventory_Transaction` references `G09_Branch_Inventory(BranchID, ProductID)` and (for `Received` rows) `G09_Supply_Order_Item(OrderID, ProductID)` and `G09_Supply_Order(OrderID, BranchID)`.
- `G09_Franchise_Agreement` (1) → (N) `G09_Royalty_Payment` via `AgreementID`.


## 5. Views, DML Examples and SQL Queries
- **Views:**
  - `G09_Overdue_Royalties_View`: Lists invoices where `DueDate < CURDATE()` and `AmountPaid < AmountDue`, with computed `BalanceDue`.
  - `G09_Low_Stock_Alert_View`: Lists branch inventory items where `CurrentStock <= ReorderLevel`, with computed `Shortage`.
- **DML Examples:** Includes `INSERT`, `UPDATE` and `DELETE` demonstrations across franchisees, employees, support tickets, branch inventory, quality audits, royalty payments and supply orders.
- **Queries (`Q1`–`Q30`):** Covers filtering (`WHERE`, `LIKE`, `BETWEEN`, `IN`, `IS NULL`, `NOT BETWEEN`, `NOT IN`), `LIMIT`, aggregates (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), `GROUP BY` / `HAVING`, joins (`INNER`, `LEFT`, `RIGHT`, full-outer-style `UNION`), subqueries (`>`, `IN`, `ANY`, `ALL`), set operations (`UNION`, `UNION ALL`) and views.


## 6. Sample Data
All 14 tables are populated with seed data (including 20 franchisees, 20 branches, 22 agreements, 20 employees, 20 suppliers, 20 products, 21 inventory rows, 20 supply orders, 25 order items, 44 inventory transactions, 20 monthly sales records, 20 royalty payments, 20 quality audits and 20 support tickets).


## 7. Technologies Used
- **DBMS:** MySQL
- **Interface:** phpMyAdmin
- **Language:** SQL


## 8. How to Run the Project
1. Open **phpMyAdmin**.
2. Open the **SQL** tab.
3. Paste or import the `.sql` script.
4. Execute the script to create and populate **`CrunchClubDB`**.
5. Select **`CrunchClubDB`** and inspect the tables, views and `Q1`–`Q30` queries.
## 9. Requirements and Compatibility
- MySQL **8.0.16+** recommended (required so `CHECK` constraints are enforced rather than parsed and ignored).
- phpMyAdmin or another MySQL-compatible client with privileges to drop/create databases, tables, views and records.
