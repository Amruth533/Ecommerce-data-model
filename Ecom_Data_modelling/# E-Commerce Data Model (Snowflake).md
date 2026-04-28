# E-Commerce Data Model (Snowflake)

## Overview
This project demonstrates a complete end-to-end data modeling workflow using Snowflake. It transforms raw e-commerce data into a structured star schema to enable efficient analytics and business decision-making.

The goal was to simulate how real-world data pipelines convert messy, operational data into clean, analysis-ready datasets.

---

## Architecture
Raw Data → Transformation → Star Schema → Analytics

- Raw Layer (`raw` schema): Stores ingested data
- Analytics Layer (`analytics` schema): Stores dimension and fact tables

---

## Data Model

### Fact Table
- **fact_order_items**
  - Stores transactional data at order-item level
  - Includes revenue calculations

### Dimension Tables
- **dim_customers** → customer details
- **dim_products** → product categories and pricing
- **dim_campaigns** → marketing channels
- **dim_date** → time-based analysis

---

## Key Concepts Implemented
- Star Schema Design
- Fact vs Dimension Modeling
- Data Warehouse Layering (raw → analytics)
- SQL-based transformations
- Basic referential relationships (conceptual in Snowflake)

---

## Business Questions Answered
- Which campaigns drive the most revenue?
- What are the daily revenue trends?
- Who are the highest-value customers?
- Which product categories perform best?
- How does revenue vary by region?

---

## Tech Stack
- Snowflake
- SQL

---

## How to Run
1. Open Snowflake Worksheet
2. Run `ecommerce_data_model.sql` step by step
3. Query analytics tables for insights

---

## Sample Queries

### Revenue by Campaign
```sql
SELECT c.channel, SUM(f.revenue) AS revenue
FROM analytics.fact_order_items f
JOIN analytics.dim_campaigns c
ON f.campaign_id = c.campaign_id
GROUP BY c.channel;


Key Learnings
Importance of defining grain before modeling
Structuring data for scalability and performance
Separating raw and analytics layers
Translating business questions into SQL queries
```


## Key Learnings
- Importance of defining grain before modeling  
- Structuring data for scalability and performance  
- Separating raw and analytics layers  
- Translating business questions into SQL queries  

Author
Narasimha Vemuganti
Data Engineer | Data Analytics | Cloud & SQL