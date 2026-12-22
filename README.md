E-Commerce Analytics Engineering & Testing Pipeline (dbt Cloud + Snowflake)


Project Overview

An end-to-end Analytics Engineering and automated data quality pipeline built with dbt Cloud and Snowflake. Raw e-commerce datasets (CUSTOMERS, PRODUCTS, ORDERS) stored in ECOMMERCE_DB.RAW are transformed into modular staging views and a materialized Star Schema fact table (fct_orders), complete with automated schema tests (unique, not_null, relationships) and visual data lineage.

Architecture & Lineage Flow

[Snowflake RAW: CUSTOMERS, PRODUCTS, ORDERS]
                     │
                     ▼  {{ source() }}
     [Staging Views: stg_customers, stg_products, stg_orders]
                     │
                     ▼  {{ ref() }}
        [Marts Table: fct_orders]  ──▶  [Automated QA Tests: schema.yml]


Show Code
Download diagram SVG

Repository Structure

• models/Staging/sources.yml: Defines Snowflake raw source tables (ECOMMERCE_DB.RAW) for lineage tracking and source freshness.
• models/Staging/stg_customers.sql: Cleans whitespace, standardizes text casing, formats SIGNUP_DATE, and deduplicates customer records using ROW_NUMBER().
• models/Staging/stg_products.sql: Type-casts unit prices and stock quantities, filters invalid negative prices, and deduplicates product records.
• models/Staging/stg_orders.sql: Deduplicates order records and enforces referential integrity against stg_customers and stg_products via {{ ref() }}.
• models/marts/fct_orders.sql: Materializes the reporting-ready fact table (materialized='table') joining staged orders with customer and product attributes.
• models/marts/schema.yml: Automated dbt generic QA tests validating primary key uniqueness (unique), completeness (not_null), and foreign-key integrity (relationships) across fct_orders.

Tech Stack

• Transformation & Testing: dbt Cloud (Jinja source() & ref(), Materializations, Generic Schema Tests, Data Lineage)
• Cloud Data Warehouse: Snowflake (ECOMMERCE_DB, ECOM_WH, DBT_DEV)
• Version Control: Git & GitHub Feature-Branch / Pull Request Workflow

How to Run

1. Connect dbt Cloud to your Snowflake account (ECOMMERCE_DB database and ECOM_WH warehouse).
2. Run dbt debug to verify the Snowflake connection.
3. Run dbt build to execute all staging views, materialize fct_orders, and run all 6 automated data quality tests in a single command.
