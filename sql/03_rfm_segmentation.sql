/*
Customer RFM Segmentation - Customer Level

Purpose:
Transform the clean order-level dataset into one row per customer.

RFM:
- Recency - days since customer's most recent purchase
- Frequency - number of delivered orders
- Monetary - total amount paid by customer
*/


CREATE OR REPLACE VIEW clean.customer_rfm_base AS         -- virtual view of this query

-- using max date of last the newest order and adding 1 day to create a point reference 
-- as the data is historical and cannot be referred to with current_date

WITH analysis_date AS (         
    SELECT                      
        MAX(order_purchase_timestamp)::date + INTERVAL '1 day' AS reference_date
    FROM clean.order_base
),


customer_orders AS (
    SELECT
        customer_unique_id,                     --  that's the actual unique client
        MIN(customer_city) AS customer_city,    --  because PostgreSQL requires to aggregate non-grouped fields
        MIN(customer_state) AS customer_state,  --  because PostgreSQL requires to aggregate non-grouped fields
-- using customer' city and state assuming that one customer should have one city/state assigned only

-- finding first and last purchase for each customer to understand their lifecycle
        MAX(order_purchase_timestamp)::date AS last_purchase_date,
        MIN(order_purchase_timestamp)::date AS first_purchase_date,

-- calculating customer' behavior metrics
        COUNT(DISTINCT order_id) AS frequency,  -- total of delivered orders per customer
        ROUND(SUM(total_payment_value), 2) AS monetary_value,   -- total customer' spendings
        ROUND(AVG(total_payment_value), 2) AS avg_order_value,  -- average spend per order

-- calculating satisfaction and delivery metrics
        ROUND(AVG(avg_review_score)::numeric, 2) AS avg_review_score,    -- customer' average overall review score across orders
        ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days,      -- avg delivery time for customer' orders
        ROUND((AVG(delayed_delivery) * 100)::numeric, 2) AS delayed_delivery_rate,    -- customer's delayed deliveries percentage

-- calculating product, shipment and payment metrics
        SUM(total_items) AS total_items_purchased,      --how many item rows were purchased by customner
        ROUND(SUM(product_revenue), 2) AS product_revenue,  -- summary of product prices without shipping costs
        ROUND(SUM(shipping_revenue), 2) AS shipping_revenue,  -- summary of shipping costs 
        ROUND(AVG(max_installments)::numeric, 2) AS avg_max_installments    -- customer' avg installment pattern

-- source, filters and grouping
    FROM clean.order_base   -- clean orders view
    WHERE customer_unique_id IS NOT NULL    -- segmentation requirs unique identity of customer
      AND total_payment_value IS NOT NULL   -- required for monetary aspect calculations
    GROUP BY customer_unique_id             -- to create 1 row per customer
)

-- final select statement
SELECT
    -- customer_orders CTE aliased "co"
    co.customer_unique_id,
    co.customer_city,
    co.customer_state,
    co.first_purchase_date,
    co.last_purchase_date,
    -- recency calculation
    DATE_PART('day', ad.reference_date - co.last_purchase_date)::int AS recency_days,
    -- frequency value
    co.frequency,
    -- monetary values
    co.monetary_value,
    co.avg_order_value,
    -- additional analytical fields
    co.avg_review_score,
    co.avg_delivery_days,
    co.delayed_delivery_rate,
    co.total_items_purchased,
    co.product_revenue,
    co.shipping_revenue,
    co.avg_max_installments,    
    -- reference date to calculate recency
    ad.reference_date::date AS analysis_reference_date

FROM customer_orders AS co
-- cross join used due to lack of normal join key as analysis_date is not realated to customers by any ID
-- therefore one global analysis date is applied to each customer
CROSS JOIN analysis_date AS ad; 


-- Customer-level RFM base output check --

SELECT
    COUNT(*) AS total_customers,
    COUNT(DISTINCT customer_unique_id) AS distinct_customers,
    ROUND(AVG(recency_days), 2) AS avg_recency_days,
    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(monetary_value), 2) AS avg_monetary_value,
    ROUND(SUM(monetary_value), 2) AS total_monetary_value
FROM clean.customer_rfm_base;

-- TOP 20 customers by monetary value --

SELECT
    customer_unique_id,
    customer_state,
    recency_days,
    frequency,
    monetary_value,
    avg_order_value,
    avg_review_score,
    delayed_delivery_rate
FROM clean.customer_rfm_base
ORDER BY monetary_value DESC
LIMIT 20;

-- It is already clear that the vast majority of customers for that dataset purchased only once
-- since dataset is dominated by one-time buyers only few loyal/frequent customers are expected in final RFM