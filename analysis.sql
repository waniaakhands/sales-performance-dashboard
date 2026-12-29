--Sales Performance Analysis(PostgreSQL)

-- 1. Create the Table
CREATE TABLE orders(
row_id INT, order_id TEXT, order_date DATE, ship_date DATE,
ship_mode TEXT, customer_id TEXT, customer_name TEXT, segment TEXT,
country TEXT, city TEXT, state TEXT, postal_cde TEXT, region TEXT,
  product_id TEXT, category TEXT, sub_category TEXT, product_name TEXT,
  sales NUMERIC, quantity INT, discount NUMERIC, profit NUMERIC
);


-- 2. Verify the data import
SELECT COUNT(*), MIN(order_date), MAX(order_date),
       SUM(sales), SUM(profit)
FROM orders;

-- 3. Data quality checks
SELECT
  COUNT(*) FILTER (WHERE sales IS NULL OR profit IS NULL) AS missing_values,
  COUNT(*) FILTER (WHERE ship_date < order_date) AS bad_dates,
  COUNT(*) FILTER (WHERE sales <= 0 OR quantity <= 0) AS bad_amounts,
  COUNT(*) - COUNT(DISTINCT (order_id, product_id, sales, quantity, discount, profit))
    AS possible_duplicates
FROM orders;

-- 4. Inspect possible duplicate rows
SELECT *
FROM orders
WHERE (order_id, product_id, sales, quantity, discount, profit) IN (
  SELECT order_id, product_id, sales, quantity, discount, profit
  FROM orders
  GROUP BY order_id, product_id, sales, quantity, discount, profit
  HAVING COUNT(*) > 1
)
ORDER BY row_id;

-- 5. Remove the duplicate row
DELETE FROM orders
WHERE row_id IN (
  SELECT MAX(row_id)
  FROM orders
  GROUP BY order_id, order_date, ship_date, ship_mode, customer_id,
           product_id, sales, quantity, discount, profit
  HAVING COUNT(*) > 1
);

-- 6. Loss-making regions and sub-categories
SELECT region, sub_category,
       ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(profit), 2) AS profit
FROM orders
GROUP BY region, sub_category
HAVING SUM(profit) < 0
ORDER BY profit;

-- 7. Discount and profit margin by region
SELECT region, sub_category,
       ROUND(AVG(discount) * 100, 1) AS avg_discount_pct,
       ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 1) AS margin_pct
FROM orders
WHERE sub_category IN ('Tables', 'Furnishings', 'Bookcases', 'Machines')
GROUP BY region, sub_category
ORDER BY sub_category, margin_pct;

-- 8. Profitability by discount band
SELECT
  CASE
    WHEN discount = 0 THEN '1. No discount'
    WHEN discount <= 0.2 THEN '2. Up to 20%'
    WHEN discount <= 0.4 THEN '3. Above 20% to 40%'
    ELSE '4. Above 40%'
  END AS discount_band,
  COUNT(*) AS order_lines,
  ROUND(SUM(sales), 2) AS sales,
  ROUND(SUM(profit), 2) AS profit,
  ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 1) AS margin_pct
FROM orders
GROUP BY discount_band
ORDER BY discount_band;

-- 9. Yearly sales and profit trend
SELECT EXTRACT(YEAR FROM order_date) AS year,
       ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(profit), 2) AS profit,
       ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 1) AS margin_pct
FROM orders
GROUP BY year
ORDER BY year;

-- 10. Top 10 customers by profit
SELECT customer_id, customer_name,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(sales), 2) AS sales,
       ROUND(SUM(profit), 2) AS profit
FROM orders
GROUP BY customer_id, customer_name
ORDER BY profit DESC
LIMIT 10;
