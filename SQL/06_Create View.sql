-- 1). Create Monthly Sales View

CREATE OR REPLACE VIEW monthly_sales_view AS
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp);

SELECT *
FROM monthly_sales_view
ORDER BY sales_month;

-- Findings:
-- Monthly sales view created successfully.
-- November 2017 recorded the highest revenue (1,010,271.37).
-- Monthly order counts and revenue can now be accessed using the view.

