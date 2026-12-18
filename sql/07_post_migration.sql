-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 07: Post-Migration Validation
-- =====================================================

CONNECT / AS SYSDBA;

SET LINESIZE 200
SET PAGESIZE 100

-- =====================================================
-- SOURCE DATABASE VERIFICATION
-- =====================================================

ALTER SESSION SET CONTAINER = ORCLPDB;

SHOW CON_NAME;

SELECT 'DEPARTMENTS' AS table_name,
       COUNT(*) AS total_rows
FROM hr_app.departments

UNION ALL

SELECT 'EMPLOYEES', COUNT(*)
FROM hr_app.employees

UNION ALL

SELECT 'MACHINES', COUNT(*)
FROM prod_app.machines

UNION ALL

SELECT 'PRODUCTION_ORDERS', COUNT(*)
FROM prod_app.production_orders

UNION ALL

SELECT 'SUPPLIERS', COUNT(*)
FROM stock_app.suppliers

UNION ALL

SELECT 'PRODUCTS', COUNT(*)
FROM stock_app.products;

-- =====================================================
-- HUMAN RESOURCES VALIDATION
-- =====================================================

ALTER SESSION SET CONTAINER = PDB_HR;

SHOW CON_NAME;

SELECT table_name
FROM dba_tables
WHERE owner = 'HR_APP';

SELECT COUNT(*) AS total_departments
FROM hr_app.departments;

SELECT COUNT(*) AS total_employees
FROM hr_app.employees;

SELECT object_name, object_type, status
FROM dba_objects
WHERE owner = 'HR_APP'
AND status = 'INVALID';

SELECT constraint_name, constraint_type, status, validated
FROM dba_constraints
WHERE owner = 'HR_APP';

-- =====================================================
-- PRODUCTION VALIDATION
-- =====================================================

ALTER SESSION SET CONTAINER = PDB_PROD;

SHOW CON_NAME;

SELECT table_name
FROM dba_tables
WHERE owner = 'PROD_APP';

SELECT COUNT(*) AS total_machines
FROM prod_app.machines;

SELECT COUNT(*) AS total_production_orders
FROM prod_app.production_orders;

SELECT object_name, object_type, status
FROM dba_objects
WHERE owner = 'PROD_APP'
AND status = 'INVALID';

SELECT constraint_name, constraint_type, status, validated
FROM dba_constraints
WHERE owner = 'PROD_APP';

-- =====================================================
-- INVENTORY VALIDATION
-- =====================================================

ALTER SESSION SET CONTAINER = PDB_STOCK;

SHOW CON_NAME;

SELECT table_name
FROM dba_tables
WHERE owner = 'STOCK_APP';

SELECT COUNT(*) AS total_suppliers
FROM stock_app.suppliers;

SELECT COUNT(*) AS total_products
FROM stock_app.products;

SELECT object_name, object_type, status
FROM dba_objects
WHERE owner = 'STOCK_APP'
AND status = 'INVALID';

SELECT constraint_name, constraint_type, status, validated
FROM dba_constraints
WHERE owner = 'STOCK_APP';

-- =====================================================
-- GLOBAL PDB VERIFICATION
-- =====================================================

ALTER SESSION SET CONTAINER = CDB$ROOT;

SHOW PDBS;

SELECT name, open_mode, restricted
FROM v$pdbs
ORDER BY con_id;

SELECT con_id, owner, object_type, COUNT(*) AS total
FROM cdb_objects
WHERE owner IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
)
GROUP BY con_id, owner, object_type
ORDER BY con_id, owner, object_type;