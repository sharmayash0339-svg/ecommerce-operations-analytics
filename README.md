# E-Commerce Operations & Revenue Leakage Analytics

## Executive Summary
While top-line sales order volume remains strong, a significant portion of potential revenue is frequently lost to operational friction. This project analyzes a localized e-commerce database to identify bottlenecks in the fulfillment pipeline. By tracking order statuses from purchase to delivery, this dashboard uncovers "invisible" revenue leakage caused by delayed warehouse dispatches and temporary compliance holds, providing actionable insights for the Operations and Finance teams.

## Tech Stack
* **Database Management & Querying:** SQL (Data Extraction, Joins, Data Cleaning, View Creation)
* **Data Visualization:** Power BI (Interactive Dashboards, DAX, KPI Tracking)
* **Concepts:** Supply Chain Analytics, Revenue Modeling, ETL Processes

## Key Stakeholder Questions
This analysis was designed to answer the following operational questions:
1. **The Revenue Trend Impact:** How much potential revenue is currently trapped in "Delayed Dispatch" or "Compliance Holds"?
2. **Geographic Risk:** Are specific regions or cities disproportionately affected by fulfillment delays, risking our highest-value regional markets?
3. **The Cancellation Bottleneck:** At what specific operational stage (processing, transit, or hold) are we losing the most realized revenue to customer cancellations?
4. **Product Line Vulnerability:** Which high-value product categories are most frequently caught in compliance holds or delayed dispatches?

## Data Structure
The analysis was performed on a relational database consisting of three primary tables:
* `orders_dataset_12000` (12,000+ rows): Tracks order IDs, customer IDs, purchase dates, and current fulfillment status.
* `order_items_dataset_30000` (30,000+ rows): Contains item-level pricing, freight values, and product IDs.
* `customers_dataset_10000` (10,000+ rows): Maps customer IDs to geographic locations (City, State).

## The Data Pipeline & Transformation Layer
Instead of loading raw tables directly into the BI tool, I engineered a **SQL View** to act as a transformation layer. This query cleans the data, joins the necessary tables, and creates a custom `operational_status` logic column to flag delayed orders (e.g., flagging orders still "processing" after 5 days).

```sql
-- Creating the Analytical View for the Power BI Dashboard
CREATE VIEW vw_ecommerce_analytical_view AS

SELECT 
    o.order_id,
    o.customer_id,
    o.order_date,
    c.customer_state,
    c.customer_city,
    i.product_id,
    i.price AS item_revenue,
    o.order_status,
    
    -- Custom business-logic column for operational status 
    CASE 
        WHEN o.order_status = 'delivered' THEN 'Completed'
        WHEN o.order_status = 'canceled' THEN 'Customer Canceled'
        WHEN o.order_status IN ('processing', 'invoiced') AND DATEDIFF(day, o.order_date, GETDATE()) > 5 THEN 'Delayed Dispatch'
        WHEN o.order_status IN ('hold', 'unavailable') THEN 'Compliance/Verification Hold'
        ELSE 'Processing/In-Transit'
    END AS operational_status

FROM 
    orders_dataset_12000 o
JOIN 
    order_items_dataset_30000 i ON o.order_id = i.order_id
JOIN 
    customers_dataset_10000 c ON o.customer_id = c.customer_id;

## The Power BI Dashboard
![Operations Dashboard](dashboard.png)


