-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 06: Target Users and Data Pump Configuration
-- =====================================================

CONNECT / AS SYSDBA;

SET VERIFY OFF

ACCEPT hr_pwd CHAR PROMPT 'Target HR password: ' HIDE
ACCEPT prod_pwd CHAR PROMPT 'Target PROD password: ' HIDE
ACCEPT stock_pwd CHAR PROMPT 'Target STOCK password: ' HIDE

ACCEPT dump_path CHAR PROMPT 'Data Pump directory path: '

-- =====================================================
-- HUMAN RESOURCES PDB
-- =====================================================

ALTER SESSION SET CONTAINER = PDB_HR;

SHOW CON_NAME;

CREATE USER hr_app
IDENTIFIED BY "&hr_pwd"
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp
QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE
TO hr_app;

CREATE OR REPLACE DIRECTORY migration_dir
AS '&dump_path';

GRANT READ, WRITE ON DIRECTORY migration_dir
TO hr_app;

SELECT username, account_status
FROM dba_users
WHERE username = 'HR_APP';

-- =====================================================
-- PRODUCTION PDB
-- =====================================================

ALTER SESSION SET CONTAINER = PDB_PROD;

SHOW CON_NAME;

CREATE USER prod_app
IDENTIFIED BY "&prod_pwd"
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp
QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE
TO prod_app;

CREATE OR REPLACE DIRECTORY migration_dir
AS '&dump_path';

GRANT READ, WRITE ON DIRECTORY migration_dir
TO prod_app;

SELECT username, account_status
FROM dba_users
WHERE username = 'PROD_APP';

-- =====================================================
-- INVENTORY PDB
-- =====================================================

ALTER SESSION SET CONTAINER = PDB_STOCK;

SHOW CON_NAME;

CREATE USER stock_app
IDENTIFIED BY "&stock_pwd"
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp
QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE
TO stock_app;

CREATE OR REPLACE DIRECTORY migration_dir
AS '&dump_path';

GRANT READ, WRITE ON DIRECTORY migration_dir
TO stock_app;

SELECT username, account_status
FROM dba_users
WHERE username = 'STOCK_APP';

-- =====================================================
-- SOURCE DATA PUMP DIRECTORY
-- =====================================================

ALTER SESSION SET CONTAINER = ORCLPDB;

CREATE OR REPLACE DIRECTORY migration_dir
AS '&dump_path';

GRANT READ, WRITE ON DIRECTORY migration_dir
TO hr_app;

GRANT READ, WRITE ON DIRECTORY migration_dir
TO prod_app;

GRANT READ, WRITE ON DIRECTORY migration_dir
TO stock_app;

UNDEFINE hr_pwd
UNDEFINE prod_pwd
UNDEFINE stock_pwd
UNDEFINE dump_path

-- Return to root container

ALTER SESSION SET CONTAINER = CDB$ROOT;

SHOW PDBS;