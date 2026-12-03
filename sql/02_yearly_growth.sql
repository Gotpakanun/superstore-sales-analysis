-- Q1: ยอดขายเติบโตปีละกี่ %
-- สกิล: CTE (WITH), strftime() ดึงปี, window function LAG() ดึงค่าปีก่อนหน้า
WITH yearly AS (
  SELECT
    strftime('%Y', order_date) AS order_year,
    SUM(sales)                 AS sales,
    SUM(profit)                AS profit,
    COUNT(DISTINCT order_id)   AS orders
  FROM store
  GROUP BY order_year
)
SELECT
  order_year,
  ROUND(sales, 0)                    AS sales,
  ROUND(profit, 0)                   AS profit,
  orders,
  ROUND(profit * 100.0 / sales, 1)   AS margin_pct,
  ROUND((sales / LAG(sales) OVER (ORDER BY order_year) - 1) * 100, 1) AS sales_growth_pct
FROM yearly
ORDER BY order_year;
