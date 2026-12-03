USE DATABASE RETAIL_DB;
-- CREATING QUARANTINE TABLE FOR INVENTORY 
CREATE OR REPLACE TABLE CLEAN.INVENTORY_QUARANTINE (
    start_date TEXT,
    end_date TEXT,
    stock_status VARCHAR(100),
    supplier VARCHAR(120),
    product_no VARCHAR(80),
    product_description TEXT,
    product_division VARCHAR(50),
    product_category VARCHAR(100),
    product_subcategory VARCHAR(100),
    product_segment VARCHAR(200),
    store VARCHAR(50),
    store_type VARCHAR(60),
    sales_channel VARCHAR(50),
    qty_on_hand INT,
    stocks_selling_amount DECIMAL(12,2),
    cost_of_stocks DECIMAL(12,2),
    stock_unit_selling_price DECIMAL(12,2),
    stock_unit_cost_price DECIMAL(12,2),
    error_reason VARCHAR(100) NOT NULL
);
-- FILLING CLEAN.INVENTORY_QUARANTINE TABLE WITH BAD DATA
INSERT INTO CLEAN.INVENTORY_QUARANTINE
SELECT *,
        'NEGATIVE_UNIT_COST' AS error_reason
        FROM RAW.INVENTORY_STOCK
        WHERE STOCK_UNIT_COST_PRICE < 0;

-- CREATING QUARANTINE TABLE FOR SALES
CREATE OR REPLACE TABLE CLEAN.SALES_QUARANTINE(
    transaction_date TEXT,
    sales_type VARCHAR(50),
    is_return INT,
    reason_of_return TEXT,
    supplier VARCHAR(100),
    product_no VARCHAR(80),
    product_description TEXT,
    product_division VARCHAR(50),
    product_category VARCHAR(100),
    product_subcategory VARCHAR(100),
    product_segment VARCHAR(200),
    store VARCHAR(50),
    sales_channel VARCHAR(50),
    qty_sold INT,
    sales_amount DECIMAL(12,2),
    cogs DECIMAL(12,3),
    number_of_transactions INT,
    error_reason VARCHAR(100) NOT NULL
);

-- FILLING CLEAN.SALES_QUARANTINE TABLE WITH BAD DATA
INSERT INTO CLEAN.SALES_QUARANTINE
SELECT 
    *,
    CASE
        WHEN (IS_RETURN = 0 AND QTY_SOLD > 0 AND SALES_AMOUNT = 0 AND COGS > 0 AND SALES_TYPE != 'Promo')
            THEN 'NON_PROMO_ZERO_SALES_POSITIVE_COGS'
        WHEN (IS_RETURN = 0 AND QTY_SOLD = 0 AND SALES_AMOUNT = 0 AND COGS = 0)
            THEN 'ZERO_QTY_DUMMY_TRANSACTION'
    END AS error_reason
FROM RAW.SALES
WHERE (IS_RETURN = 0 AND QTY_SOLD > 0 AND SALES_AMOUNT = 0 AND COGS > 0 AND SALES_TYPE != 'Promo')
   OR (IS_RETURN = 0 AND QTY_SOLD = 0 AND SALES_AMOUNT = 0 AND COGS = 0);
