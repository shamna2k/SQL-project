-- 1). Monthly Revenue Growth Analysis

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS sales_month,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)
)

SELECT
    TO_CHAR(sales_month, 'YYYY-MM') AS sales_month,

    ROUND(total_revenue::NUMERIC, 2) AS total_revenue,

    ROUND(previous_month_revenue::NUMERIC, 2)
        AS previous_month_revenue,

    CASE
        WHEN previous_month_revenue IS NULL
          OR previous_month_revenue = 0
        THEN NULL
        ELSE ROUND(
            ((total_revenue - previous_month_revenue)
            / previous_month_revenue * 100)::NUMERIC,
            2
        )
    END AS revenue_growth_percentage

FROM (
    SELECT
        sales_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_revenue
) AS monthly_comparison

ORDER BY sales_month;
-- Finding:
-- November 2017 recorded the highest monthly revenue (1,010,271.37).
-- January 2018 revenue increased by 27.71%.
-- June 2018 revenue decreased by 13.19%.
-- Revenue remained almost unchanged in May 2018.
-- September 2018 data is incomplete.


-- 2). Top 3 Products in Each Category
WITH product_revenue AS (
    SELECT
        COALESCE(
            pct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        oi.product_id,
        SUM(oi.price) AS total_revenue
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_translation pct
        ON p.product_category_name = pct.product_category_name
    GROUP BY category, oi.product_id
),

ranked_products AS (
    SELECT
        category,
        product_id,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM product_revenue
)

SELECT
    category,
    product_id,
    ROUND(total_revenue::NUMERIC, 2) AS total_revenue,
    product_rank
FROM ranked_products
WHERE product_rank <= 3
ORDER BY category, product_rank;
-- Finding:
-- Top 3 revenue-generating products were identified in each category.
-- Health & Beauty's top product generated 63,885.00.
-- Computers' top product generated 48,899.34.
-- Bed, Bath & Table's top product generated 43,025.56.
-- DENSE_RANK() was used to rank products within each category.

