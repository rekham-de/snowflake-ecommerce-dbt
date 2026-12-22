WITH ranked_products AS (
    SELECT 
        TRY_TO_NUMBER(TRIM(PRODUCT_ID)) AS product_id,
        INITCAP(TRIM(PRODUCT_NAME)) AS product_name,
        UPPER(COALESCE(TRIM(CATEGORY), 'UNCATEGORIZED')) AS category,
        TRY_TO_DECIMAL(TRIM(UNIT_PRICE), 10, 2) AS unit_price,
        COALESCE(TRY_TO_NUMBER(TRIM(STOCK_QTY)), 0) AS stock_qty,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(PRODUCT_ID) 
            ORDER BY TRY_TO_DECIMAL(TRIM(UNIT_PRICE), 10, 2) DESC NULLS LAST
        ) AS rn
    FROM {{ source('ecommerce_raw', 'PRODUCTS') }}
    WHERE PRODUCT_ID IS NOT NULL
      AND TRY_TO_DECIMAL(TRIM(UNIT_PRICE), 10, 2) >= 0
)
SELECT product_id, product_name, category, unit_price, stock_qty
FROM ranked_products
WHERE rn = 1
