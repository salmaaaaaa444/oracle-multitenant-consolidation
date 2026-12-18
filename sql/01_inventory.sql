-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 01: Database Inventory and Compatibility
-- =====================================================

CONNECT / AS SYSDBA;

ALTER SESSION SET CONTAINER = CDB$ROOT;

-- Oracle database version
SELECT banner_full FROM v$version;

-- Database information
SELECT name, cdb, open_mode, log_mode
FROM v$database;

-- Instance information
SELECT instance_name, version, status
FROM v$instance;

-- List pluggable databases
SHOW PDBS;

-- Compatibility verification
SELECT name, value
FROM v$parameter
WHERE name = 'compatible';

-- Character set verification
SELECT parameter, value
FROM nls_database_parameters
WHERE parameter IN (
    'NLS_CHARACTERSET',
    'NLS_NCHAR_CHARACTERSET'
);

-- Available database services
SELECT name, pdb
FROM v$services;

-- Database file locations
SELECT con_id, name
FROM v$datafile
ORDER BY con_id;

-- Connect to source PDB
ALTER SESSION SET CONTAINER = ORCLPDB;

SHOW CON_NAME;

-- Source application users
SELECT username, account_status
FROM dba_users
WHERE username IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
);

-- Source application tables
SELECT owner, table_name
FROM dba_tables
WHERE owner IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
)
ORDER BY owner, table_name;