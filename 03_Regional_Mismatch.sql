
SELECT

    MIN(order_date) AS analysis_start_date,

    MAX(order_date) AS analysis_end_date,

    (
        MAX(order_date)
        - MIN(order_date)
        + 1
    ) AS analysis_days

FROM clean_sales;

-- ============================================================
-- SECTION 2: AVERAGE LAPTOP CLOSING INVENTORY
-- ============================================================

SELECT

    ci.warehouse_id,

    ROUND(
        AVG(ci.closing_stock),
        2
    ) AS average_closing_stock

FROM clean_inventory ci

INNER JOIN clean_products cp

    ON ci.product_id = cp.product_id

WHERE cp.category = 'Laptops'

GROUP BY ci.warehouse_id

ORDER BY average_closing_stock DESC;

-- ============================================================
-- SECTION 3: LAPTOP FULFILLED QUANTITY BY WAREHOUSE
-- ============================================================

SELECT

    clean_warehouse_id,

    SUM(quantity_fulfilled)
        AS total_fulfilled_quantity

FROM clean_sales

WHERE category = 'Laptops'

GROUP BY clean_warehouse_id

ORDER BY total_fulfilled_quantity DESC;

-- ============================================================
-- SECTION 4: AVERAGE DAILY LAPTOP DEMAND
-- ============================================================

WITH analysis_period AS
(
    SELECT

        MIN(order_date) AS start_date,

        MAX(order_date) AS end_date,

        (
            MAX(order_date)
            - MIN(order_date)
            + 1
        ) AS analysis_days

    FROM clean_sales
)

SELECT

    cs.clean_warehouse_id,

    SUM(cs.quantity_fulfilled)
        AS total_fulfilled_quantity,

    ROUND(
        SUM(cs.quantity_fulfilled)::NUMERIC
        /
        NULLIF(ap.analysis_days, 0),
        2
    ) AS average_daily_demand

FROM clean_sales cs

CROSS JOIN analysis_period ap

WHERE cs.category = 'Laptops'

GROUP BY
    cs.clean_warehouse_id,
    ap.analysis_days

ORDER BY average_daily_demand DESC;

-- ============================================================
-- SECTION 5: DAYS OF INVENTORY (DOI)
-- ============================================================

WITH analysis_period AS
(
    SELECT

        MIN(order_date) AS start_date,

        MAX(order_date) AS end_date,

        (
            MAX(order_date)
            - MIN(order_date)
            + 1
        ) AS analysis_days

    FROM clean_sales
),

inventory_summary AS
(
    SELECT

        ci.warehouse_id,

        AVG(ci.closing_stock)
            AS average_closing_stock

    FROM clean_inventory ci

    INNER JOIN clean_products cp

        ON ci.product_id = cp.product_id

    WHERE cp.category = 'Laptops'

    GROUP BY ci.warehouse_id
),

sales_summary AS
(
    SELECT

        cs.clean_warehouse_id,

        SUM(cs.quantity_fulfilled)
            AS total_fulfilled_quantity

    FROM clean_sales cs

    WHERE cs.category = 'Laptops'

    GROUP BY cs.clean_warehouse_id
)

SELECT

    i.warehouse_id,

    ROUND(
        i.average_closing_stock,
        2
    ) AS average_closing_stock,

    s.total_fulfilled_quantity,

    ROUND(
        s.total_fulfilled_quantity::NUMERIC
        /
        NULLIF(ap.analysis_days, 0),
        2
    ) AS average_daily_demand,

    ROUND(
        i.average_closing_stock
        /
        NULLIF(
            s.total_fulfilled_quantity::NUMERIC
            /
            NULLIF(ap.analysis_days, 0),
            0
        ),
        2
    ) AS days_of_inventory

FROM inventory_summary i

INNER JOIN sales_summary s

    ON i.warehouse_id = s.clean_warehouse_id

CROSS JOIN analysis_period ap

ORDER BY days_of_inventory DESC;

SELECT
    clean_warehouse_id,
    SUM(quantity_ordered) AS total_quantity_ordered,
    SUM(quantity_cancelled) AS total_quantity_cancelled,
    ROUND(
        SUM(quantity_cancelled)::NUMERIC
        / NULLIF(SUM(quantity_ordered), 0) * 100,
        2
    ) AS cancellation_rate_percentage
FROM clean_sales
GROUP BY clean_warehouse_id
ORDER BY cancellation_rate_percentage DESC;

-- ============================================================
-- STEP 6: LAPTOP CANCELLATION RATE
-- DELHI VS BENGALURU
-- ============================================================

SELECT
    CASE
        WHEN clean_warehouse_id = 'WH-DEL1'
            THEN 'Delhi'
        WHEN clean_warehouse_id = 'WH-BLR1'
            THEN 'Bengaluru'
        ELSE clean_warehouse_id
    END AS warehouse,

    SUM(quantity_ordered) AS total_quantity_ordered,

    SUM(quantity_cancelled) AS total_quantity_cancelled,

    ROUND(
        SUM(quantity_cancelled)::NUMERIC
        / NULLIF(SUM(quantity_ordered), 0) * 100,
        2
    ) AS cancellation_rate_percentage

FROM clean_sales

WHERE category = 'Laptops'
  AND clean_warehouse_id IN ('WH-DEL1', 'WH-BLR1')

GROUP BY clean_warehouse_id

ORDER BY clean_warehouse_id;

-- ============================================================
-- STEP 7: LOST SALES REVENUE BY WAREHOUSE
-- ============================================================

SELECT
    clean_warehouse_id,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue

FROM clean_sales

GROUP BY clean_warehouse_id

ORDER BY lost_sales_revenue DESC;

-- ============================================================
-- STEP 8: LAPTOP LOST SALES REVENUE
-- DELHI VS BENGALURU
-- ============================================================

SELECT
    CASE
        WHEN clean_warehouse_id = 'WH-DEL1'
            THEN 'Delhi'
        WHEN clean_warehouse_id = 'WH-BLR1'
            THEN 'Bengaluru'
        ELSE clean_warehouse_id
    END AS warehouse,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales

WHERE category = 'Laptops'
  AND clean_warehouse_id IN ('WH-DEL1', 'WH-BLR1')

GROUP BY clean_warehouse_id

ORDER BY lost_sales_revenue DESC;

-- ============================================================
-- STEP 9: DELHI VS BENGALURU LAPTOP COMPARISON
-- ============================================================

WITH inventory_summary AS
(
    SELECT
        ci.warehouse_id,

        AVG(ci.closing_stock) AS average_closing_stock

    FROM clean_inventory ci

    INNER JOIN clean_products cp
        ON ci.product_id = cp.product_id

    WHERE TRIM(cp.category) = 'Laptops'

    GROUP BY ci.warehouse_id
),

sales_summary AS
(
    SELECT
        cs.clean_warehouse_id,

        SUM(cs.quantity_ordered) AS quantity_ordered,

        SUM(cs.quantity_fulfilled) AS quantity_fulfilled,

        SUM(cs.quantity_cancelled) AS quantity_cancelled,

        SUM(cs.lost_sales_revenue) AS lost_sales_revenue,

        SUM(cs.lost_gross_profit) AS lost_gross_profit

    FROM clean_sales cs

    WHERE cs.category = 'Laptops'
      AND cs.clean_warehouse_id IN ('WH-DEL1','WH-BLR1')

    GROUP BY cs.clean_warehouse_id
),

analysis_period AS
(
    SELECT
        MIN(order_date) AS start_date,

        MAX(order_date) AS end_date,

        MAX(order_date)
        - MIN(order_date)
        + 1 AS analysis_days

    FROM clean_sales
)

SELECT

    CASE
        WHEN i.warehouse_id = 'WH-DEL1'
            THEN 'Delhi'

        WHEN i.warehouse_id = 'WH-BLR1'
            THEN 'Bengaluru'

        ELSE i.warehouse_id
    END AS warehouse,

    ROUND(
        i.average_closing_stock,
        2
    ) AS average_closing_stock,

    s.quantity_ordered,

    s.quantity_fulfilled,

    s.quantity_cancelled,

    ROUND(
        s.quantity_fulfilled::NUMERIC
        / NULLIF(ap.analysis_days,0),
        2
    ) AS average_daily_demand,

    ROUND(
        i.average_closing_stock
        /
        NULLIF(
            s.quantity_fulfilled::NUMERIC
            / NULLIF(ap.analysis_days,0),
            0
        ),
        2
    ) AS days_of_inventory,

    ROUND(
        s.quantity_cancelled::NUMERIC
        / NULLIF(s.quantity_ordered,0) * 100,
        2
    ) AS cancellation_rate_percentage,

    ROUND(
        s.lost_sales_revenue,
        2
    ) AS lost_sales_revenue,

    ROUND(
        s.lost_gross_profit,
        2
    ) AS lost_gross_profit

FROM inventory_summary i

INNER JOIN sales_summary s
    ON i.warehouse_id = s.clean_warehouse_id

CROSS JOIN analysis_period ap

ORDER BY warehouse;

-- ============================================================
-- STEP 10: SMART HOME PERFORMANCE BY WAREHOUSE
-- ============================================================

SELECT
    clean_warehouse_id,

    SUM(quantity_ordered) AS quantity_ordered,

    SUM(quantity_fulfilled) AS quantity_fulfilled,

    SUM(quantity_cancelled) AS quantity_cancelled,

    ROUND(
        SUM(quantity_cancelled)::NUMERIC
        / NULLIF(SUM(quantity_ordered),0) * 100,
        2
    ) AS cancellation_rate_percentage,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales

WHERE category = 'Smart Home Devices'

GROUP BY clean_warehouse_id

ORDER BY lost_sales_revenue DESC;

-- ============================================================
-- STEP 11: SMART HOME - DELHI VS BENGALURU
-- ============================================================

SELECT
    CASE
        WHEN clean_warehouse_id = 'WH-DEL1'
            THEN 'Delhi'

        WHEN clean_warehouse_id = 'WH-BLR1'
            THEN 'Bengaluru'

        ELSE clean_warehouse_id
    END AS warehouse,

    SUM(quantity_ordered) AS quantity_ordered,

    SUM(quantity_fulfilled) AS quantity_fulfilled,

    SUM(quantity_cancelled) AS quantity_cancelled,

    ROUND(
        SUM(quantity_cancelled)::NUMERIC
        / NULLIF(SUM(quantity_ordered),0) * 100,
        2
    ) AS cancellation_rate_percentage,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales

WHERE category = 'Smart Home Devices'
  AND clean_warehouse_id IN ('WH-DEL1','WH-BLR1')

GROUP BY clean_warehouse_id

ORDER BY clean_warehouse_id;

-- ============================================================
-- STEP 12: WAREHOUSE CODE VALIDATION
-- ============================================================

SELECT
    warehouse_id,
    clean_warehouse_id,
    COUNT(*) AS record_count

FROM clean_sales

GROUP BY
    warehouse_id,
    clean_warehouse_id

ORDER BY
    warehouse_id,
    clean_warehouse_id;

-- ============================================================
-- STEP 13: FINAL REGIONAL MISMATCH SUMMARY
-- ============================================================

SELECT
    CASE
        WHEN cs.clean_warehouse_id = 'WH-DEL1'
            THEN 'Delhi'

        WHEN cs.clean_warehouse_id = 'WH-BLR1'
            THEN 'Bengaluru'

        ELSE cs.clean_warehouse_id
    END AS warehouse,

    ROUND(
        SUM(cs.quantity_fulfilled)::NUMERIC,
        2
    ) AS laptop_fulfilled_quantity,

    SUM(cs.quantity_cancelled) AS laptop_cancelled_quantity,

    ROUND(
        SUM(cs.quantity_cancelled)::NUMERIC
        / NULLIF(SUM(cs.quantity_ordered),0) * 100,
        2
    ) AS cancellation_rate_percentage,

    ROUND(
        SUM(cs.lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(cs.lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales cs

WHERE cs.category = 'Laptops'
  AND cs.clean_warehouse_id IN ('WH-DEL1','WH-BLR1')

GROUP BY cs.clean_warehouse_id

ORDER BY cs.clean_warehouse_id;