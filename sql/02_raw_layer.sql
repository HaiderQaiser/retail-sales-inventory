USE DATABASE RETAIL_DB;
USE SCHEMA RAW;

-- TABLE FOR INVENTORY STOCK 
CREATE OR REPLACE TABLE INVENTORY_STOCK(
    start_date TEXT,
    end_date TEXT,
    stock_status TEXT,
    supplier TEXT,
    product_no TEXT,
    product_description TEXT,
    product_division TEXT,
    product_category TEXT,
    product_subcategory TEXT,
    product_segment TEXT,
    store TEXT,
    store_type TEXT,
    sales_channel TEXT,
    qty_on_hand NUMBER(12,2),
    stocks_selling_amount NUMBER(12,2),
    cost_of_stocks NUMBER(12,2),
    stock_unit_selling_price NUMBER(12,2),
    stock_unit_cost_price NUMBER(12,2)
);

-- TABLE FOR SALES
CREATE TABLE SALES (
    transaction_date TEXT,
    sales_type TEXT,
    is_return NUMBER,
    reason_of_return TEXT,
    supplier TEXT,
    product_no TEXT,
    product_description TEXT,
    product_division TEXT,
    product_category TEXT,
    product_subcategory TEXT,
    product_segment TEXT,
    store TEXT,
    sales_channel TEXT,
    qty_sold NUMBER(12,2),
    sales_amount NUMBER(12,2),
    cogs NUMBER(12,3),
    number_of_transactions NUMBER
);

CREATE OR REPLACE STAGE RETAIL_RAW_STAGE;

-- FILE FORMAT
CREATE OR REPLACE FILE FORMAT RETAIL_CSV_FORMAT
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('NULL', 'null', '');

-- COPY INTO COMMANDS
-- 1. Inventory load 
COPY INTO INVENTORY_STOCK
FROM @RETAIL_RAW_STAGE/retail_inventory_ml_apl.csv
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_CSV_FORMAT'); 

-- 2. Sales load 
COPY INTO SALES
FROM @RETAIL_RAW_STAGE/retail_sales_ml_apl.csv
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_CSV_FORMAT');

-- SEEING RESULTS
SELECT 'INVENTORY' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM INVENTORY_STOCK
UNION ALL
SELECT 'SALES' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM SALES;