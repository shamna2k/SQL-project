-- Step 1 Check Row Counts of All Tables
SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'product_category_translation', COUNT(*) FROM product_category_translation
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation;

-- Step 2, A) Check Missing Values(NULL) in Customers Table
SELECT *
FROM customers
WHERE customer_id IS NULL
   OR customer_unique_id IS NULL
   OR customer_city IS NULL
   OR customer_state IS NULL;

SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL) AS missing_unique_id,
    COUNT(*) FILTER (WHERE customer_city IS NULL) AS missing_city,
    COUNT(*) FILTER (WHERE customer_state IS NULL) AS missing_state
FROM customers;

-- B) Check Missing Values(NULL) in Orders Table
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS missing_purchase_date,
    COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS missing_delivery_date,
    COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM orders;

--Checks Orders with Missing Delivery Dates
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_delivered_customer_date IS NULL
GROUP BY order_status
ORDER BY total_orders DESC;
-- Finding:
-- 2,965 orders have missing customer delivery dates.

-- Investigate delivered orders with missing customer delivery dates
SELECT *
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NULL;
-- Finding:
-- 8 delivered orders have missing delivery dates.
-- These records are treated as data quality issues.
-- They will not be deleted.


--Check delivered orders with missing carrier dates
SELECT *
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_carrier_date IS NULL;
-- Finding:
-- 2 delivered orders have missing carrier delivery dates.
-- 1 order has a customer delivery date but no carrier delivery date.
-- 1 order has both carrier and customer delivery dates missing.
-- These records are treated as data quality issues.
-- They will not be deleted.

--Check Duplicate Customer IDs
SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate customer IDs were found.

--Check Duplicate Seller IDs
SELECT seller_id, COUNT(*) AS duplicate_count
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate seller IDs were found.

--Check Duplicate Product IDs
SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate product IDs were found.

--Check Duplicate Order IDs
SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate order IDs were found.

--Check Duplicate Order Item Records
SELECT order_id, order_item_id, COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate order item records were found.

--Check Duplicate Payment Records
SELECT order_id, payment_sequential, COUNT(*) AS duplicate_count
FROM order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate payment records were found.

--Check Duplicate Review IDs
SELECT review_id, COUNT(*) AS duplicate_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;
-- Finding:
-- Duplicate review IDs were identified.
-- These records require further investigation.

-- Step 3: Check Missing Values (NULL) in Order Items Table
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE order_item_id IS NULL) AS missing_order_item_id,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product_id,
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS missing_seller_id,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS missing_freight
FROM order_items;
-- Finding:
-- No missing values were found in the checked columns of the order_items table.

-- Step 4: Check Missing Values (NULL) in Order Payments Table
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE payment_sequential IS NULL) AS missing_payment_sequential,
    COUNT(*) FILTER (WHERE payment_type IS NULL) AS missing_payment_type,
    COUNT(*) FILTER (WHERE payment_installments IS NULL) AS missing_installments,
    COUNT(*) FILTER (WHERE payment_value IS NULL) AS missing_payment_value
FROM order_payments;
-- Finding:
-- No missing values were found in the checked columns of the order_payments table.

-- Step 5: Check Missing Values (NULL) in Order Reviews Table
SELECT
    COUNT(*) FILTER (WHERE review_id IS NULL) AS missing_review_id,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE review_score IS NULL) AS missing_review_score,
    COUNT(*) FILTER (WHERE review_creation_date IS NULL) AS missing_creation_date,
    COUNT(*) FILTER (WHERE review_answer_timestamp IS NULL) AS missing_answer_date
FROM order_reviews;
-- Finding:
-- No missing values were found in the checked columns of the order_reviews table.

-- Step 6: Check Missing Values (NULL) in Products Table
SELECT
    COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product_id,
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS missing_category,
    COUNT(*) FILTER (WHERE product_name_lenght IS NULL) AS missing_name_length,
    COUNT(*) FILTER (WHERE product_description_lenght IS NULL) AS missing_description_length,
    COUNT(*) FILTER (WHERE product_photos_qty IS NULL) AS missing_photos,
    COUNT(*) FILTER (WHERE product_weight_g IS NULL) AS missing_weight,
    COUNT(*) FILTER (WHERE product_length_cm IS NULL) AS missing_length,
    COUNT(*) FILTER (WHERE product_height_cm IS NULL) AS missing_height,
    COUNT(*) FILTER (WHERE product_width_cm IS NULL) AS missing_width
FROM products;
-- Finding:
-- 610 products have missing category, name length,
-- description length and photo quantity.
-- 2 products have missing weight, length, height and width.
-- No product IDs are missing.
-- These missing values will be investigated before cleaning.

-- Step 7: Check Missing Values (NULL) in Sellers Table
SELECT
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS missing_seller_id,
    COUNT(*) FILTER (WHERE seller_zip_code_prefix IS NULL) AS missing_zip_code,
    COUNT(*) FILTER (WHERE seller_city IS NULL) AS missing_city,
    COUNT(*) FILTER (WHERE seller_state IS NULL) AS missing_state
FROM sellers;
-- Finding:
-- No missing values were found in the checked columns of the sellers table.

-- Step 8: Check Missing Values (NULL) in Product Category Translation Table
SELECT
    COUNT(*) FILTER (WHERE product_category_name IS NULL) AS missing_category_name,
    COUNT(*) FILTER (WHERE product_category_name_english IS NULL) AS missing_english_name
FROM product_category_translation;
-- Finding:
-- No missing values were found in the checked columns

-- Step 9: Check Missing Values (NULL) in Geolocation Table
SELECT
    COUNT(*) FILTER (WHERE geolocation_zip_code_prefix IS NULL) AS missing_zip_code,
    COUNT(*) FILTER (WHERE geolocation_lat IS NULL) AS missing_latitude,
    COUNT(*) FILTER (WHERE geolocation_lng IS NULL) AS missing_longitude,
    COUNT(*) FILTER (WHERE geolocation_city IS NULL) AS missing_city,
    COUNT(*) FILTER (WHERE geolocation_state IS NULL) AS missing_state
FROM geolocation;
-- Finding:
-- No missing values were found in the checked columns of the geolocation table.

-- Step 10: Investigate Duplicate Review IDs
SELECT
    review_id,
    COUNT(*) AS duplicate_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 10;
-- Finding:
-- Duplicate review IDs were identified in the order_reviews table.
-- Some review IDs appear 3 times.
-- Further investigation is required before removing duplicates.

-- Step 11: Investigate Duplicate Review Records
SELECT *
FROM order_reviews
WHERE review_id IN (
    SELECT review_id
    FROM order_reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1
)
ORDER BY review_id
LIMIT 20;
-- Finding:
-- The same review IDs are associated with multiple orders.
-- Some repeated review IDs have identical review scores,
-- comments and timestamps but different order IDs.
-- These records will not be deleted without further investigation.

-- Step 12: Check Exact Duplicate Review Records
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,
    COUNT(*) AS duplicate_count
FROM order_reviews
GROUP BY
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
HAVING COUNT(*) > 1;
-- Finding:
-- No exact duplicate review records were found.
-- Repeated review IDs are associated with different orders.
-- Therefore, no review records will be deleted.

-- Step 13: Check Missing Review Comments
SELECT
    COUNT(*) FILTER (WHERE review_comment_title IS NULL) AS missing_review_title,
    COUNT(*) FILTER (WHERE review_comment_message IS NULL) AS missing_review_message
FROM order_reviews;
-- Finding:
-- 87,656 review records have missing comment titles.
-- 58,247 review records have missing comment messages.
-- Missing comments are not treated as errors because
-- customers can submit ratings without written feedback.
-- These NULL values will not be deleted.

-- Step 14: Check Payment Type Distribution
SELECT
    payment_type,
    COUNT(*) AS total_payments
FROM order_payments
GROUP BY payment_type
ORDER BY total_payments DESC;
-- Finding:
-- Credit card is the most frequently used payment type.
-- Only 3 payment records have the payment type 'not_defined'.
-- These records require further investigation.

-- Step 15: Investigate Not Defined Payment Types
SELECT *
FROM order_payments
WHERE payment_type = 'not_defined';
-- Finding:
-- 3 payment records have payment_type = 'not_defined'.
-- All 3 records have payment_value = 0.00.
-- These records require further investigation.
-- They will not be deleted at this stage.

-- Step 16: Check Order Status Distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;
-- Finding:
-- Total orders: 99,441.
-- Delivered orders: 96,478.
-- Canceled orders: 625.
-- Unavailable orders: 609.
-- Delivered orders represent the majority of all orders.
-- All 8 order statuses were identified in the dataset.

-- Step 17: Check Order Purchase Date Range
SELECT
    MIN(order_purchase_timestamp) AS first_order_date,
    MAX(order_purchase_timestamp) AS last_order_date
FROM orders;
-- Finding:
-- The earliest order was placed on 2016-09-04.
-- The latest order was placed on 2018-10-17.
-- The dataset covers approximately 2 years of order activity.

-- Step 18: Check Order Item Price Statistics
SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    ROUND(AVG(price), 2) AS average_price,
    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight,
    ROUND(AVG(freight_value), 2) AS average_freight
FROM order_items;
-- Finding:
-- Product prices range from 0.85 to 6,735.00.
-- The average product price is 120.65.
-- Freight charges range from 0.00 to 409.68.
-- The average freight charge is 19.99.
-- Some order items have zero freight charges.

-- Step 19: Check Payment Value Statistics
SELECT
    MIN(payment_value) AS minimum_payment,
    MAX(payment_value) AS maximum_payment,
    ROUND(AVG(payment_value), 2) AS average_payment,
    SUM(payment_value) AS total_payment
FROM order_payments;
-- Finding:
-- Payment values range from 0.00 to 13,664.08.
-- The average payment value is 154.10.
-- The total payment value is 16,008,872.12.
-- Some payment records have a value of 0.00.
-- Zero-value payments require further investigation.

-- Step 20: Check Zero-Value Payments
SELECT *
FROM order_payments
WHERE payment_value = 0;
-- Finding:
-- 9 payment records have a payment value of 0.00.
-- 6 records use the voucher payment type.
-- 3 records have the payment type 'not_defined'.
-- These records will not be deleted at this stage.

-- Step 21: Check Products with Missing Weight or Dimensions
SELECT *
FROM products
WHERE product_weight_g IS NULL
   OR product_length_cm IS NULL
   OR product_height_cm IS NULL
   OR product_width_cm IS NULL;
-- Finding:
-- 2 products have missing weight and dimension values.
-- Product IDs are available for both records.
-- These missing values will not be replaced with zero.
-- The records will be retained for further investigation.

-- Step 22: Check Products with Missing Categories
SELECT COUNT(*) AS missing_category_count
FROM products
WHERE product_category_name IS NULL;
-- Finding:
-- 610 products have missing product category names.
-- These missing values will be retained as NULL.
-- No category will be guessed or assigned without evidence.

-- Step 23: Check Duplicate Product Categories
SELECT
    product_category_name,
    COUNT(*) AS duplicate_count
FROM product_category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;
-- Finding:
-- No duplicate product category names were found
-- in the product_category_translation table.

