

-- ============================================================
-- STEP 1: STOCKOUT REASONS
-- ============================================================

SELECT
    stockout_reason_clean AS stockout_reason,
    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS event_percentage

FROM clean_stockouts

GROUP BY stockout_reason_clean

ORDER BY stockout_event_count DESC;

-- ============================================================
-- STEP 2: STOCKOUT REASONS BY SUPPLIER TYPE
-- ============================================================

SELECT
    CASE
        WHEN cs.supplier_region ILIKE '%International%'
            THEN 'International'
        ELSE 'Domestic'
    END AS supplier_type,

    co.stockout_reason_clean AS stockout_reason,

    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(
            (
                SELECT COUNT(*)
                FROM clean_stockouts
            ),
            0
        ) * 100,
        2
    ) AS overall_event_percentage

FROM clean_stockouts co

LEFT JOIN clean_suppliers cs
    ON co.supplier_id = cs.supplier_id

GROUP BY
    CASE
        WHEN cs.supplier_region ILIKE '%International%'
            THEN 'International'
        ELSE 'Domestic'
    END,
    co.stockout_reason_clean

ORDER BY
    supplier_type,
    stockout_event_count DESC;

    -- ============================================================
-- STEP 3: STOCKOUT CONCENTRATION BY WAREHOUSE
-- ============================================================

SELECT
    co.clean_warehouse_id AS warehouse_id,
    cw.warehouse_name,
    cw.city,

    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS event_percentage

FROM clean_stockouts co

LEFT JOIN clean_warehouses cw
    ON co.clean_warehouse_id = cw.warehouse_id

GROUP BY
    co.clean_warehouse_id,
    cw.warehouse_name,
    cw.city

ORDER BY stockout_event_count DESC;

-- ============================================================
-- STEP 4: LOST GROSS MARGIN BY WAREHOUSE
-- ============================================================

SELECT
    co.clean_warehouse_id AS warehouse_id,
    cw.warehouse_name,
    cw.city,

    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(co.lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(co.lost_gross_margin)::NUMERIC /
        NULLIF(
            (SELECT SUM(lost_gross_margin)
             FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS margin_percentage,

    ROUND(
        AVG(co.lost_gross_margin),
        2
    ) AS average_margin_loss_per_event

FROM clean_stockouts co

LEFT JOIN clean_warehouses cw
    ON co.clean_warehouse_id = cw.warehouse_id

GROUP BY
    co.clean_warehouse_id,
    cw.warehouse_name,
    cw.city

ORDER BY
    total_lost_gross_margin DESC;

-- ============================================================
-- STEP 5: MONTHLY SALES SEASONALITY
-- ============================================================

SELECT
    EXTRACT(MONTH FROM order_date)::INT AS month_number,

    TO_CHAR(
        order_date,
        'Mon'
    ) AS month_name,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS fulfilled_revenue,

    SUM(quantity_fulfilled) AS quantity_fulfilled

FROM clean_sales

GROUP BY
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'Mon')

ORDER BY
    month_number;

-- ============================================================
-- STEP 6: SMARTPHONE SEASONAL PATTERN
-- ============================================================

SELECT
    EXTRACT(MONTH FROM order_date)::INT AS month_number,

    TO_CHAR(
        order_date,
        'Mon'
    ) AS month_name,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS smartphone_revenue,

    SUM(quantity_fulfilled) AS quantity_fulfilled

FROM clean_sales

WHERE category = 'Smartphones'

GROUP BY
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'Mon')

ORDER BY
    month_number;

-- ============================================================
-- STEP 7: NETWORKING EQUIPMENT SEASONAL PATTERN
-- ============================================================

SELECT
    EXTRACT(MONTH FROM order_date)::INT AS month_number,

    TO_CHAR(
        order_date,
        'Mon'
    ) AS month_name,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS networking_revenue,

    SUM(quantity_fulfilled) AS quantity_fulfilled

FROM clean_sales

WHERE category = 'Networking Equipment'

GROUP BY
    EXTRACT(MONTH FROM order_date),
    TO_CHAR(order_date, 'Mon')

ORDER BY
    month_number;

-- ============================================================
-- STEP 8: INVENTORY DISTRIBUTION BY WAREHOUSE
-- ============================================================

SELECT
    ci.warehouse_id,

    cw.warehouse_name,

    cw.city,

    ROUND(
        AVG(ci.closing_stock),
        2
    ) AS average_closing_stock,

    ROUND(
        SUM(ci.closing_stock),
        2
    ) AS total_closing_stock,

    COUNT(*) AS inventory_snapshot_count

FROM clean_inventory ci

LEFT JOIN clean_warehouses cw
    ON ci.warehouse_id = cw.warehouse_id

GROUP BY
    ci.warehouse_id,
    cw.warehouse_name,
    cw.city

ORDER BY
    average_closing_stock DESC;

-- ============================================================
-- STEP 9: DAMAGED INVENTORY ANALYSIS
-- ============================================================

SELECT
    warehouse_id,

    ROUND(
        AVG(damaged_stock),
        2
    ) AS average_damaged_stock,

    ROUND(
        SUM(damaged_stock),
        2
    ) AS total_damaged_stock,

    ROUND(
        AVG(closing_stock),
        2
    ) AS average_closing_stock,

    ROUND(
        SUM(damaged_stock)::NUMERIC /
        NULLIF(
            SUM(closing_stock),
            0
        ) * 100,
        2
    ) AS damaged_stock_percentage

FROM clean_inventory

GROUP BY
    warehouse_id

ORDER BY
    total_damaged_stock DESC;

-- ============================================================
-- STEP 10: PURCHASE ORDER DELIVERY PERFORMANCE
-- ============================================================

SELECT
    CASE
        WHEN actual_delivery_date IS NULL
            THEN 'Missing Actual Delivery Date'
        WHEN expected_delivery_date IS NULL
            THEN 'Missing Expected Delivery Date'
        WHEN actual_delivery_date <= expected_delivery_date
            THEN 'On Time'
        WHEN actual_delivery_date > expected_delivery_date
            THEN 'Late'
        ELSE 'Other'
    END AS delivery_status,

    COUNT(*) AS purchase_order_count,

    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(
            (SELECT COUNT(*) FROM clean_purchases),
            0
        ) * 100,
        2
    ) AS percentage_of_purchase_orders

FROM clean_purchases

GROUP BY
    CASE
        WHEN actual_delivery_date IS NULL
            THEN 'Missing Actual Delivery Date'
        WHEN expected_delivery_date IS NULL
            THEN 'Missing Expected Delivery Date'
        WHEN actual_delivery_date <= expected_delivery_date
            THEN 'On Time'
        WHEN actual_delivery_date > expected_delivery_date
            THEN 'Late'
        ELSE 'Other'
    END

ORDER BY
    purchase_order_count DESC;

-- ============================================================
-- STEP 11: FINAL ADDITIONAL ANALYSIS SUMMARY
-- ============================================================

SELECT
    'Stockout Events' AS metric,
    COUNT(*)::NUMERIC AS value
FROM clean_stockouts

UNION ALL

SELECT
    'Bengaluru Stockout Event Share',
    ROUND(
        COUNT(*) FILTER (
            WHERE clean_warehouse_id = 'WH-BLR1'
        )::NUMERIC
        /
        NULLIF(COUNT(*), 0) * 100,
        2
    )
FROM clean_stockouts

UNION ALL

SELECT
    'Total Stockout Lost Gross Margin',
    ROUND(
        SUM(lost_gross_margin),
        2
    )
FROM clean_stockouts

UNION ALL

SELECT
    'Bengaluru Lost Gross Margin',
    ROUND(
        SUM(lost_gross_margin)
        FILTER (
            WHERE clean_warehouse_id = 'WH-BLR1'
        ),
        2
    )
FROM clean_stockouts

UNION ALL

SELECT
    'On-Time Purchase Order Percentage',
    ROUND(
        COUNT(*) FILTER (
            WHERE actual_delivery_date IS NOT NULL
              AND expected_delivery_date IS NOT NULL
              AND actual_delivery_date <= expected_delivery_date
        )::NUMERIC
        /
        NULLIF(
            COUNT(*) FILTER (
                WHERE actual_delivery_date IS NOT NULL
                  AND expected_delivery_date IS NOT NULL
            ),
            0
        ) * 100,
        2
    )
FROM clean_purchases;