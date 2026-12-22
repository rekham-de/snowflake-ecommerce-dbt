{{ config(materialized='table') }}

SELECT 
    o.order_id,
    c.customer_id,
    c.customer_name,
    c.city,
    c.state,
    p.product_id,
    p.product_name,
    p.category,
    o.order_date,
    o.quantity,
    o.unit_price,
    o.total_amount,
    o.order_status
FROM {{ ref('stg_orders') }} o
LEFT JOIN {{ ref('stg_customers') }} c ON o.customer_id = c.customer_id
LEFT JOIN {{ ref('stg_products') }} p ON o.product_id = p.product_id
