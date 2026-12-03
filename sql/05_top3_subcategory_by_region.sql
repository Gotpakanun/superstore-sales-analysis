-- Q3: แต่ละภูมิภาค สินค้าหมวดย่อยไหนทำกำไรสูงสุด 3 อันดับแรก
-- สกิล: CTE หลายก้อน, window function RANK() OVER (PARTITION BY ...)
--       = จัดอันดับแยกตามกลุ่ม (เหมือนจัดอันดับใหม่ทุกครั้งที่เปลี่ยน region)
WITH region_subcat AS (
  SELECT region, sub_category, SUM(profit) AS profit
  FROM store
  GROUP BY region, sub_category
),
ranked AS (
  SELECT
    region,
    sub_category,
    profit,
    RANK() OVER (PARTITION BY region ORDER BY profit DESC) AS profit_rank
  FROM region_subcat
)
SELECT region, profit_rank, sub_category, ROUND(profit, 0) AS profit
FROM ranked
WHERE profit_rank <= 3
ORDER BY region, profit_rank;
