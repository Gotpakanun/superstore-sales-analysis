-- Q2: สินค้าหมวดย่อยไหนกำไร / ขาดทุน
-- สกิล: GROUP BY หลายคอลัมน์, CASE WHEN, ORDER BY
SELECT
  category,
  sub_category,
  ROUND(SUM(sales), 0)                        AS sales,
  ROUND(SUM(profit), 0)                       AS profit,
  ROUND(SUM(profit) * 100.0 / SUM(sales), 1)  AS margin_pct,
  CASE WHEN SUM(profit) < 0 THEN 'Loss' ELSE 'Profit' END AS status
FROM store
GROUP BY category, sub_category
ORDER BY profit;
