WITH ranked_orders AS (
    SELECT 
        TRY_TO_NUMBER(TRIM(ORDER_ID)) AS order_id,
        TRY_TO_NUMBER(TRIM(CUSTOMER_ID)) AS customer_id,
        TRY_TO_NUMBER(TRIM(PRODUCT_ID)) AS product_id,
        TRY_TO_DATE(TRIM(ORDER_DATE)) AS order_date,
        TRY_TO_NUMBER(TRIM(QUANTITY)) AS quantity,
        TRY_TO_DECIMAL(TRIM(TOTAL_AMOUNT), 10, 2) AS total_amount,
        UPPER(COALESCE(TRIM(ORDER_STATUS), 'PENDING')) AS order_status,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(ORDER_ID) 
            ORDER BY TRY_TO_DATE(TRIM(ORDER_DATE)) DESC NULLS LAST
        ) AS rn
    FROM {{ source('ecommerce_raw', 'ORDERS') }}
    WHERE ORDER_ID IS NOT NULL
      AND TRY_TO_NUMBER(TRIM(QUANTITY)) > 0
)
SELECT 
    ro.order_id,
    ro.customer_id,
    ro.product_id,
    ro.order_date,
    ro.quantity,
    p.unit_price,
    ro.total_amount,
    ro.order_status
FROM ranked_orders ro
INNER JOIN {{ ref('stg_customers') }} c ON ro.customer_id = c.customer_id
INNER JOIN {{ ref('stg_products') }} p ON ro.product_id = p.product_id
WHERE ro.rn = 1
