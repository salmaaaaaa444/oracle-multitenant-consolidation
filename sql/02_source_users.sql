-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 02: Source Application Users
-- =====================================================

CONNECT / AS SYSDBA;

ALTER SESSION SET CONTAINER = ORCLPDB;

SHOW CON_NAME;

SET VERIFY OFF

ACCEPT hr_pwd CHAR PROMPT 'HR password: ' HIDE
ACCEPT prod_pwd CHAR PROMPT 'PROD password: ' HIDE
ACCEPT stock_pwd CHAR PROMPT 'STOCK password: ' HIDE

-- Human Resources user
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

-- Production user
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

-- Inventory user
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

UNDEFINE hr_pwd
UNDEFINE prod_pwd
UNDEFINE stock_pwd

-- Verify created users
SELECT username, account_status, default_tablespace
FROM dba_users
WHERE username IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
);