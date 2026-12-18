-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 05: Target PDB Creation
-- Run only during a new deployment
-- =====================================================

CONNECT / AS SYSDBA;

ALTER SESSION SET CONTAINER = CDB$ROOT;

SHOW CON_NAME;

-- Verify seed database file locations

SELECT name
FROM v$datafile
WHERE con_id = 2;

SET VERIFY OFF

ACCEPT seed_path CHAR PROMPT 'PDB seed directory: '
ACCEPT hr_path CHAR PROMPT 'PDB_HR directory: '
ACCEPT prod_path CHAR PROMPT 'PDB_PROD directory: '
ACCEPT stock_path CHAR PROMPT 'PDB_STOCK directory: '

ACCEPT hr_admin_pwd CHAR PROMPT 'HR admin password: ' HIDE
ACCEPT prod_admin_pwd CHAR PROMPT 'PROD admin password: ' HIDE
ACCEPT stock_admin_pwd CHAR PROMPT 'STOCK admin password: ' HIDE

-- =====================================================
-- CREATE HUMAN RESOURCES PDB
-- =====================================================

CREATE PLUGGABLE DATABASE PDB_HR
ADMIN USER pdb_hr_admin
IDENTIFIED BY "&hr_admin_pwd"
FILE_NAME_CONVERT = (
    '&seed_path',
    '&hr_path'
);

-- =====================================================
-- CREATE PRODUCTION PDB
-- =====================================================

CREATE PLUGGABLE DATABASE PDB_PROD
ADMIN USER pdb_prod_admin
IDENTIFIED BY "&prod_admin_pwd"
FILE_NAME_CONVERT = (
    '&seed_path',
    '&prod_path'
);

-- =====================================================
-- CREATE INVENTORY PDB
-- =====================================================

CREATE PLUGGABLE DATABASE PDB_STOCK
ADMIN USER pdb_stock_admin
IDENTIFIED BY "&stock_admin_pwd"
FILE_NAME_CONVERT = (
    '&seed_path',
    '&stock_path'
);

UNDEFINE hr_admin_pwd
UNDEFINE prod_admin_pwd
UNDEFINE stock_admin_pwd

-- Open target PDBs

ALTER PLUGGABLE DATABASE PDB_HR OPEN;

ALTER PLUGGABLE DATABASE PDB_PROD OPEN;

ALTER PLUGGABLE DATABASE PDB_STOCK OPEN;

-- Preserve PDB open states

ALTER PLUGGABLE DATABASE PDB_HR SAVE STATE;

ALTER PLUGGABLE DATABASE PDB_PROD SAVE STATE;

ALTER PLUGGABLE DATABASE PDB_STOCK SAVE STATE;

-- Register services with the listener

ALTER SYSTEM REGISTER;

-- Verify target architecture

SHOW PDBS;

SELECT name, pdb
FROM v$services
ORDER BY pdb;