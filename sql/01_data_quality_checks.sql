-- Count of rows for each table --

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM raw.customers
UNION ALL
SELECT 'orders', COUNT(*) FROM raw.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM raw.order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM raw.order_reviews
UNION ALL
SELECT 'products', COUNT(*) FROM raw.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM raw.sellers
UNION ALL
SELECT 'product_category_translation', COUNT(*) FROM raw.product_category_translation
UNION ALL
SELECT 'geolocation', COUNT(*) FROM raw.geolocation
ORDER BY table_name;


/*
Data Quality Check 1
Purpose:
Inspect order statuses and confirm which orders should be used for customer segmentation.

*/

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentage_share
FROM raw.orders
GROUP BY order_status
ORDER BY order_count DESC;

--  97% of orders are delivered -- 

/*
Data Quality Check 2
Purpose:
Check how many delivered orders have matching payment, item, customer, and review data.
*/

SELECT
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(DISTINCT c.customer_id) AS matched_customers,
    COUNT(DISTINCT oi.order_id) AS orders_with_items,
    COUNT(DISTINCT op.order_id) AS orders_with_payments,
    COUNT(DISTINCT r.order_id) AS orders_with_reviews
FROM raw.orders o
LEFT JOIN raw.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN raw.order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN raw.order_payments op
    ON o.order_id = op.order_id
LEFT JOIN raw.order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';





