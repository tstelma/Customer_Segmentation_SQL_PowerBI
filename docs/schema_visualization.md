# Customer Segmentation Schema Visualization

This diagram summarizes the raw Olist tables used by the customer segmentation pipeline and the clean analytical views created for RFM segmentation.

## Raw Schema Relationships

```mermaid
erDiagram
    CUSTOMERS {
        text customer_id PK
        text customer_unique_id
        int customer_zip_code_prefix
        text customer_city
        text customer_state
    }

    ORDERS {
        text order_id PK
        text customer_id FK
        text order_status
        timestamp order_purchase_timestamp
        timestamp order_approved_at
        timestamp order_delivered_carrier_date
        timestamp order_delivered_customer_date
        timestamp order_estimated_delivery_date
    }

    ORDER_ITEMS {
        text order_id FK
        int order_item_id
        text product_id FK
        text seller_id FK
        timestamp shipping_limit_date
        numeric price
        numeric freight_value
    }

    ORDER_PAYMENTS {
        text order_id FK
        int payment_sequential
        text payment_type
        int payment_installments
        numeric payment_value
    }

    ORDER_REVIEWS {
        text review_id
        text order_id FK
        int review_score
        text review_comment_title
        text review_comment_message
        timestamp review_creation_date
        timestamp review_answer_timestamp
    }

    PRODUCTS {
        text product_id PK
        text product_category_name FK
        int product_name_lenght
        int product_description_lenght
        int product_photos_qty
        int product_weight_g
        int product_length_cm
        int product_height_cm
        int product_width_cm
    }

    SELLERS {
        text seller_id PK
        int seller_zip_code_prefix
        text seller_city
        text seller_state
    }

    PRODUCT_CATEGORY_TRANSLATION {
        text product_category_name PK
        text product_category_name_english
    }

    GEOLOCATION {
        int geolocation_zip_code_prefix
        numeric geolocation_lat
        numeric geolocation_lng
        text geolocation_city
        text geolocation_state
    }

    CUSTOMERS ||--o{ ORDERS : "customer_id"
    ORDERS ||--o{ ORDER_ITEMS : "order_id"
    ORDERS ||--o{ ORDER_PAYMENTS : "order_id"
    ORDERS ||--o{ ORDER_REVIEWS : "order_id"
    PRODUCTS ||--o{ ORDER_ITEMS : "product_id"
    SELLERS ||--o{ ORDER_ITEMS : "seller_id"
    PRODUCT_CATEGORY_TRANSLATION ||--o{ PRODUCTS : "product_category_name"
    GEOLOCATION }o..o{ CUSTOMERS : "zip_code_prefix"
    GEOLOCATION }o..o{ SELLERS : "zip_code_prefix"
```

## Analytical View Lineage

```mermaid
flowchart LR
    subgraph Raw["raw schema"]
        customers["raw.customers"]
        orders["raw.orders"]
        order_items["raw.order_items"]
        payments["raw.order_payments"]
        reviews["raw.order_reviews"]
        products["raw.products"]
        sellers["raw.sellers"]
        translation["raw.product_category_translation"]
        geolocation["raw.geolocation"]
    end

    subgraph Clean["clean schema"]
        order_base["clean.order_base<br/>1 row per delivered order"]
        customer_rfm_base["clean.customer_rfm_base<br/>1 row per customer"]
        customer_rfm_segments["clean.customer_rfm_segments<br/>RFM scores + segment label"]
    end

    subgraph BI["Power BI layer"]
        dashboard["powerbi/dashboard.pbix"]
        exports["sql/05_powerbi_exports.sql<br/>currently empty"]
    end

    orders --> order_base
    customers --> order_base
    order_items --> order_base
    payments --> order_base
    reviews --> order_base

    order_base --> customer_rfm_base
    customer_rfm_base --> customer_rfm_segments
    customer_rfm_segments --> dashboard
    customer_rfm_segments -. future export queries .-> exports

    products -. available but not used in current RFM views .-> order_items
    sellers -. available but not used in current RFM views .-> order_items
    translation -. available but not used in current RFM views .-> products
    geolocation -. available but not used in current RFM views .-> customers
```

## Current Segmentation Outputs

```mermaid
flowchart TD
    rfm_base["clean.customer_rfm_base"]
    score["Calculate RFM scores<br/>recency_score + frequency_score + monetary_score"]
    label["Assign customer_segment<br/>Champions, Loyal Customers, Big Spenders,<br/>At Risk High Value, Standard Customers, etc."]
    powerbi["Power BI dashboard"]

    rfm_base --> score --> label --> powerbi
```

Notes:

- `clean.order_base` filters to delivered orders only.
- `clean.customer_rfm_base` aggregates delivered orders to one row per `customer_unique_id`.
- `clean.customer_rfm_segments` adds RFM scoring and business segment labels.
- `raw.products`, `raw.sellers`, `raw.product_category_translation`, and `raw.geolocation` exist in the raw schema but are not currently used by the implemented RFM views.
