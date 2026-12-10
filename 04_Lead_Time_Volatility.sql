
-- ============================================================
-- STEP 1: PURCHASE ORDER DATA VALIDATION
-- ============================================================

SELECT
    COUNT(*) AS total_purchase_orders,

    COUNT(*) FILTER (
        WHERE actual_delivery_date IS NULL
    ) AS missing_actual_delivery_date,

    COUNT(*) FILTER (
        WHERE expected_delivery_date IS NULL
    ) AS missing_expected_delivery_date,

    COUNT(*) FILTER (
        WHERE lead_time_days IS NULL
    ) AS missing_lead_time

FROM clean_purchases;

-- ============================================================
-- STEP 2: OVERALL LEAD TIME STATISTICS
-- ============================================================

SELECT
    COUNT(lead_time_days) AS completed_deliveries,

    ROUND(
        AVG(lead_time_days),
        2
    ) AS average_lead_time_days,

    ROUND(
        MIN(lead_time_days),
        2
    ) AS minimum_lead_time_days,

    ROUND(
        MAX(lead_time_days),
        2
    ) AS maximum_lead_time_days,

    ROUND(
        STDDEV_SAMP(lead_time_days),
        2
    ) AS lead_time_standard_deviation

FROM clean_purchases;

-- ============================================================
-- STEP 3: DOMESTIC VS INTERNATIONAL LEAD TIME
-- ============================================================

SELECT
    supplier_type,

    COUNT(lead_time_days) AS completed_deliveries,

    ROUND(
        AVG(lead_time_days),
        2
    ) AS average_lead_time_days,

    ROUND(
        STDDEV_SAMP(lead_time_days),
        2
    ) AS lead_time_standard_deviation,

    ROUND(
        MIN(lead_time_days),
        2
    ) AS minimum_lead_time_days,

    ROUND(
        MAX(lead_time_days),
        2
    ) AS maximum_lead_time_days

FROM clean_purchases

GROUP BY supplier_type

ORDER BY supplier_type;

-- ============================================================
-- STEP 4: ORDER QUANTITY BY SUPPLIER TYPE
-- ============================================================

SELECT
    supplier_type,

    COUNT(*) AS purchase_order_count,

    ROUND(
        AVG(quantity_ordered),
        2
    ) AS average_order_quantity,

    ROUND(
        MIN(quantity_ordered),
        2
    ) AS minimum_order_quantity,

    ROUND(
        MAX(quantity_ordered),
        2
    ) AS maximum_order_quantity

FROM clean_purchases

GROUP BY supplier_type

ORDER BY supplier_type;

-- ============================================================
-- STEP 5: MOQ BY SUPPLIER TYPE
-- ============================================================

SELECT
    supplier_type,

    COUNT(*) AS purchase_order_count,

    ROUND(
        AVG(minimum_order_quantity),
        2
    ) AS average_moq,

    ROUND(
        AVG(moq_multiple),
        2
    ) AS average_moq_multiple

FROM clean_purchases

GROUP BY supplier_type

ORDER BY supplier_type;

-- ============================================================
-- STEP 6: LARGE MOQ MULTIPLES
-- ============================================================

SELECT
    purchase_order_id,
    supplier_id,
    supplier_type,
    quantity_ordered,
    minimum_order_quantity,
    ROUND(moq_multiple, 2) AS moq_multiple,
    lead_time_days

FROM clean_purchases

WHERE moq_multiple >= 2

ORDER BY moq_multiple DESC;

-- ============================================================
-- STEP 7: INTERNATIONAL LARGE MOQ PURCHASES
-- ============================================================

SELECT
    purchase_order_id,
    supplier_id,
    supplier_type,
    quantity_ordered,
    minimum_order_quantity,

    ROUND(
        moq_multiple,
        2
    ) AS moq_multiple,

    lead_time_days

FROM clean_purchases

WHERE supplier_type = 'International'
  AND moq_multiple >= 2

ORDER BY moq_multiple DESC;

-- ============================================================
-- STEP 8: MISSING DELIVERY DATES
-- ============================================================

SELECT
    COUNT(*) FILTER (
        WHERE expected_delivery_date IS NULL
    ) AS missing_expected_delivery_dates,

    COUNT(*) FILTER (
        WHERE actual_delivery_date IS NULL
    ) AS missing_actual_delivery_dates,

    COUNT(*) FILTER (
        WHERE expected_delivery_date IS NULL
           OR actual_delivery_date IS NULL
    ) AS total_records_with_missing_delivery_dates

FROM clean_purchases;

-- ============================================================
-- STEP 9: LEAD TIME BY SUPPLIER
-- ============================================================

SELECT
    cp.supplier_id,

    cs.supplier_name,

    cp.supplier_type,

    COUNT(cp.lead_time_days) AS completed_deliveries,

    ROUND(
        AVG(cp.lead_time_days),
        2
    ) AS average_lead_time_days,

    ROUND(
        STDDEV_SAMP(cp.lead_time_days),
        2
    ) AS lead_time_standard_deviation

FROM clean_purchases cp

LEFT JOIN clean_suppliers cs
    ON cp.supplier_id = cs.supplier_id

GROUP BY
    cp.supplier_id,
    cs.supplier_name,
    cp.supplier_type

ORDER BY average_lead_time_days DESC;


-- ============================================================
-- STEP 10: STOCKOUT EVENTS BY SUPPLIER TYPE
-- ============================================================

SELECT
    CASE
        WHEN cs.supplier_region ILIKE '%International%'
            THEN 'International'
        ELSE 'Domestic'
    END AS supplier_type,

    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC
        /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS stockout_event_percentage

FROM clean_stockouts co

LEFT JOIN clean_suppliers cs
    ON co.supplier_id = cs.supplier_id

GROUP BY
    CASE
        WHEN cs.supplier_region ILIKE '%International%'
            THEN 'International'
        ELSE 'Domestic'
    END

ORDER BY stockout_event_count DESC;


-- ============================================================
-- STEP 11: STOCKOUT REASONS BY SUPPLIER TYPE
-- ============================================================

SELECT
    CASE
        WHEN cs.supplier_region ILIKE '%International%'
            THEN 'International'
        ELSE 'Domestic'
    END AS supplier_type,

    co.stockout_reason_clean,

    COUNT(*) AS stockout_event_count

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
-- STEP 12: SUPPLIER-LEVEL ORDER QUANTITY AND MOQ ANALYSIS
-- ============================================================

SELECT
    cp.supplier_id,
    cs.supplier_name,
    cp.supplier_type,

    COUNT(*) AS purchase_order_count,

    ROUND(
        AVG(cp.quantity_ordered),
        2
    ) AS average_order_quantity,

    ROUND(
        AVG(cp.minimum_order_quantity),
        2
    ) AS average_moq,

    ROUND(
        AVG(cp.moq_multiple),
        2
    ) AS average_moq_multiple

FROM clean_purchases cp

LEFT JOIN clean_suppliers cs
    ON cp.supplier_id = cs.supplier_id

GROUP BY
    cp.supplier_id,
    cs.supplier_name,
    cp.supplier_type

ORDER BY
    average_order_quantity DESC;


-- ============================================================
-- STEP 13: FINAL PROCUREMENT SUMMARY
-- ============================================================

SELECT
    supplier_type,

    COUNT(*) AS purchase_order_count,

    COUNT(lead_time_days) AS completed_deliveries,

    ROUND(
        AVG(lead_time_days),
        2
    ) AS average_lead_time_days,

    ROUND(
        STDDEV_SAMP(lead_time_days),
        2
    ) AS lead_time_standard_deviation,

    ROUND(
        AVG(quantity_ordered),
        2
    ) AS average_order_quantity,

    ROUND(
        AVG(minimum_order_quantity),
        2
    ) AS average_moq,

    ROUND(
        AVG(moq_multiple),
        2
    ) AS average_moq_multiple

FROM clean_purchases

GROUP BY supplier_type

ORDER BY supplier_type;
