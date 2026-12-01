-- Data validation checks (SQLite)

-- 1. Row counts
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM olist_customers_dataset
UNION ALL SELECT 'orders', COUNT(*) FROM olist_orders_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL SELECT 'payments', COUNT(*) FROM olist_order_payments_dataset
UNION ALL SELECT 'reviews', COUNT(*) FROM olist_order_reviews_dataset
UNION ALL SELECT 'products', COUNT(*) FROM olist_products_dataset
UNION ALL SELECT 'sellers', COUNT(*) FROM olist_sellers_dataset
UNION ALL SELECT 'geolocation', COUNT(*) FROM olist_geolocation_dataset
UNION ALL SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;

-- 2. Duplicate keys (customer_id and order_id should return 0)
SELECT COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_customer_ids FROM olist_customers_dataset;
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_order_ids FROM olist_orders_dataset;

-- 3. Join integrity: orders without a matching customer
SELECT COUNT(*) AS orders_without_customer
FROM olist_orders_dataset o
LEFT JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- 4. Missing delivery dates by order status
SELECT order_status, COUNT(*) AS num_orders,
       SUM(order_delivered_customer_date IS NULL OR order_delivered_customer_date = '') AS missing_delivery_date
FROM olist_orders_dataset
GROUP BY order_status;

-- 5. Some orders have more than one review
SELECT COUNT(*) AS review_rows, COUNT(DISTINCT order_id) AS reviewed_orders
FROM olist_order_reviews_dataset;

-- 6. Does every estimated delivery date carry a midnight time?
SELECT COUNT(*) AS estimates_not_at_midnight
FROM olist_orders_dataset
WHERE time(order_estimated_delivery_date) <> '00:00:00';
