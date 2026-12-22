WITH ranked_customers AS (
    SELECT 
        TRY_TO_NUMBER(TRIM(CUSTOMER_ID)) AS customer_id,
        INITCAP(TRIM(CUSTOMER_NAME)) AS customer_name,
        LOWER(TRIM(EMAIL)) AS email,
        INITCAP(COALESCE(TRIM(CITY), 'Unknown')) AS city,
        INITCAP(COALESCE(TRIM(STATE), 'Unknown')) AS state,
        TRY_TO_DATE(TRIM(SIGNUP_DATE)) AS signup_date,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(CUSTOMER_ID) 
            ORDER BY TRY_TO_DATE(TRIM(SIGNUP_DATE)) DESC NULLS LAST
        ) AS rn
    FROM {{ source('ecommerce_raw', 'CUSTOMERS') }}
    WHERE CUSTOMER_ID IS NOT NULL
)
SELECT customer_id, customer_name, email, city, state, signup_date
FROM ranked_customers
WHERE rn = 1
