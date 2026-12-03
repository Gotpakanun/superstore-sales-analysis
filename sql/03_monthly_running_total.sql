-- Q1.2: ยอดขายรายเดือนปี 2017 + ยอดสะสมตั้งแต่ต้นปี (Year-to-date)
-- สกิล: window function SUM() OVER (ORDER BY ...) = running total
WITH monthly AS (
  SELECT
    strftime('%Y', order_date) AS order_year,
    strftime('%m', order_date) AS order_month,
    SUM(sales)                 AS sales
  FROM store
  WHERE strftime('%Y', order_date) = '2017'
  GROUP BY order_year, order_month
)
SELECT
  order_month,
  ROUND(sales, 0)                                   AS sales,
  ROUND(SUM(sales) OVER (ORDER BY order_month), 0)  AS ytd_sales
FROM monthly
ORDER BY order_month;
