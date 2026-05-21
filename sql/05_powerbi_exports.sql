/*
Power BI Export 01 - Customer Segments

Purpose:
Create a clean customer-level view for Power BI

Grain:
One row per customer

Use in Power BI:
- Customer segment analysis
- Revenue by segment
- RFM score distribution
- Review and delivery metrics by segment
*/

CREATE OR REPLACE VIEW clean.pbi_customer_segments AS

SELECT
    customer_unique_id,
    customer_city,
    customer_state,

    first_purchase_date,
    last_purchase_date,
    analysis_reference_date,

    recency_days,
    frequency,
    monetary_value,
    avg_order_value,

    recency_score,
    frequency_score,
    monetary_score,
    rfm_score,
    rfm_total_score,
    customer_segment,

    avg_review_score,
    avg_delivery_days,
    delayed_delivery_rate,

    total_items_purchased,
    product_revenue,
    shipping_revenue,
    avg_max_installments

FROM clean.customer_rfm_segments;

-- Validation --

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_unique_id) AS distinct_customers,
    ROUND(SUM(monetary_value), 2) AS total_revenue
FROM clean.pbi_customer_segments;

-- total_rows = distinct_customers --


/*
Power BI Export 02 - Segment Summary

Purpose:
Create aggregated customer segment KPIs for dashboard cards and charts

Grain:
One row per customer segment

Use in Power BI:
- Segment size
- Revenue share
- Average customer value
- Average frequency
- Satisfaction and delayed delivery comparison
*/

CREATE OR REPLACE VIEW clean.pbi_segment_summary AS

SELECT
    customer_segment,
    -- customers count and share
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS customer_share_pct,
    -- customers monetary value and share
    ROUND(SUM(monetary_value), 2) AS total_revenue,
    ROUND(SUM(monetary_value) * 100.0 / SUM(SUM(monetary_value)) OVER (), 2) AS revenue_share_pct,
    -- customers value, avg recency and frequency
    ROUND(AVG(monetary_value), 2) AS avg_customer_value,
    ROUND(AVG(avg_order_value), 2) AS avg_order_value,
    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(recency_days), 2) AS avg_recency_days,
    -- avg review, delivery duration and delay rate
    ROUND(AVG(avg_review_score), 2) AS avg_review_score,
    ROUND(AVG(avg_delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(delayed_delivery_rate), 2) AS avg_delayed_delivery_rate,
    -- total avg purchases and installments pattern
    ROUND(AVG(total_items_purchased), 2) AS avg_items_purchased,
    ROUND(AVG(avg_max_installments), 2) AS avg_max_installments

FROM clean.customer_rfm_segments
GROUP BY customer_segment;

-- Validation --

SELECT *
FROM clean.pbi_segment_summary
ORDER BY total_revenue DESC;


/*
Power BI Export 03 - Executive KPIs

Purpose:
Create one-row KPI summary for dashboard headline cards.

Grain:
One row for the full marketplace dataset.
*/

CREATE OR REPLACE VIEW clean.pbi_executive_kpis AS

SELECT
    COUNT(DISTINCT customer_unique_id) AS total_customers,  -- count of unique customers in dataset
    SUM(frequency) AS total_orders,     -- summing up customers orders giving total delivered orders

    ROUND(SUM(monetary_value), 2) AS total_revenue,     -- adds all customer spendings giving total marketplace revenue
    ROUND(SUM(monetary_value) / SUM(frequency), 2) AS avg_order_value,  -- avg of customer-level avg order value
    ROUND(AVG(monetary_value), 2) AS avg_customer_value,    -- avg total customer value

    ROUND(AVG(frequency), 2) AS avg_customer_frequency,     -- avg number of orders per customer
    ROUND(AVG(recency_days), 2) AS avg_recency_days,        -- avg days since sutomers last purchase

    ROUND(AVG(avg_review_score), 2) AS avg_review_score,    -- overall avg customer review score
    ROUND(AVG(delayed_delivery_rate), 2) AS avg_delayed_delivery_rate,  -- avg customer-level delayed delivery rate

    MIN(first_purchase_date) AS first_order_date,   -- beginning of dataset time range
    MAX(last_purchase_date) AS last_order_date      -- end of dataset time range 

FROM clean.customer_rfm_segments;

-- Validation --

SELECT *
FROM clean.pbi_executive_kpis;

/*
Power BI Export 04 - State Summary

Purpose:
Create geography-level KPIs for Power BI.

Grain:
One row per customer state.

Use in Power BI:
- Revenue by state
- Customer concentration by state
- Average customer value by state
- Delivery and review comparison by state
*/

CREATE OR REPLACE VIEW clean.pbi_state_summary AS


SELECT
    'Brazil' AS country,
    customer_state,

    CASE customer_state         -- adjustment for correct filled map visualization in Power BI
        WHEN 'AC' THEN 'Acre'
        WHEN 'AL' THEN 'Alagoas'
        WHEN 'AP' THEN 'Amapá'
        WHEN 'AM' THEN 'Amazonas'
        WHEN 'BA' THEN 'Bahia'
        WHEN 'CE' THEN 'Ceará'
        WHEN 'DF' THEN 'Distrito Federal'
        WHEN 'ES' THEN 'Espírito Santo'
        WHEN 'GO' THEN 'Goiás'
        WHEN 'MA' THEN 'Maranhão'
        WHEN 'MT' THEN 'Mato Grosso'
        WHEN 'MS' THEN 'Mato Grosso do Sul'
        WHEN 'MG' THEN 'Minas Gerais'
        WHEN 'PA' THEN 'Pará'
        WHEN 'PB' THEN 'Paraíba'
        WHEN 'PR' THEN 'Paraná'
        WHEN 'PE' THEN 'Pernambuco'
        WHEN 'PI' THEN 'Piauí'
        WHEN 'RJ' THEN 'Rio de Janeiro'
        WHEN 'RN' THEN 'Rio Grande do Norte'
        WHEN 'RS' THEN 'Rio Grande do Sul'
        WHEN 'RO' THEN 'Rondônia'
        WHEN 'RR' THEN 'Roraima'
        WHEN 'SC' THEN 'Santa Catarina'
        WHEN 'SP' THEN 'São Paulo'
        WHEN 'SE' THEN 'Sergipe'
        WHEN 'TO' THEN 'Tocantins'
        ELSE customer_state
    END AS customer_state_name,

    COUNT(DISTINCT customer_unique_id) AS customer_count,
    SUM(frequency) AS total_orders,

    ROUND(SUM(monetary_value), 2) AS total_revenue,
    ROUND(AVG(monetary_value), 2) AS avg_customer_value,
    ROUND(AVG(avg_order_value), 2) AS avg_order_value,

    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(recency_days), 2) AS avg_recency_days,

    ROUND(AVG(avg_review_score), 2) AS avg_review_score,
    ROUND(AVG(avg_delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(delayed_delivery_rate), 2) AS avg_delayed_delivery_rate

FROM clean.customer_rfm_segments
WHERE customer_state IS NOT NULL
GROUP BY customer_state;

-- Validation --

SELECT *
FROM clean.pbi_state_summary
ORDER BY total_revenue DESC;

/*
Power BI Export 05 - Monthly Order Trends

Purpose:
Create monthly marketplace KPIs for time-series visuals

Grain:
One row per order month

Use in Power BI:
- Monthly revenue trend
- Monthly order trend
- Monthly customer trend
- Average review score over time
- Delayed delivery rate over time
*/

CREATE OR REPLACE VIEW clean.pbi_order_trends AS

SELECT
    -- extracting month each order purchase timestamp
    DATE_TRUNC('month', order_purchase_timestamp)::date AS order_month,

    COUNT(DISTINCT order_id) AS total_orders,   -- amount of orders in each month
    COUNT(DISTINCT customer_unique_id) AS total_customers,  -- amount of unique customers purchasing each month

    ROUND(SUM(total_payment_value), 2) AS total_revenue,    -- monthly revenue
    ROUND(AVG(total_payment_value), 2) AS avg_order_value,  -- avg payemnt value per order in each month

    ROUND(AVG(avg_review_score), 2) AS avg_review_score,    -- avg review score of orders in each month
    ROUND(AVG((delivery_days)::numeric), 2) AS avg_delivery_days,      -- avg delivery time for orders in each month
    ROUND(AVG((delayed_delivery) * 100)::numeric, 2) AS delayed_delivery_rate, -- % of delayed delivereis per month

    SUM(total_items) AS total_items_sold,       -- total sales in each month
    ROUND(SUM(product_revenue), 2) AS product_revenue,  -- product only revenue in each month
    ROUND(SUM(shipping_revenue), 2) AS shipping_revenue -- shipping revenue in each month

FROM clean.order_base
WHERE order_purchase_timestamp IS NOT NULL      -- removing orders without purchase timestamp
    AND total_payment_value IS NOT NULL     -- extra filter as there was only one transaction and it was missing payment info
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)::date;   -- aggregating all metrics at monthly level

-- Validation --

SELECT *
FROM clean.pbi_order_trends
ORDER BY order_month;

/*
Power BI Export 06 - Product Category by Customer Segment

Purpose:
Show which product categories are most associated with each customer segment

Grain:
One row per customer segment and product category

Use in Power BI:
- Top product categories by segment
- Revenue share by category
- Segment/category matrix
*/

CREATE OR REPLACE VIEW clean.pbi_category_segment_summary AS
-- connecting each order to the customer' segment 
-- used to vreate a connection between item/order level and customer level
WITH order_segments AS (
    SELECT
        ob.order_id,
        ob.customer_unique_id,
        s.customer_segment
    FROM clean.order_base AS ob
    LEFT JOIN clean.customer_rfm_segments AS s
        ON ob.customer_unique_id = s.customer_unique_id
),
-- assigning english product category to orders 
category_orders AS (
    SELECT
        os.customer_segment,

        COALESCE(
            pct.product_category_name_english,  -- assign english category if available
            p.product_category_name,    -- if english category not available assign portugese category
            'unknown'   -- if no category available assign with "unkown"
        ) AS product_category,

        COUNT(DISTINCT oi.order_id) AS order_count, -- count of how many unique orders included that category within perticular segment
        COUNT(DISTINCT os.customer_unique_id) AS customer_count,    -- count of how many customers from that segment bought that product category

        SUM(oi.price) AS product_revenue,   -- adds up the product price values for that segment/category combination
        SUM(oi.freight_value) AS shipping_revenue,  -- adds up shipping fees for that segment/category combination
        SUM(oi.price + oi.freight_value) AS total_item_value,   -- product prics and shipping fee together
        COUNT(*) AS item_count

    FROM raw.order_items AS oi  -- product category analysis requires item-level detail
    LEFT JOIN order_segments AS os  -- adds the customer segment to each order item
        ON oi.order_id = os.order_id
    LEFT JOIN raw.products AS p     -- adds product metadata, especially category name
        ON oi.product_id = p.product_id
    LEFT JOIN raw.product_category_translation AS pct   -- adds english category names
        ON p.product_category_name = pct.product_category_name
    WHERE os.customer_segment IS NOT NULL   -- removes item rows where the order could not be linked to a customer segment
    GROUP BY
        os.customer_segment,
        COALESCE(             -- this creates one result per row: customer segment + product category
            pct.product_category_name_english,
            p.product_category_name,
            'unknown'
        )
)

SELECT
    -- grouped dimensions
    customer_segment,
    product_category,
    -- activity metrics
    order_count,
    customer_count,
    item_count,
    -- formatting the money values to 2 decimals
    ROUND(product_revenue, 2) AS product_revenue,
    ROUND(shipping_revenue, 2) AS shipping_revenue,
    ROUND(total_item_value, 2) AS total_item_value,
    -- calculating average item price = product revenue / number of item rows
    -- NULLIF(item_count, 0) protects the query from division by zero
    ROUND(product_revenue / NULLIF(item_count, 0), 2) AS avg_item_price

FROM category_orders;

-- Validation -- 

SELECT *
FROM clean.pbi_category_segment_summary
ORDER BY product_revenue DESC
LIMIT 50;