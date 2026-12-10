
-- ============================================================
-- SECTION 1: CLEAN PRODUCTS
-- ============================================================

DROP TABLE IF EXISTS clean_products;

CREATE TABLE clean_products AS
SELECT
    TRIM(product_id) AS product_id,
    TRIM(product_name) AS product_name,
    TRIM(category) AS category,
    TRIM(subcategory) AS subcategory,
    TRIM(brand) AS brand,
    TRIM(supplier_id) AS supplier_id,
    unit_cost,
    selling_price,
    product_launch_date,
    TRIM(product_status) AS product_status
FROM raw_products;


-- ============================================================
-- SECTION 2: CLEAN WAREHOUSES
-- ============================================================

DROP TABLE IF EXISTS clean_warehouses;

CREATE TABLE clean_warehouses AS
SELECT
    TRIM(warehouse_id) AS warehouse_id,
    TRIM(warehouse_name) AS warehouse_name,
    TRIM(city) AS city,
    TRIM(region) AS region,
    warehouse_capacity,
    TRIM(warehouse_type) AS warehouse_type
FROM raw_warehouses;


-- ============================================================
-- SECTION 3: CLEAN SUPPLIERS
-- ============================================================

DROP TABLE IF EXISTS clean_suppliers;

CREATE TABLE clean_suppliers AS
SELECT
    TRIM(supplier_id) AS supplier_id,
    TRIM(supplier_name) AS supplier_name,
    TRIM(supplier_region) AS supplier_region,
    standard_lead_time_days,
    minimum_order_quantity
FROM raw_suppliers;


-- ============================================================
-- SECTION 4: CLEAN INVENTORY
-- ============================================================

DROP TABLE IF EXISTS clean_inventory;

CREATE TABLE clean_inventory AS
SELECT
    snapshot_date,
    TRIM(warehouse_id) AS warehouse_id,
    TRIM(product_id) AS product_id,
    opening_stock,
    closing_stock,
    damaged_stock
FROM raw_inventory;


-- ============================================================
-- SECTION 5: CLEAN SALES
-- ============================================================

DROP TABLE IF EXISTS clean_sales;

CREATE TABLE clean_sales AS
SELECT
    TRIM(s.order_id) AS order_id,

    s.order_date,

    TRIM(s.customer_id) AS customer_id,

    TRIM(s.warehouse_id) AS warehouse_id,

    TRIM(s.product_id) AS product_id,

    s.quantity_ordered,

    s.quantity_fulfilled,

    s.quantity_cancelled,

    s.selling_price,

    TRIM(s.order_status) AS order_status,


    -- --------------------------------------------------------
    -- STANDARDIZE WAREHOUSE CODES
    -- --------------------------------------------------------

    CASE
        WHEN TRIM(s.warehouse_id) IN ('WH-DEL01', 'DELHI-HUB')
            THEN 'WH-DEL1'

        WHEN TRIM(s.warehouse_id) IN ('WH-BLR01', 'BLR-HUB')
            THEN 'WH-BLR1'

        WHEN TRIM(s.warehouse_id) = 'WH-BOM01'
            THEN 'WH-BOM1'

        WHEN TRIM(s.warehouse_id) = 'WH-CCU01'
            THEN 'WH-CCU1'

        WHEN TRIM(s.warehouse_id) = 'WH-IXD01'
            THEN 'WH-IXD1'

        WHEN TRIM(s.warehouse_id) = 'WH-GAU01'
            THEN 'WH-GAU1'

        ELSE TRIM(s.warehouse_id)
    END AS clean_warehouse_id,


    -- --------------------------------------------------------
    -- FULFILLED REVENUE
    -- --------------------------------------------------------

    s.quantity_fulfilled * s.selling_price
        AS fulfilled_revenue,


    -- --------------------------------------------------------
    -- LOST SALES REVENUE
    -- --------------------------------------------------------

    s.quantity_cancelled * s.selling_price
        AS lost_sales_revenue,


    -- --------------------------------------------------------
    -- PRODUCT UNIT COST
    -- --------------------------------------------------------

    p.unit_cost,


    -- --------------------------------------------------------
    -- GROSS PROFIT
    -- --------------------------------------------------------

    (s.selling_price - p.unit_cost)
        * s.quantity_fulfilled
        AS gross_profit,


    -- --------------------------------------------------------
    -- LOST GROSS PROFIT
    -- --------------------------------------------------------

    (s.selling_price - p.unit_cost)
        * s.quantity_cancelled
        AS lost_gross_profit,


    -- --------------------------------------------------------
    -- CANCELLATION RATE
    -- --------------------------------------------------------

    CASE
        WHEN s.quantity_ordered = 0
            THEN 0

        ELSE
            s.quantity_cancelled::NUMERIC
            / s.quantity_ordered
    END AS cancellation_rate,


    -- --------------------------------------------------------
    -- FISCAL YEAR
    -- Financial year: April to March
    -- --------------------------------------------------------

    CASE
        WHEN EXTRACT(MONTH FROM s.order_date) >= 4
            THEN
                'FY'
                || (
                    EXTRACT(YEAR FROM s.order_date)::INTEGER + 1
                )

        ELSE
            'FY'
            || EXTRACT(YEAR FROM s.order_date)::INTEGER
    END AS fiscal_year,


    -- --------------------------------------------------------
    -- MONTH NAME
    -- --------------------------------------------------------

    TO_CHAR(s.order_date, 'Mon') AS month_name,


    -- --------------------------------------------------------
    -- CALENDAR YEAR
    -- --------------------------------------------------------

    EXTRACT(YEAR FROM s.order_date)::INTEGER
        AS year_number,


    -- --------------------------------------------------------
    -- PRODUCT CATEGORY
    -- --------------------------------------------------------

    TRIM(p.category) AS category,


    -- --------------------------------------------------------
    -- PRODUCT SUBCATEGORY
    -- --------------------------------------------------------

    TRIM(p.subcategory) AS subcategory


FROM raw_sales s

LEFT JOIN clean_products p
    ON TRIM(s.product_id) = p.product_id;


-- ============================================================
-- SECTION 6: CLEAN PURCHASE ORDERS
-- ============================================================
-- Duplicate purchase orders are removed using purchase_order_id.
-- Expected cleaned rows: 11,758
-- ============================================================

DROP TABLE IF EXISTS clean_purchases;

CREATE TABLE clean_purchases AS
SELECT
    purchase_order_id,
    supplier_id,
    warehouse_id,
    product_id,
    order_date,
    expected_delivery_date,
    actual_delivery_date,
    quantity_ordered,
    quantity_received,
    unit_cost,
    purchase_status

FROM
(
    SELECT
        rp.*,

        ROW_NUMBER() OVER
        (
            PARTITION BY purchase_order_id
            ORDER BY purchase_order_id
        ) AS rn

    FROM raw_purchases rp
) x

WHERE rn = 1;


-- ============================================================
-- SECTION 6.1: STANDARDIZE PURCHASE WAREHOUSE CODES
-- ============================================================

ALTER TABLE clean_purchases
ADD COLUMN clean_warehouse_id VARCHAR(50);


UPDATE clean_purchases

SET clean_warehouse_id =
    CASE

        WHEN TRIM(warehouse_id)
            IN ('WH-DEL01', 'DELHI-HUB')
            THEN 'WH-DEL1'

        WHEN TRIM(warehouse_id)
            IN ('WH-BLR01', 'BLR-HUB')
            THEN 'WH-BLR1'

        WHEN TRIM(warehouse_id)
            = 'WH-BOM01'
            THEN 'WH-BOM1'

        WHEN TRIM(warehouse_id)
            = 'WH-CCU01'
            THEN 'WH-CCU1'

        WHEN TRIM(warehouse_id)
            = 'WH-IXD01'
            THEN 'WH-IXD1'

        WHEN TRIM(warehouse_id)
            = 'WH-GAU01'
            THEN 'WH-GAU1'

        ELSE TRIM(warehouse_id)

    END;


-- ============================================================
-- SECTION 6.2: ADD PROCUREMENT ANALYSIS COLUMNS
-- ============================================================

ALTER TABLE clean_purchases

ADD COLUMN lead_time_days INTEGER,

ADD COLUMN supplier_region VARCHAR(100),

ADD COLUMN supplier_type VARCHAR(50),

ADD COLUMN minimum_order_quantity INTEGER,

ADD COLUMN moq_multiple NUMERIC(12,2);


-- ============================================================
-- SECTION 6.3: CALCULATE ACTUAL LEAD TIME
-- ============================================================
-- If actual delivery date is missing, lead time remains NULL.
-- We do NOT impute missing delivery dates.
-- ============================================================

UPDATE clean_purchases

SET lead_time_days =

    CASE

        WHEN actual_delivery_date IS NULL
            THEN NULL

        ELSE
            actual_delivery_date - order_date

    END;


-- ============================================================
-- SECTION 6.4: ADD SUPPLIER INFORMATION
-- ============================================================

UPDATE clean_purchases cp

SET
    supplier_region = s.supplier_region,

    minimum_order_quantity =
        s.minimum_order_quantity

FROM clean_suppliers s

WHERE cp.supplier_id = s.supplier_id;


-- ============================================================
-- SECTION 6.5: CLASSIFY SUPPLIER TYPE
-- ============================================================

UPDATE clean_purchases

SET supplier_type =

    CASE

        WHEN supplier_region ILIKE '%International%'
            THEN 'International'

        ELSE 'Domestic'

    END;


-- ============================================================
-- SECTION 6.6: CALCULATE MOQ MULTIPLE
-- ============================================================
-- MOQ Multiple = Quantity Ordered / Minimum Order Quantity
-- ============================================================

UPDATE clean_purchases

SET moq_multiple =

    CASE

        WHEN minimum_order_quantity IS NULL
            OR minimum_order_quantity = 0

            THEN NULL

        ELSE
            quantity_ordered::NUMERIC
            / minimum_order_quantity

    END;


-- ============================================================
-- SECTION 7: CLEAN STOCKOUT EVENTS
-- ============================================================

DROP TABLE IF EXISTS clean_stockouts;

CREATE TABLE clean_stockouts AS

SELECT

    TRIM(so.stockout_id)
        AS stockout_id,

    TRIM(so.product_id)
        AS product_id,

    TRIM(so.warehouse_id)
        AS warehouse_id,

    so.stockout_start,

    so.stockout_end,

    so.estimated_demand_lost,

    so.order_count_affected,

    so.stockout_reason,


    -- --------------------------------------------------------
    -- STANDARDIZE WAREHOUSE CODE
    -- --------------------------------------------------------

    CASE

        WHEN TRIM(so.warehouse_id)
            IN ('WH-DEL01', 'DELHI-HUB')
            THEN 'WH-DEL1'

        WHEN TRIM(so.warehouse_id)
            IN ('WH-BLR01', 'BLR-HUB')
            THEN 'WH-BLR1'

        WHEN TRIM(so.warehouse_id)
            = 'WH-BOM01'
            THEN 'WH-BOM1'

        WHEN TRIM(so.warehouse_id)
            = 'WH-CCU01'
            THEN 'WH-CCU1'

        WHEN TRIM(so.warehouse_id)
            = 'WH-IXD01'
            THEN 'WH-IXD1'

        WHEN TRIM(so.warehouse_id)
            = 'WH-GAU01'
            THEN 'WH-GAU1'

        ELSE TRIM(so.warehouse_id)

    END AS clean_warehouse_id,


    -- --------------------------------------------------------
    -- CLEAN STOCKOUT REASON
    -- --------------------------------------------------------

    CASE

        WHEN so.stockout_reason IS NULL
            OR TRIM(so.stockout_reason) = ''

            THEN 'Not Provided'

        ELSE
            TRIM(so.stockout_reason)

    END AS stockout_reason_clean,


    -- --------------------------------------------------------
    -- SUPPLIER ID FROM PRODUCT MASTER
    -- --------------------------------------------------------

    p.supplier_id,


    -- --------------------------------------------------------
    -- SUPPLIER REGION
    -- --------------------------------------------------------

    s.supplier_region,


    -- --------------------------------------------------------
    -- SUPPLIER TYPE
    -- --------------------------------------------------------

    CASE

        WHEN s.supplier_region ILIKE '%International%'
            THEN 'International'

        ELSE 'Domestic'

    END AS supplier_type,


    -- --------------------------------------------------------
    -- PRODUCT CATEGORY
    -- --------------------------------------------------------

    TRIM(p.category)
        AS category,


    -- --------------------------------------------------------
    -- SELLING PRICE
    -- --------------------------------------------------------

    p.selling_price,


    -- --------------------------------------------------------
    -- UNIT COST
    -- --------------------------------------------------------

    p.unit_cost,


    -- --------------------------------------------------------
    -- MARGIN PER UNIT
    -- --------------------------------------------------------

    p.selling_price - p.unit_cost
        AS margin_per_unit,


    -- --------------------------------------------------------
    -- LOST GROSS MARGIN
    -- --------------------------------------------------------

    so.estimated_demand_lost
        * (p.selling_price - p.unit_cost)
        AS lost_gross_margin


FROM raw_stockouts so


LEFT JOIN clean_products p

    ON TRIM(so.product_id) = p.product_id


LEFT JOIN clean_suppliers s

    ON p.supplier_id = s.supplier_id;


-- ============================================================
-- SECTION 8: DATA CLEANING VALIDATION
-- ============================================================
-- These queries verify that the cleaned tables were created
-- correctly.
-- ============================================================


-- ------------------------------------------------------------
-- 8.1 CHECK ROW COUNTS
-- ------------------------------------------------------------

SELECT
    'clean_products' AS table_name,
    COUNT(*) AS row_count
FROM clean_products

UNION ALL

SELECT
    'clean_warehouses',
    COUNT(*)
FROM clean_warehouses

UNION ALL

SELECT
    'clean_suppliers',
    COUNT(*)
FROM clean_suppliers

UNION ALL

SELECT
    'clean_inventory',
    COUNT(*)
FROM clean_inventory

UNION ALL

SELECT
    'clean_sales',
    COUNT(*)
FROM clean_sales

UNION ALL

SELECT
    'clean_purchases',
    COUNT(*)
FROM clean_purchases

UNION ALL

SELECT
    'clean_stockouts',
    COUNT(*)
FROM clean_stockouts;


-- ------------------------------------------------------------
-- 8.2 CHECK PURCHASE DUPLICATES
-- ------------------------------------------------------------
-- Expected duplicate rows in raw data: 120
-- Expected cleaned purchase rows: 11,758
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS duplicate_purchase_order_ids

FROM
(
    SELECT
        purchase_order_id

    FROM raw_purchases

    GROUP BY purchase_order_id

    HAVING COUNT(*) > 1
) d;


-- ------------------------------------------------------------
-- 8.3 CHECK MISSING PURCHASE DELIVERY DATES
-- ------------------------------------------------------------

SELECT

    COUNT(*) FILTER
    (
        WHERE expected_delivery_date IS NULL
    ) AS missing_expected_delivery_dates,

    COUNT(*) FILTER
    (
        WHERE actual_delivery_date IS NULL
    ) AS missing_actual_delivery_dates

FROM clean_purchases;


-- ------------------------------------------------------------
-- 8.4 CHECK STOCKOUT EVENTS
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_stockout_events
FROM clean_stockouts;


-- ------------------------------------------------------------
-- 8.5 CHECK MISSING STOCKOUT REASONS
-- ------------------------------------------------------------

SELECT
    stockout_reason_clean,
    COUNT(*) AS event_count

FROM clean_stockouts

GROUP BY stockout_reason_clean

ORDER BY event_count DESC;


-- ------------------------------------------------------------
-- 8.6 CHECK WAREHOUSE CODE STANDARDIZATION
-- ------------------------------------------------------------

SELECT DISTINCT
    warehouse_id,
    clean_warehouse_id

FROM clean_sales

ORDER BY warehouse_id;


-- ------------------------------------------------------------
-- 8.7 CHECK PURCHASE WAREHOUSE STANDARDIZATION
-- ------------------------------------------------------------

SELECT DISTINCT
    warehouse_id,
    clean_warehouse_id

FROM clean_purchases

ORDER BY warehouse_id;


-- ------------------------------------------------------------
-- 8.8 CHECK STOCKOUT WAREHOUSE STANDARDIZATION
-- ------------------------------------------------------------

SELECT DISTINCT
    warehouse_id,
    clean_warehouse_id

FROM clean_stockouts

ORDER BY warehouse_id;


-- ------------------------------------------------------------
-- 8.9 CHECK SUPPLIER TYPES
-- ------------------------------------------------------------

SELECT
    supplier_type,
    COUNT(*) AS purchase_order_count

FROM clean_purchases

GROUP BY supplier_type

ORDER BY supplier_type;


-- ------------------------------------------------------------
-- 8.10 CHECK STOCKOUTS BY SUPPLIER TYPE
-- ------------------------------------------------------------

SELECT
    supplier_type,
    COUNT(*) AS stockout_event_count

FROM clean_stockouts

GROUP BY supplier_type

ORDER BY supplier_type;


-- ------------------------------------------------------------
-- 8.11 CHECK MISSING PRODUCT MATCHES IN SALES
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS sales_without_product_match

FROM clean_sales

WHERE category IS NULL;


-- ------------------------------------------------------------
-- 8.12 CHECK MISSING PRODUCT MATCHES IN STOCKOUTS
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS stockouts_without_product_match

FROM clean_stockouts

WHERE category IS NULL;


-- ------------------------------------------------------------
-- 8.13 CHECK TOTAL STOCKOUT LOST GROSS MARGIN
-- ------------------------------------------------------------

SELECT
    SUM(lost_gross_margin) AS total_lost_gross_margin

FROM clean_stockouts;


-- ------------------------------------------------------------
-- 8.14 CHECK PURCHASE LEAD TIME
-- ------------------------------------------------------------

SELECT
    supplier_type,

    COUNT(*) AS purchase_orders,

    ROUND(
        AVG(lead_time_days),
        2
    ) AS average_lead_time_days,

    ROUND(
        STDDEV_SAMP(lead_time_days),
        2
    ) AS lead_time_std_dev

FROM clean_purchases

WHERE lead_time_days IS NOT NULL

GROUP BY supplier_type

ORDER BY supplier_type;


-- ------------------------------------------------------------
-- 8.15 CHECK MOQ MULTIPLE
-- ------------------------------------------------------------

SELECT

    supplier_type,

    ROUND(
        AVG(moq_multiple),
        2
    ) AS average_moq_multiple

FROM clean_purchases

WHERE moq_multiple IS NOT NULL

GROUP BY supplier_type

ORDER BY supplier_type;


-- ============================================================
-- END OF 01_Data_Cleaning.sql
-- ============================================================