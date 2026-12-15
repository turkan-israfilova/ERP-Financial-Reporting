# ERP Financial Reporting System

## 1. Project Overview

The ERP Financial Reporting System is an Oracle Database project designed to manage, process, and analyze financial data across General Ledger (GL), Accounts Payable (AP), and Accounts Receivable (AR) modules.

The project demonstrates the practical application of Oracle SQL and PL/SQL in an ERP-style financial environment.

## 2. Business Requirements

The system implements the following financial business rules:

- Only posted journal entries are included in financial reports.
- Posted journal entries must have balanced debit and credit amounts.
- Accounts Payable outstanding balance is calculated as invoice amount minus paid amount.
- Accounts Receivable outstanding balance is calculated as invoice amount minus received amount.
- Net financial movement is calculated as debit minus credit.

## 3. Database Schema

The database consists of seven main tables:

| Module | Tables |
|---|---|
| General Ledger | GL_ACCOUNTS, GL_JE_HEADERS, GL_JE_LINES |
| Accounts Payable | AP_SUPPLIERS, AP_INVOICES_ALL |
| Accounts Receivable | AR_CUSTOMERS, AR_INVOICES_ALL |

## 4. Technologies Used

- Oracle Database
- Oracle SQL
- PL/SQL
- Oracle SQL Developer

## 5. Implemented Features

### SQL and PL/SQL
- Complex SQL queries and joins
- Subqueries
- Analytical functions: RANK, DENSE_RANK, ROW_NUMBER
- Aggregate analytical functions using OVER and PARTITION BY
- Stored procedures and functions
- Database triggers
- PL/SQL packages
- Views and Materialized Views

### Financial Reporting
- General Ledger Report
- Trial Balance
- Journal Entry Report
- Ledger Summary
- Accounts Payable Analysis
- Accounts Receivable Analysis
- Outstanding Payments Analysis

### Performance Optimization
- Database indexing
- EXPLAIN PLAN
- Execution plan analysis
- Query performance evaluation

### Automation
- DBMS_SCHEDULER jobs
- Automated materialized view refresh
- Scheduled monitoring and logging operations

## 6. Project Structure

```text
ERP-Financial-Reporting/
├── README.md
├── sql/
│   ├── 01_table_scripts.sql
│   ├── 02_insert_scripts.sql
│   ├── 03_report_queries.sql
│   ├── 04_analytic_functions.sql
│   ├── 05_procedures.sql
│   ├── 06_functions.sql
│   ├── 07_triggers.sql
│   ├── 08_packages.sql
│   ├── 09_views.sql
│   ├── 10_scheduler_jobs.sql
│   └── 11_indexes_performance_analysis.sql
└── documentation/
    └── project_documentation.md
```

## 7. Execution Order

Execute the SQL scripts in the following order:

1. Table creation
2. Data insertion
3. Report queries and analytical functions
4. Procedures and functions
5. Triggers
6. Packages
7. Views and Materialized Views
8. Scheduler jobs
9. Indexes and performance analysis

Note: Review database privileges and required Oracle permissions before executing scheduler jobs and other administrative operations.

## 8. Project Objectives

- Apply SQL and PL/SQL concepts in a practical ERP scenario.
- Implement financial business rules.
- Develop financial reports and analytical queries.
- Ensure data integrity through database constraints and triggers.
- Improve database performance through indexing and execution plan analysis.
- Automate database operations using DBMS_SCHEDULER.

## 9. Author

Oracle SQL & PL/SQL Project
