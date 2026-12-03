-- Q7: ลูกค้ารายใหญ่ (ซื้อเกิน $5,000) ที่ร้านกลับขาดทุน
-- สกิล: HAVING กรองหลัง GROUP BY ได้หลายเงื่อนไข (WHERE ใช้กับค่าที่ยังไม่ได้รวมเท่านั้น)
SELECT
  customer_name,
  segment,
  COUNT(DISTINCT order_id)        AS orders,
  ROUND(SUM(sales), 0)            AS sales,
  ROUND(SUM(profit), 0)           AS profit,
  ROUND(AVG(discount) * 100, 1)   AS avg_discount_pct
FROM store
GROUP BY customer_id, customer_name, segment
HAVING SUM(sales) > 5000
   AND SUM(profit) < 0
ORDER BY profit;
