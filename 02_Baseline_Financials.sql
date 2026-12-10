
-- ============================================================
-- SECTION 1: BASELINE FINANCIAL PERFORMANCE BY FISCAL YEAR


SELECT

    fiscal_year,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS fulfilled_revenue,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit,

    ROUND(
        SUM(fulfilled_revenue)
        + SUM(lost_sales_revenue),
        2
    ) AS total_demand_value,

    ROUND(
        (
            SUM(lost_sales_revenue)
            /
            NULLIF(
                SUM(fulfilled_revenue)
                + SUM(lost_sales_revenue),
                0
            )
        ) * 100,
        2
    ) AS demand_lost_percentage

FROM clean_sales

GROUP BY fiscal_year

ORDER BY fiscal_year;


-- ============================================================
-- SECTION 2: YEAR-OVER-YEAR FULFILLED REVENUE GROWTH
-- ============================================================

WITH yearly_revenue AS
(
    SELECT

        fiscal_year,

        SUM(fulfilled_revenue)
            AS fulfilled_revenue

    FROM clean_sales

    GROUP BY fiscal_year
)

SELECT

    fiscal_year,

    ROUND(
        fulfilled_revenue,
        2
    ) AS fulfilled_revenue,

    ROUND(
        (
            fulfilled_revenue
            -
            LAG(fulfilled_revenue)
            OVER (
                ORDER BY fiscal_year
            )
        )
        /
        NULLIF(
            LAG(fulfilled_revenue)
            OVER (
                ORDER BY fiscal_year
            ),
            0
        )
        * 100,
        2
    ) AS yoy_fulfilled_revenue_growth_percentage

FROM yearly_revenue

ORDER BY fiscal_year;


-- ============================================================
-- SECTION 3: YEAR-OVER-YEAR LOST SALES REVENUE
-- ============================================================

WITH yearly_lost_sales AS
(
    SELECT

        fiscal_year,

        SUM(lost_sales_revenue)
            AS lost_sales_revenue

    FROM clean_sales

    GROUP BY fiscal_year
)

SELECT

    fiscal_year,

    ROUND(
        lost_sales_revenue,
        2
    ) AS lost_sales_revenue,

    ROUND(
        (
            lost_sales_revenue
            -
            LAG(lost_sales_revenue)
            OVER (
                ORDER BY fiscal_year
            )
        )
        /
        NULLIF(
            LAG(lost_sales_revenue)
            OVER (
                ORDER BY fiscal_year
            ),
            0
        )
        * 100,
        2
    ) AS yoy_lost_sales_growth_percentage

FROM yearly_lost_sales

ORDER BY fiscal_year;


-- ============================================================
-- SECTION 4: YEAR-OVER-YEAR LOST GROSS PROFIT
-- ============================================================

WITH yearly_lost_gp AS
(
    SELECT

        fiscal_year,

        SUM(lost_gross_profit)
            AS lost_gross_profit

    FROM clean_sales

    GROUP BY fiscal_year
)

SELECT

    fiscal_year,

    ROUND(
        lost_gross_profit,
        2
    ) AS lost_gross_profit,

    ROUND(
        (
            lost_gross_profit
            -
            LAG(lost_gross_profit)
            OVER (
                ORDER BY fiscal_year
            )
        )
        /
        NULLIF(
            LAG(lost_gross_profit)
            OVER (
                ORDER BY fiscal_year
            ),
            0
        )
        * 100,
        2
    ) AS yoy_lost_gp_growth_percentage

FROM yearly_lost_gp

ORDER BY fiscal_year;


-- ============================================================
-- SECTION 5: OVERALL THREE-YEAR FINANCIAL PERFORMANCE
-- ============================================================

SELECT

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS total_fulfilled_revenue,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS total_lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS total_lost_gross_profit,

    ROUND(
        SUM(fulfilled_revenue)
        + SUM(lost_sales_revenue),
        2
    ) AS total_demand_value,

    ROUND(
        (
            SUM(lost_sales_revenue)
            /
            NULLIF(
                SUM(fulfilled_revenue)
                + SUM(lost_sales_revenue),
                0
            )
        ) * 100,
        2
    ) AS overall_demand_lost_percentage

FROM clean_sales;


-- ============================================================
-- SECTION 6: PERFORMANCE BY ORDER STATUS
-- ============================================================

SELECT

    order_status,

    COUNT(*) AS order_count,

    SUM(quantity_ordered)
        AS quantity_ordered,

    SUM(quantity_fulfilled)
        AS quantity_fulfilled,

    SUM(quantity_cancelled)
        AS quantity_cancelled,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS fulfilled_revenue,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales

GROUP BY order_status

ORDER BY order_status;


-- ============================================================
-- SECTION 7: FINANCIAL PERFORMANCE BY PRODUCT CATEGORY
-- ============================================================

SELECT

    category,

    COUNT(*) AS order_count,

    SUM(quantity_ordered)
        AS quantity_ordered,

    SUM(quantity_fulfilled)
        AS quantity_fulfilled,

    SUM(quantity_cancelled)
        AS quantity_cancelled,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS fulfilled_revenue,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(gross_profit),
        2
    ) AS gross_profit,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales

GROUP BY category

ORDER BY fulfilled_revenue DESC;


-- ============================================================
-- SECTION 8: FINANCIAL PERFORMANCE BY WAREHOUSE
-- ============================================================

SELECT

    clean_warehouse_id,

    COUNT(*) AS order_count,

    SUM(quantity_ordered)
        AS quantity_ordered,

    SUM(quantity_fulfilled)
        AS quantity_fulfilled,

    SUM(quantity_cancelled)
        AS quantity_cancelled,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS fulfilled_revenue,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue,

    ROUND(
        SUM(gross_profit),
        2
    ) AS gross_profit,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS lost_gross_profit

FROM clean_sales

GROUP BY clean_warehouse_id

ORDER BY fulfilled_revenue DESC;


-- ============================================================
-- SECTION 9: DEMAND LOSS BY FISCAL YEAR
-- ============================================================

SELECT

    fiscal_year,

    SUM(quantity_ordered)
        AS total_quantity_ordered,

    SUM(quantity_fulfilled)
        AS total_quantity_fulfilled,

    SUM(quantity_cancelled)
        AS total_quantity_cancelled,

    ROUND(
        SUM(quantity_cancelled)::NUMERIC
        /
        NULLIF(
            SUM(quantity_ordered),
            0
        )
        * 100,
        2
    ) AS quantity_cancelled_percentage,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS lost_sales_revenue

FROM clean_sales

GROUP BY fiscal_year

ORDER BY fiscal_year;


-- ============================================================
-- SECTION 10: FISCAL YEAR VALIDATION
-- ============================================================
-- This confirms the actual date range represented by
-- each fiscal year.
-- ============================================================

SELECT

    fiscal_year,

    MIN(order_date)
        AS first_order_date,

    MAX(order_date)
        AS last_order_date,

    COUNT(*) AS order_records

FROM clean_sales

GROUP BY fiscal_year

ORDER BY fiscal_year;


-- ============================================================
-- SECTION 11: TOTAL SALES RECORD VALIDATION
-- ============================================================

SELECT

    COUNT(*) AS total_sales_records,

    SUM(quantity_ordered)
        AS total_quantity_ordered,

    SUM(quantity_fulfilled)
        AS total_quantity_fulfilled,

    SUM(quantity_cancelled)
        AS total_quantity_cancelled,

    ROUND(
        SUM(fulfilled_revenue),
        2
    ) AS total_fulfilled_revenue,

    ROUND(
        SUM(lost_sales_revenue),
        2
    ) AS total_lost_sales_revenue,

    ROUND(
        SUM(lost_gross_profit),
        2
    ) AS total_lost_gross_profit

FROM clean_sales;


-- ============================================================
-- SECTION 12: CHECK FOR MISSING FINANCIAL VALUES
-- ============================================================

SELECT

    COUNT(*) FILTER
    (
        WHERE fulfilled_revenue IS NULL
    ) AS missing_fulfilled_revenue,

    COUNT(*) FILTER
    (
        WHERE lost_sales_revenue IS NULL
    ) AS missing_lost_sales_revenue,

    COUNT(*) FILTER
    (
        WHERE lost_gross_profit IS NULL
    ) AS missing_lost_gross_profit,

    COUNT(*) FILTER
    (
        WHERE fiscal_year IS NULL
    ) AS missing_fiscal_year,

    COUNT(*) FILTER
    (
        WHERE category IS NULL
    ) AS missing_category

FROM clean_sales;


-- ============================================================
-- SECTION 13: FINAL BASELINE SUMMARY
-- ============================================================
-- This produces one compact table for the main case study.
-- ============================================================

SELECT

    fiscal_year,

    ROUND(
        SUM(fulfilled_revenue) / 10000000,
        2
    ) AS fulfilled_revenue_crore,

    ROUND(
        SUM(lost_sales_revenue) / 10000000,
        2
    ) AS lost_sales_revenue_crore,

    ROUND(
        SUM(lost_gross_profit) / 10000000,
        2
    ) AS lost_gross_profit_crore,

    ROUND(
        (
            SUM(lost_sales_revenue)
            /
            NULLIF(
                SUM(fulfilled_revenue)
                + SUM(lost_sales_revenue),
                0
            )
        ) * 100,
        2
    ) AS demand_lost_percentage

FROM clean_sales

GROUP BY fiscal_year

ORDER BY fiscal_year;


-- ============================================================
-- END OF 02_Baseline_Financials.sql
-- ============================================================