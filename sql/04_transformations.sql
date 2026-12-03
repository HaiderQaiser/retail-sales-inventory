USE DATABASE RETAIL_DB;
-- CREATING CLEAN TABLES USING CTAS
-- CLEAN.INVENTORY_CLEAN TABLE
CREATE OR REPLACE TABLE CLEAN.INVENTORY_CLEAN AS
SELECT
    TO_DATE(start_date) AS start_date,
    TO_DATE(end_date) AS end_date,
    stock_status,
    supplier,
    product_no,
    product_description,
    product_division,
    product_category,
    product_subcategory,
    product_segment,
    store,
    store_type,
    sales_channel,
    qty_on_hand,
    stocks_selling_amount,
    cost_of_stocks,
    stock_unit_selling_price,
    stock_unit_cost_price,
    CASE
        WHEN stock_unit_selling_price = 0 AND qty_on_hand = 0 THEN TRUE
        ELSE FALSE
    END AS flag_zero_price_oos,
    CASE
        WHEN qty_on_hand < 0 THEN TRUE
        ELSE FALSE
    END AS flag_negative_stock,
    CASE
        WHEN qty_on_hand = 0 AND cost_of_stocks != 0 THEN TRUE
        ELSE FALSE
    END AS flag_oos_valuation_residual
FROM RAW.INVENTORY_STOCK
WHERE stock_unit_cost_price >= 0;

-- CLEAN.SALES_CLEAN TABLE
CREATE OR REPLACE TABLE CLEAN.SALES_CLEAN AS
SELECT 
    TO_DATE(transaction_date) AS transaction_date,
    sales_type,
    is_return,
    supplier,
    product_no,
    product_description,
    product_division,
    product_category,
    product_subcategory,
    product_segment,
    store,
    sales_channel,
    qty_sold,
    sales_amount,
    cogs,
    number_of_transactions
FROM RAW.SALES
WHERE NOT (IS_RETURN = 0 AND QTY_SOLD > 0 AND SALES_AMOUNT = 0 AND COGS > 0 AND SALES_TYPE != 'Promo') AND -- yahan pe and ya or?
    NOT (IS_RETURN = 0 AND QTY_SOLD = 0 AND SALES_AMOUNT = 0 AND COGS = 0);

-- VERIFYING
-- 1. Row Count Reconciliation (RAW = CLEAN + QUARANTINE)
SELECT 
    'INVENTORY' AS dataset,
    (SELECT COUNT(*) FROM RAW.INVENTORY_STOCK) AS raw_rows,
    (SELECT COUNT(*) FROM CLEAN.INVENTORY_CLEAN) AS clean_rows,
    (SELECT COUNT(*) FROM CLEAN.INVENTORY_QUARANTINE) AS quarantine_rows,
    clean_rows + quarantine_rows AS total_accounted
UNION ALL
SELECT 
    'SALES' AS dataset,
    (SELECT COUNT(*) FROM RAW.SALES) AS raw_rows,
    (SELECT COUNT(*) FROM CLEAN.SALES_CLEAN) AS clean_rows,
    (SELECT COUNT(*) FROM CLEAN.SALES_QUARANTINE) AS quarantine_rows,
    clean_rows + quarantine_rows AS total_accounted;

-- 2. Inventory Flags Check
SELECT 
    SUM(CASE WHEN flag_zero_price_oos THEN 1 ELSE 0 END) AS zero_price_oos_count,
    SUM(CASE WHEN flag_negative_stock THEN 1 ELSE 0 END) AS negative_stock_count,
    SUM(CASE WHEN flag_oos_valuation_residual THEN 1 ELSE 0 END) AS oos_residual_count
FROM CLEAN.INVENTORY_CLEAN;