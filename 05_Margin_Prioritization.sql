
-- ============================================================
-- STEP 1: STOCKOUT DATA VALIDATION
-- ============================================================

SELECT
    COUNT(*) AS total_stockout_events,

    COUNT(*) FILTER (
        WHERE product_id IS NULL
    ) AS missing_product_id,

    COUNT(*) FILTER (
        WHERE clean_warehouse_id IS NULL
    ) AS missing_warehouse_id,

    COUNT(*) FILTER (
        WHERE estimated_demand_lost IS NULL
    ) AS missing_demand_lost,

    COUNT(*) FILTER (
        WHERE lost_gross_margin IS NULL
    ) AS missing_lost_gross_margin

FROM clean_stockouts;


-- ============================================================
-- STEP 1A: TOTAL STOCKOUT LOST GROSS MARGIN
-- ============================================================

SELECT
    COUNT(*) AS stockout_events,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin

FROM clean_stockouts;


-- ============================================================
-- STEP 2: STOCKOUT EVENTS BY CATEGORY
-- ============================================================

SELECT
    category,

    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC
        /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS event_percentage

FROM clean_stockouts

GROUP BY category

ORDER BY stockout_event_count DESC;

-- ============================================================
-- STEP 3: LOST GROSS MARGIN BY CATEGORY
-- ============================================================

SELECT
    category,

    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(estimated_demand_lost),
        2
    ) AS total_demand_lost,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin

FROM clean_stockouts

GROUP BY category

ORDER BY total_lost_gross_margin DESC;

-- ============================================================
-- STEP 4: AVERAGE LOST MARGIN PER STOCKOUT EVENT
-- ============================================================

SELECT
    category,

    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

GROUP BY category

ORDER BY average_lost_margin_per_event DESC;

-- ============================================================
-- STEP 5: LOST MARGIN SHARE BY CATEGORY
-- ============================================================

SELECT
    category,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(
            (SELECT SUM(lost_gross_margin)
             FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS lost_margin_percentage

FROM clean_stockouts

GROUP BY category

ORDER BY total_lost_gross_margin DESC;

-- ============================================================
-- STEP 6: EVENT SHARE VS LOST MARGIN SHARE
-- ============================================================

SELECT
    category,

    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC
        /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS event_percentage,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(
            (SELECT SUM(lost_gross_margin)
             FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS lost_margin_percentage

FROM clean_stockouts

GROUP BY category

ORDER BY total_lost_gross_margin DESC;

-- ============================================================
-- STEP 7: LAPTOP + SMARTPHONE COMBINED IMPACT
-- ============================================================

SELECT
    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(estimated_demand_lost),
        2
    ) AS total_demand_lost,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

WHERE category IN ('Laptops', 'Smartphones');

-- ============================================================
-- STEP 8: COMPUTER ACCESSORIES IMPACT
-- ============================================================

SELECT
    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(estimated_demand_lost),
        2
    ) AS total_demand_lost,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

WHERE category = 'Computer Accessories';

-- ============================================================
-- STEP 9: CATEGORY MARGIN PRIORITIZATION SUMMARY
-- ============================================================

SELECT
    category,

    COUNT(*) AS stockout_event_count,

    ROUND(
        COUNT(*)::NUMERIC
        /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS event_percentage,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(
            (SELECT SUM(lost_gross_margin)
             FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS lost_margin_percentage,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

GROUP BY category

ORDER BY total_lost_gross_margin DESC;

-- ============================================================
-- STEP 10: ACCESSORIES VS LAPTOPS + SMARTPHONES
-- ============================================================

SELECT
    CASE
        WHEN category = 'Computer Accessories'
            THEN 'Computer Accessories'

        WHEN category IN ('Laptops', 'Smartphones')
            THEN 'Laptops + Smartphones'

        ELSE 'Other Categories'
    END AS category_group,

    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(estimated_demand_lost),
        2
    ) AS total_demand_lost,

    ROUND(
        SUM(lost_gross_margin),
        2
    ) AS total_lost_gross_margin,

    ROUND(
        SUM(lost_gross_margin)
        /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

GROUP BY
    CASE
        WHEN category = 'Computer Accessories'
            THEN 'Computer Accessories'

        WHEN category IN ('Laptops', 'Smartphones')
            THEN 'Laptops + Smartphones'

        ELSE 'Other Categories'
    END

ORDER BY total_lost_gross_margin DESC;

-- ============================================================
-- STEP 11: TOTAL LOST GROSS MARGIN IN CRORES
-- ============================================================

SELECT
    ROUND(
        SUM(lost_gross_margin) / 10000000.0,
        2
    ) AS total_lost_margin_crore
FROM clean_stockouts;

-- ============================================================
-- STEP 12: LOST GROSS MARGIN BY CATEGORY IN CRORES
-- ============================================================

SELECT
    category,
    COUNT(*) AS stockout_event_count,

    ROUND(
        SUM(lost_gross_margin) / 10000000.0,
        2
    ) AS lost_margin_crore,

    ROUND(
        SUM(lost_gross_margin) /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

GROUP BY category

ORDER BY lost_margin_crore DESC;

-- ============================================================
-- STEP 13: FINAL MARGIN PRIORITIZATION SUMMARY
-- ============================================================

SELECT
    category,

    COUNT(*) AS stockout_events,

    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(
            (SELECT COUNT(*) FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS event_share_percentage,

    ROUND(
        SUM(lost_gross_margin) / 10000000.0,
        2
    ) AS lost_margin_crore,

    ROUND(
        SUM(lost_gross_margin) /
        NULLIF(
            (SELECT SUM(lost_gross_margin)
             FROM clean_stockouts),
            0
        ) * 100,
        2
    ) AS lost_margin_share_percentage,

    ROUND(
        SUM(lost_gross_margin) /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_lost_margin_per_event

FROM clean_stockouts

GROUP BY category

ORDER BY lost_margin_crore DESC;
