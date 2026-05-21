

-- Creating a clean schema for analysis ready views --


CREATE SCHEMA clean;            -- to be ran later for virtual view storing


/*
Customer Base Dataset - Order Level

Purpose:
Create a clean order-level dataset for customer segmentation.

Logic:
- Use only delivered orders
- Join customer, order item, payment, and review data
- Aggregate item-level rows into one row per order
- Keep reviews optional because some delivered orders do not have review data
*/


CREATE OR REPLACE VIEW clean.order_base AS          -- creating virtuaL view for further reference

-- CTEs --

WITH order_items_agg AS (                               
    SELECT
        order_id,
        count(*) AS total_items,
        sum(price) AS product_revenue,
        sum(freight_value) AS shipping_revenue,
        sum(price + freight_value) AS total_order_item_value
    FROM
        raw.order_items
    GROUP BY
        order_id
),

payments_agg AS (
    SELECT
        order_id,
        sum(payment_value) AS total_payment_value,
        count(*) AS payment_records,
        max(payment_installments) AS max_installments,                  -- for further segment comparison / behavior metrics
        STRING_AGG(DISTINCT payment_type, ', ') AS payment_types        -- combined payment types in 1 row
    FROM
        raw.order_payments
    GROUP BY
        order_id
),

reviews_agg AS (
    SELECT
        order_id,
        round(avg(review_score),2) AS avg_review_score,     -- in case of duplicated review records
        count(*) AS review_count                            -- quality check column, if >1 then likely duplicate, if NULL then no review
    FROM 
        raw.order_reviews
    GROUP BY 
        order_id
)

-- main select statemnet --

SELECT
    -- basic identifiers --
    o.order_id,                             
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    -- order dates --
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    -- item/revenue --
    oi.total_items,
    oi.product_revenue,
    oi.shipping_revenue,
    oi.total_order_item_value,
    -- payment --
    p.total_payment_value,
    p.payment_records,
    p.max_installments,
    p.payment_types,
    -- reviews -- 
    r.avg_review_score,
    r.review_count,
    -- check whether the delivery was delayed --
    CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
        ELSE 0
    END AS delayed_delivery,
    -- how long did the delivery take? --
    DATE_PART('day', o.order_delivered_customer_date - o.order_purchase_timestamp) AS delivery_days,
    -- differnce between estimated and actual delivery time --
    DATE_PART('day', o.order_delivered_customer_date - o.order_estimated_delivery_date) AS delivery_delay_days

FROM
    raw.orders AS o

LEFT JOIN raw.customers AS c
    ON o.customer_id = c.customer_id

LEFT JOIN order_items_agg AS oi
    ON o.order_id = oi.order_id

LEFT JOIN payments_agg AS p
    ON o.order_id = p.order_id

LEFT JOIN reviews_agg AS r
    ON o.order_id = r.order_id

-- main filter for the whole analysis --
WHERE o.order_status = 'delivered';


-- side check whether there's a lot of delayed deliveries --

SELECT
    ROUND(SUM(
            CASE
                WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),2) AS delayed_order_percentage
FROM raw.orders
WHERE order_status = 'delivered';

-- around 8% of all orders are delayed --


-- checking whether order_base has one row per delivered order -- 

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_orders
FROM clean.order_base;

-- checking a few rows --

SELECT *
FROM clean.order_base
LIMIT 20;

-- all desired columns included within the view --