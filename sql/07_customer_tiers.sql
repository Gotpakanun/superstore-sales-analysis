-- Q6: แบ่งลูกค้าเป็น 4 ระดับตามยอดซื้อ (Customer Segmentation)
-- สกิล: NTILE(4) แบ่งลูกค้าเป็น 4 กลุ่มเท่า ๆ กัน, CASE WHEN ตั้งชื่อกลุ่ม,
--       subquery หา % ของยอดขายทั้งร้าน
WITH customer_sales AS (
  SELECT
    customer_id,
    SUM(sales)               AS sales,
    SUM(profit)              AS profit,
    COUNT(DISTINCT order_id) AS orders
  FROM store
  GROUP BY customer_id
),
tiered AS (
  SELECT *, NTILE(4) OVER (ORDER BY sales DESC) AS tier
  FROM customer_sales
)
SELECT
  CASE tier
    WHEN 1 THEN '1-Platinum'
    WHEN 2 THEN '2-Gold'
    WHEN 3 THEN '3-Silver'
    ELSE        '4-Bronze'
  END                                                          AS customer_tier,
  COUNT(*)                                                     AS customers,
  ROUND(SUM(sales), 0)                                         AS sales,
  ROUND(SUM(sales) * 100.0 / (SELECT SUM(sales) FROM store), 1) AS pct_of_total_sales,
  ROUND(SUM(profit), 0)                                        AS profit,
  ROUND(AVG(orders), 1)                                        AS avg_orders_per_customer
FROM tiered
GROUP BY tier
ORDER BY tier;
