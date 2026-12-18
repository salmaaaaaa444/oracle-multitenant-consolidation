-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 08: Security and Application Isolation Tests
-- =====================================================

SET LINESIZE 200
SET PAGESIZE 100

WHENEVER SQLERROR CONTINUE

-- =====================================================
-- TEST 1: HUMAN RESOURCES APPLICATION
-- =====================================================

PROMPT Connecting to PDB_HR

CONNECT hr_app@localhost:1522/pdb_hr

SHOW USER;
SHOW CON_NAME;

PROMPT Expected result: ACCESS GRANTED

SELECT COUNT(*) FROM hr_app.employees;

PROMPT Expected result: ACCESS DENIED

SELECT COUNT(*) FROM prod_app.machines;

SELECT COUNT(*) FROM stock_app.products;

-- =====================================================
-- TEST 2: PRODUCTION APPLICATION
-- =====================================================

PROMPT Connecting to PDB_PROD

CONNECT prod_app@localhost:1522/pdb_prod

SHOW USER;
SHOW CON_NAME;

PROMPT Expected result: ACCESS GRANTED

SELECT COUNT(*) FROM prod_app.machines;

PROMPT Expected result: ACCESS DENIED

SELECT COUNT(*) FROM hr_app.employees;

SELECT COUNT(*) FROM stock_app.products;

-- =====================================================
-- TEST 3: INVENTORY APPLICATION
-- =====================================================

PROMPT Connecting to PDB_STOCK

CONNECT stock_app@localhost:1522/pdb_stock

SHOW USER;
SHOW CON_NAME;

PROMPT Expected result: ACCESS GRANTED

SELECT COUNT(*) FROM stock_app.products;

PROMPT Expected result: ACCESS DENIED

SELECT COUNT(*) FROM hr_app.employees;

SELECT COUNT(*) FROM prod_app.machines;

-- =====================================================
-- TEST 4: ADMINISTRATIVE SECURITY VERIFICATION
-- =====================================================

CONNECT / AS SYSDBA;

ALTER SESSION SET CONTAINER = CDB$ROOT;

-- Verify local application users

SELECT con_id, username, common, account_status
FROM cdb_users
WHERE username IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
)
ORDER BY con_id, username;

-- Verify system privileges

SELECT con_id, grantee, privilege
FROM cdb_sys_privs
WHERE grantee IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
)
ORDER BY con_id, grantee, privilege;

-- Verify assigned roles

SELECT con_id, grantee, granted_role
FROM cdb_role_privs
WHERE grantee IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
);

-- Inspect database links

SELECT con_id, owner, db_link, host
FROM cdb_db_links;

PROMPT Security verification completed.