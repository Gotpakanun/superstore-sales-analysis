-- Q5: รัฐไหนขาดทุน + สินค้าหมวดไหนเป็นตัวการในรัฐนั้น
-- สกิล: CTE 2 ก้อน แล้ว JOIN กัน, ROW_NUMBER() หาอันดับ 1 ของแต่ละรัฐ, WHERE กรองหลังรวม
WITH state_profit AS (
  SELECT
    state,
    SUM(sales)    AS sales,
    SUM(profit)   AS profit,
    AVG(discount) AS avg_discount
  FROM store
  GROUP BY state
),
state_subcat AS (
  SELECT
    state,
    sub_category,
    SUM(profit) AS profit,
    ROW_NUMBER() OVER (PARTITION BY state ORDER BY SUM(profit)) AS loss_rank  -- 1 = ขาดทุนหนักสุด
  FROM store
  GROUP BY state, sub_category
)
SELECT
  p.state,
  ROUND(p.sales, 0)              AS sales,
  ROUND(p.profit, 0)             AS profit,
  ROUND(p.avg_discount * 100, 1) AS avg_discount_pct,
  s.sub_category                 AS worst_sub_category,
  ROUND(s.profit, 0)             AS worst_sub_category_profit
FROM state_profit AS p
JOIN state_subcat AS s
  ON s.state = p.state
 AND s.loss_rank = 1
WHERE p.profit < 0
ORDER BY p.profit
LIMIT 10;
