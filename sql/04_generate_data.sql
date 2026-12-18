-- =====================================================
-- Project 18: Oracle Multitenant Consolidation
-- Step 04: Synthetic Data Generation
-- Reference dataset: 9155 records
-- Run only on newly created, empty tables
-- =====================================================

CONNECT / AS SYSDBA;

ALTER SESSION SET CONTAINER = ORCLPDB;

-- =====================================================
-- HUMAN RESOURCES DATA
-- =====================================================

-- Generate 5 departments

INSERT INTO hr_app.departments
VALUES (1, 'Human Resources');

INSERT INTO hr_app.departments
VALUES (2, 'Production');

INSERT INTO hr_app.departments
VALUES (3, 'Inventory');

INSERT INTO hr_app.departments
VALUES (4, 'Finance');

INSERT INTO hr_app.departments
VALUES (5, 'Maintenance');

-- Generate 1000 employees

BEGIN
    FOR i IN 1..1000 LOOP

        INSERT INTO hr_app.employees (
            employee_id,
            first_name,
            last_name,
            salary,
            department_id
        )
        VALUES (
            i,
            'FirstName_' || i,
            'LastName_' || i,
            ROUND(DBMS_RANDOM.VALUE(3000, 15000), 2),
            MOD(i - 1, 5) + 1
        );

    END LOOP;
END;
/

COMMIT;

-- =====================================================
-- PRODUCTION DATA
-- =====================================================

-- Generate 50 machines

BEGIN
    FOR i IN 1..50 LOOP

        INSERT INTO prod_app.machines (
            machine_id,
            machine_name,
            status
        )
        VALUES (
            i,
            'Machine_' || i,
            CASE
                WHEN MOD(i, 5) = 0 THEN 'MAINTENANCE'
                ELSE 'ACTIVE'
            END
        );

    END LOOP;
END;
/

-- Generate 5000 production orders

BEGIN
    FOR i IN 1..5000 LOOP

        INSERT INTO prod_app.production_orders (
            order_id,
            machine_id,
            quantity,
            order_date,
            status
        )
        VALUES (
            i,
            MOD(i - 1, 50) + 1,
            TRUNC(DBMS_RANDOM.VALUE(10, 1000)),
            TRUNC(SYSDATE) - MOD(i, 365),
            CASE MOD(i, 3)
                WHEN 0 THEN 'COMPLETED'
                WHEN 1 THEN 'IN_PROGRESS'
                ELSE 'PENDING'
            END
        );

    END LOOP;
END;
/

COMMIT;

-- =====================================================
-- INVENTORY DATA
-- =====================================================

-- Generate 100 suppliers

BEGIN
    FOR i IN 1..100 LOOP

        INSERT INTO stock_app.suppliers (
            supplier_id,
            supplier_name,
            contact
        )
        VALUES (
            i,
            'Supplier_' || i,
            'supplier' || i || '@example.com'
        );

    END LOOP;
END;
/

-- Generate 3000 products

BEGIN
    FOR i IN 1..3000 LOOP

        INSERT INTO stock_app.products (
            product_id,
            product_name,
            quantity,
            unit_price,
            supplier_id
        )
        VALUES (
            i,
            'Product_' || i,
            TRUNC(DBMS_RANDOM.VALUE(0, 5000)),
            ROUND(DBMS_RANDOM.VALUE(10, 1000), 2),
            MOD(i - 1, 100) + 1
        );

    END LOOP;
END;
/

COMMIT;

-- =====================================================
-- SOURCE DATA VERIFICATION
-- =====================================================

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