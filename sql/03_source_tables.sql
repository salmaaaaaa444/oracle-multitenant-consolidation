-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 03: Source Application Tables
-- Reconstructed reference schema
-- =====================================================

CONNECT / AS SYSDBA;

ALTER SESSION SET CONTAINER = ORCLPDB;

-- =====================================================
-- HUMAN RESOURCES APPLICATION
-- =====================================================

CREATE TABLE hr_app.departments (
    department_id NUMBER PRIMARY KEY,
    department_name VARCHAR2(100) NOT NULL
);

CREATE TABLE hr_app.employees (
    employee_id NUMBER PRIMARY KEY,
    first_name VARCHAR2(100) NOT NULL,
    last_name VARCHAR2(100) NOT NULL,
    salary NUMBER(10,2),
    department_id NUMBER NOT NULL,

    CONSTRAINT fk_employee_department
        FOREIGN KEY (department_id)
        REFERENCES hr_app.departments(department_id)
);

-- =====================================================
-- PRODUCTION APPLICATION
-- =====================================================

CREATE TABLE prod_app.machines (
    machine_id NUMBER PRIMARY KEY,
    machine_name VARCHAR2(100) NOT NULL,
    status VARCHAR2(30)
);

CREATE TABLE prod_app.production_orders (
    order_id NUMBER PRIMARY KEY,
    machine_id NUMBER NOT NULL,
    quantity NUMBER,
    order_date DATE,
    status VARCHAR2(30),

    CONSTRAINT fk_order_machine
        FOREIGN KEY (machine_id)
        REFERENCES prod_app.machines(machine_id)
);

-- =====================================================
-- INVENTORY APPLICATION
-- =====================================================

CREATE TABLE stock_app.suppliers (
    supplier_id NUMBER PRIMARY KEY,
    supplier_name VARCHAR2(100) NOT NULL,
    contact VARCHAR2(100)
);

CREATE TABLE stock_app.products (
    product_id NUMBER PRIMARY KEY,
    product_name VARCHAR2(100) NOT NULL,
    quantity NUMBER,
    unit_price NUMBER(10,2),
    supplier_id NUMBER NOT NULL,

    CONSTRAINT fk_product_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES stock_app.suppliers(supplier_id)
);

-- =====================================================
-- TABLE VERIFICATION
-- =====================================================

SELECT owner, table_name
FROM dba_tables
WHERE owner IN (
    'HR_APP',
    'PROD_APP',
    'STOCK_APP'
)
ORDER BY owner, table_name;