-- Q0: ภาพรวมธุรกิจ (KPI)
-- สกิล: SUM, COUNT(DISTINCT), MIN/MAX, ROUND
SELECT
  ROUND(SUM(sales), 2)                        AS total_sales,
  ROUND(SUM(profit), 2)                       AS total_profit,
  ROUND(SUM(profit) * 100.0 / SUM(sales), 1)  AS profit_margin_pct,
  COUNT(DISTINCT order_id)                    AS total_orders,
  COUNT(DISTINCT customer_id)                 AS total_customers,
  MIN(order_date)                             AS first_order,
  MAX(order_date)                             AS last_order
FROM store;
