-- VIVEK BACHASHANKAR - PL/SQL Developer Personal Project
-- Project: Database Performance Optimization and Reporting System
-- Backend only, no front-end

-- ==============================
-- 1. Table Creation
-- ==============================
CREATE TABLE sales_data (
    sale_id        NUMBER PRIMARY KEY,
    sale_date      DATE,
    customer_name  VARCHAR2(100),
    product_name   VARCHAR2(100),
    quantity       NUMBER,
    price          NUMBER,
    region         VARCHAR2(50)
);

-- ==============================
-- 2. Insert Sample Data
-- ==============================
INSERT INTO sales_data VALUES (1, SYSDATE-1, 'Rahul', 'Laptop', 2, 50000, 'North');
INSERT INTO sales_data VALUES (2, SYSDATE-2, 'Anita', 'Mobile', 1, 20000, 'West');
INSERT INTO sales_data VALUES (3, SYSDATE-3, 'Vikas', 'Tablet', 3, 15000, 'South');
COMMIT;

-- ==============================
-- 3. View for Reporting
-- ==============================
CREATE OR REPLACE VIEW vw_sales_report AS
SELECT
    region,
    COUNT(sale_id) AS total_orders,
    SUM(quantity * price) AS total_sales
FROM sales_data
GROUP BY region;

-- ==============================
-- 4. Procedure: Daily Sales Report
-- ==============================
CREATE OR REPLACE PROCEDURE prc_daily_sales (
    p_date IN DATE
) AS
    v_total NUMBER;
BEGIN
    SELECT SUM(quantity * price)
    INTO v_total
    FROM sales_data
    WHERE TRUNC(sale_date) = TRUNC(p_date);

    DBMS_OUTPUT.PUT_LINE('Total Sales on ' || p_date || ' = ' || NVL(v_total,0));
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No sales found');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- ==============================
-- 5. Function: Total Sales by Region
-- ==============================
CREATE OR REPLACE FUNCTION fn_region_sales (
    p_region IN VARCHAR2
) RETURN NUMBER IS
    v_sales NUMBER;
BEGIN
    SELECT SUM(quantity * price)
    INTO v_sales
    FROM sales_data
    WHERE region = p_region;

    RETURN NVL(v_sales,0);
END;
/

-- ==============================
-- 6. Package: Monthly Report
-- ==============================
CREATE OR REPLACE PACKAGE pkg_sales_report AS
    PROCEDURE prc_monthly_report(p_month IN NUMBER, p_year IN NUMBER);
END pkg_sales_report;
/

CREATE OR REPLACE PACKAGE BODY pkg_sales_report AS
    PROCEDURE prc_monthly_report(p_month IN NUMBER, p_year IN NUMBER) AS
        v_total NUMBER;
    BEGIN
        SELECT SUM(quantity * price)
        INTO v_total
        FROM sales_data
        WHERE EXTRACT(MONTH FROM sale_date) = p_month
          AND EXTRACT(YEAR FROM sale_date) = p_year;

        DBMS_OUTPUT.PUT_LINE('Monthly Sales = ' || NVL(v_total,0));
    END;
END pkg_sales_report;
/

-- ==============================
-- 7. Index for Performance
-- ==============================
CREATE INDEX idx_sales_date ON sales_data(sale_date);

-- ==============================
-- 8. Analytical Query
-- ==============================
SELECT
    region,
    SUM(quantity * price) AS total_sales,
    RANK() OVER (ORDER BY SUM(quantity * price) DESC) AS sales_rank
FROM sales_data
GROUP BY region;

-- ==============================
-- End of Project Code
-- ==============================
