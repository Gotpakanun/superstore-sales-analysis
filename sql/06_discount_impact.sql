-- Q4: การให้ส่วนลดทำให้กำไรหายไหม
-- สกิล: CASE WHEN แบ่งกลุ่ม แล้ว GROUP BY ตามกลุ่มที่สร้างขึ้น
SELECT
  CASE
    WHEN discount = 0    THEN '0%'
    WHEN discount <= 0.2 THEN '1-20%'
    WHEN discount <= 0.4 THEN '21-40%'
    ELSE '40%+'
  END                                         AS discount_group,
  COUNT(*)                                    AS order_lines,
  ROUND(SUM(sales), 0)                        AS sales,
  ROUND(SUM(profit), 0)                       AS profit,
  ROUND(SUM(profit) * 100.0 / SUM(sales), 1)  AS margin_pct
FROM store
GROUP BY discount_group
ORDER BY discount_group;
