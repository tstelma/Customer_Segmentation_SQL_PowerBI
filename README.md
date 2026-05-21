# Customer Segmentation Analysis with SQL and Power BI

## Project Overview

This project analyzes customer behavior in a Brazilian e-commerce marketplace using SQL and Power BI.

The main goal was to segment customers based on purchasing behavior, revenue contribution, recency, frequency, and monetary value. The analysis uses an RFM segmentation approach and enriches the results with delivery performance, customer geography, review scores, payment behavior, and product category preferences.

The final output is an interactive Power BI dashboard supported by PostgreSQL views created from multiple relational tables.

## Business Questions

This project focuses on the following questions:

- Which customer segments generate the most revenue?
- How concentrated is revenue across customer segments?
- Do high-value customers purchase repeatedly or mostly place one-time high-value orders?
- How does delivery performance vary across Brazilian states?
- Which product categories drive the most revenue and item demand?
- How do product category preferences differ across customer segments?

## Tools Used

- PostgreSQL
- SQL
- Power BI
- VS Code
- Kaggle dataset

## Dataset

The project uses the Brazilian E-Commerce Public Dataset by Olist.

The dataset contains marketplace order data from Brazilian e-commerce transactions and includes multiple related tables, such as customers, orders, order items, payments, reviews, products, sellers, geolocation, and product category translations.

For this project, the analysis focuses on delivered orders only, because cancelled or incomplete orders could distort customer value and purchasing behavior.

## SQL Workflow

The SQL workflow was organized into a layered structure, moving from raw imported data to clean analytical views and finally to Power BI-ready export views.

### 1. Raw Data Import

The original CSV files were imported into a dedicated `raw` schema in PostgreSQL. This schema stores the source tables with minimal transformation, keeping the imported dataset close to its original structure.

Main raw tables used:

- `raw.customers`
- `raw.orders`
- `raw.order_items`
- `raw.order_payments`
- `raw.order_reviews`
- `raw.products`
- `raw.sellers`
- `raw.product_category_translation`
- `raw.geolocation`

### 2. Data Quality Checks

Before building the segmentation model, I checked order statuses, row counts, join reliability, duplicated review records, missing payments, and the availability of customer, item, payment, and review data.

A key decision was to focus on delivered orders only:

```sql
WHERE order_status = 'delivered'
```
## Key Insights

### 1. Revenue is highly concentrated in a few customer segments

The largest revenue contribution came from **Big Spenders** and **Recent High Value** customers. These segments represent customers with high monetary value, even though many of them do not purchase frequently.

This suggests that the marketplace has strong one-time high-value purchase behavior, but limited evidence of repeated customer purchasing.

### 2. Repeat purchase frequency is low

The average customer purchase frequency was close to **1 order per customer**, showing that most customers in the dataset purchased only once.

Because of this, the segmentation logic was adapted to avoid overemphasizing loyalty-based segments. Instead, the analysis highlights high-value one-time customers, recent high-value customers, and at-risk high-value customers.

### 3. High-value customers are not always loyal customers

Some of the highest-spending customers placed only one delivered order. This means that high customer value in this dataset is often driven by high average order value rather than repeated purchases.

This creates a potential business opportunity around customer retention and reactivation.

### 4. Revenue and customer activity are geographically concentrated

Customer activity and revenue are strongly concentrated in Brazil’s largest states, especially **São Paulo**. Other major states such as Rio de Janeiro and Minas Gerais also contribute significantly.

This geographic concentration highlights where the marketplace has its strongest customer base.

### 5. Delivery performance varies by region

Delivery duration and delayed delivery rates differ across states. Some regions show longer average delivery times and higher delayed delivery rates, which may affect customer satisfaction and repeat purchasing behavior.

This creates an opportunity to compare high-value markets with operational delivery quality.

### 6. Product category behavior differs across segments

Product categories such as **health & beauty**, **watches & gifts**, **bed & bath**, **sports & leisure**, and **computers & accessories** were among the strongest revenue-driving categories.

The category-level analysis shows how different customer segments contribute to revenue across product groups.

## Power BI Dashboard

The final dashboadr was built in Power BI using SQL views prepared in PostgreSQL. The report is divided into four pages:

### 1. Executive Overview

This page provides a high-level summary of marketplace performance, including total revenue, total customers, total orders, average order value, customer segment revenue, monthly revenue trend, and state-level revenue concentration.

![Executive Overview](screenshots/executive_overview.png)

### 2. Customer Segment Analysis

This page focuses on RFM-based customer segments. It compares revenue, customer count, average customer value, frequency, recency, satisfaction, and delayed delivery rate across customer groups.

![Customer Segment Analysis](screenshots/customer_segment_analysis.png)

### 3. Geography & Delivery Performance

This page analyzes revenue and customer distribution across Brazilian states, alongside average delivery duration and delayed delivery rate.

![Geography & Delivery Performance](screenshots/geography_delivery.png)

### 4. Product Category Behavior

This page explores product category performance by revenue and item volume, as well as category revenue differences across customer segments.

![Product Category Behavior](screenshots/product_category_behavior.png)

## Project Files

```text
sql/
├── 00_create_raw_tables.sql
├── 01_data_quality_checks.sql
├── 02_customer_base_dataset.sql
├── 03_rfm_segmentation.sql
├── 04_rfm_segments.sql
└── 05_powerbi_exports.sql

powerbi/
└── customer_segmentation_dashboard.pbix

screenshots/
├── executive_overview.png
├── customer_segment_analysis.png
├── geography_delivery.png
└── product_category_behavior.png
```

## Limitations

- The dataset is historical and does not represent current marketplace performance.
- Most customers placed only one order, which limits the strsength of classic loyalty-based RFM segmentation.
- Recency was calculated relative to the latest order date in the dataset rather than the current date.
- The analysis focuses on delivered orders only to avoid distortion from cancelled or incomplete transactions.
- Power BI geographic mapping may interpret Brazilian state abbreviations incorrectly unless full state names and country context are provided, therefore additional condtions in SQL were required

## Conclusion

This project demonstrates how SQL can be used to transform a relational e-commerce dataset into a customer segmentation model and dashboard-ready analytical views.

The final Power BI dashboard highlights customer value concentration, low repeat purchase frequency, regional performance differences, delivery quality, and product category behavior. The analysis suggests that the marketplace generates strong value from high-spending customers, but also shows a clear opportunity to improve repeat purchasing and customer retention.