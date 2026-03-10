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