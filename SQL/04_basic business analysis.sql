--1). How many orders were placed in each year?
SELECT
    EXTRACT(YEAR FROM order_purchase_timestamp) AS order_year,
    COUNT(*) AS total_orders
FROM orders
GROUP BY EXTRACT(YEAR FROM order_purchase_timestamp)
ORDER BY order_year;
-- Finding:
-- Total orders: 99,441.
-- 2016: 329 orders.
-- 2017: 45,101 orders.
-- 2018: 54,011 orders.
-- 2018 recorded the highest order volume.

--2). Which months have the highest number of orders?
SELECT
    TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY TO_CHAR(order_purchase_timestamp, 'YYYY-MM')
ORDER BY order_month;
-- Finding:
-- November 2017 recorded the highest monthly order count (7,544).
-- January 2018 recorded 7,269 orders.
-- September 2018 recorded only 16 orders.
-- October 2018 recorded only 4 orders.
-- The dataset ends on October 17, 2018.

--3). What is the total revenue generated?
SELECT
    ROUND(SUM(price), 2) AS total_revenue
FROM order_items;
-- Finding:
-- Total product revenue is 13,591,643.70.
-- Revenue is calculated using SUM(price)
-- from the order_items table.

--4). What is the total revenue by year?
SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp) AS order_year,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY EXTRACT(YEAR FROM o.order_purchase_timestamp)
ORDER BY order_year;
-- Finding:
-- 2016 revenue: 49,785.92.
-- 2017 revenue: 6,155,806.98.
-- 2018 revenue: 7,386,050.80.
-- 2018 generated the highest total revenue.
-- Revenue increased from 2017 to 2018.

--5). Which product categories generate the highest revenue?
SELECT
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 10;
-- Finding:
-- Health & Beauty generated the highest revenue (1,258,681.34).
-- Watches & Gifts ranked second (1,205,005.68).
-- Bed, Bath & Table ranked third (1,036,988.68).
-- These are the top 10 revenue-generating product categories.

--6). Which payment method do customers use most?
SELECT
    payment_type,
    COUNT(*) AS total_payments,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_payments DESC;
-- Finding:
-- Credit card is the most frequently used payment method.
-- Credit card payments: 76,795.
-- Credit card payment value: 12,542,084.19.
-- Boleto is the second most frequently used method.
-- Only 3 payments have an undefined payment type.

--7). What is the average review score?
SELECT
    ROUND(AVG(review_score), 2) AS average_review_score,
    COUNT(*) AS total_reviews,
    MIN(review_score) AS minimum_score,
    MAX(review_score) AS maximum_score
FROM order_reviews;
-- Finding:
-- The average customer review score is 4.09 out of 5.
-- A total of 99,224 review records were analyzed.
-- Review scores range from 1 to 5.
-- Overall, customers gave positive ratings.

--8). What is the distribution of orders by status?
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;
-- Finding:
-- Total orders analyzed: 99,441.
-- 96,478 orders (97.02%) were delivered.
-- 625 orders (0.63%) were canceled.
-- 609 orders (0.61%) were unavailable.
-- The dataset shows a high order delivery rate.

--9). What is the average delivery time?
SELECT
ROUND(AVG(EXTRACT(EPOCH FROM (
                order_delivered_customer_date -
                order_purchase_timestamp
            )) / 86400
        )::NUMERIC,
        2
    ) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;
-- Finding:
-- Average delivery time is 12.56 days.
-- This calculation includes delivered orders
-- with a valid customer delivery date.
-- Orders took approximately 13 days to reach customers.

--10). Which states have the most customers?
SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 10;
-- Finding:
-- São Paulo (SP) has the highest customer count (41,746).
-- Rio de Janeiro (RJ) ranks second (12,852).
-- Minas Gerais (MG) ranks third (11,635).
-- The top three states contribute a large share of customers.
-- Customer distribution is concentrated in these states.

--11). Which products generate the highest revenue?
SELECT
    oi.product_id,
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY oi.product_id, category
ORDER BY total_revenue DESC
LIMIT 10;
-- Finding:
-- The highest revenue-generating product belongs to Health & Beauty.
-- Its product revenue is 63,885.00.
-- The second-highest product generated 54,730.20.
-- Health & Beauty and Computers-related products
-- appear frequently among the top 10 products.

--12). Which sellers generate the highest revenue?
SELECT
    s.seller_id,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;
-- Finding:
-- The highest revenue-generating seller generated 229,472.63.
-- The top seller is located in São Paulo (SP).
-- The second-highest seller is located in Bahia (BA).
-- 9 out of the top 10 sellers are from São Paulo.
-- São Paulo has a strong presence among top revenue-generating sellers.

