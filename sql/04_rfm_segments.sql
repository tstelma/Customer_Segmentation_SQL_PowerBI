/*
Customer RFM Segments

Purpose:
Assign RFM scores and customer segment labels

Logic:
- Recency score - lower recency_days = better
- Frequency score - higher frequency = better
- Monetary score - higher monetary_value = better

Because this dataset is dominated by one-time buyers, frequency scoring is handled
with simple business rules instead of pure percentile scoring
*/

CREATE OR REPLACE VIEW clean.customer_rfm_segments AS   -- virtual view of this query

WITH rfm_scores AS (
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

        avg_review_score,
        avg_delivery_days,
        delayed_delivery_rate,

        total_items_purchased,
        product_revenue,
        shipping_revenue,
        avg_max_installments,

        -- splitting customers into 5 recency groups and reversing the score
        -- then thos mist recent customers get 5 instead of 1 to maintain logic
        -- lower recency_days = better
        6 - NTILE(5) OVER (
            ORDER BY recency_days ASC
        ) AS recency_score,
        -- custom scoring logic application
        -- values introduced manually due to dominance of one-time buyers across the dataset
        CASE
            WHEN frequency >= 3 THEN 5
            WHEN frequency = 2 THEN 3
            ELSE 1
        END AS frequency_score,
        -- a monetary score with logic the higher the better
        NTILE(5) OVER (
            ORDER BY monetary_value ASC
        ) AS monetary_score

    FROM clean.customer_rfm_base
),

rfm_combined AS (
    SELECT
        *,
        recency_score + frequency_score + monetary_score AS rfm_total_score,
        -- concat creates the rfm score formed by 3 values displayed together in 1 row
        -- it allows for a quick glance at customer' profile
        CONCAT(
            recency_score,
            frequency_score,
            monetary_score
        ) AS rfm_score
    FROM rfm_scores
)

-- final select statemnet with grouping logic applied --

SELECT
    *,

    CASE
        WHEN recency_score >= 4
        -- for this dataset with really rare frequency score >= 3 means at least 2 purchases which is above the avg
             AND frequency_score >= 3  
             AND monetary_score >= 4
            THEN 'Champions'    -- recent, repeat and high spending customers

        WHEN recency_score >= 3
             AND frequency_score >= 3
            THEN 'Loyal Customers'  -- bought more than once, are not too old/inactive

        WHEN recency_score >= 4
             AND monetary_score >= 4
            THEN 'Recent High Value'    -- recent and high spending customers

        WHEN frequency_score = 1
             AND monetary_score >= 4
            THEN 'Big Spenders'        -- bought once but spent a lot customers

        WHEN recency_score <= 2
             AND monetary_score >= 4
            THEN 'At Risk High Value'   -- not recent, possibly inactive, but high spending customers

        WHEN recency_score >= 4
             AND frequency_score = 1
             AND monetary_score <= 3
            THEN 'Recent Low Frequency'     -- relatively recent one-time buyers with low to medium spendings

        WHEN recency_score <= 2
             AND monetary_score <= 2
            THEN 'Low Value / Inactive'     -- low value customers with no recent purchases and overall low spending

        ELSE 'Standard Customers'       -- a bucket for all the remaining customers
    END AS customer_segment

FROM rfm_combined;


-- Checking the customer segment distribution --

SELECT
    customer_segment,
    COUNT(*) AS customer_count, -- count of customers for each segment
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS customer_share_pct,   -- calculates percentage of all customers belonging to each segment 
    ROUND(SUM(monetary_value), 2) AS total_revenue, -- adding up total customers spemndings in each segment 
    ROUND(AVG(monetary_value), 2) AS avg_customer_value, -- total avg spending per customer in each segment
    ROUND(AVG(frequency), 2) AS avg_frequency,  -- avg amount of orders placed in each segment 
    ROUND(AVG(recency_days), 2) AS avg_recency_days,    -- how recently on average the orders were placed in each segment
    ROUND(AVG(avg_review_score), 2) AS avg_review_score,    -- avg review score per segment
    ROUND(AVG(delayed_delivery_rate), 2) AS avg_delayed_delivery_rate   -- avg delayed delivery rate per segment
FROM clean.customer_rfm_segments
GROUP BY customer_segment   -- turning customer-level rows into segment-level rows
ORDER BY total_revenue DESC;    -- displaying most financially important segments on top

-- Inspecting TOP 20 customers based on segmentation --

SELECT
    customer_unique_id,
    customer_state,
    recency_days,
    frequency,
    monetary_value,
    recency_score,
    frequency_score,
    monetary_score,
    rfm_score,
    rfm_total_score,
    customer_segment
FROM clean.customer_rfm_segments
ORDER BY monetary_value DESC
LIMIT 30;

-- The marketplace shows strong one-time high-value purchases, but limited repeat purchasing behavior, suggesting retention opportunities

-- Segment quality check
-- comparing segment size, revenue share, average frequency, recency, and monetary value

SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS customer_share_pct,

    ROUND(SUM(monetary_value), 2) AS total_revenue,
    ROUND(SUM(monetary_value) * 100.0 / SUM(SUM(monetary_value)) OVER (), 2) AS revenue_share_pct,

    ROUND(AVG(monetary_value), 2) AS avg_customer_value,
    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(recency_days), 2) AS avg_recency_days,
    ROUND(AVG(avg_review_score), 2) AS avg_review_score,
    ROUND(AVG(delayed_delivery_rate), 2) AS avg_delayed_delivery_rate
FROM clean.customer_rfm_segments
GROUP BY customer_segment
ORDER BY total_revenue DESC;