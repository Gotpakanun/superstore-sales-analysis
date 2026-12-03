# SQL Results

> ไฟล์นี้สร้างอัตโนมัติโดย `sql/run_all.sh` (SQLite 3.46.1) — อย่าแก้ไขด้วยมือ

## 01_kpi.sql

```sql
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
```

**Result**

| total_sales | total_profit | profit_margin_pct | total_orders | total_customers | first_order | last_order |
|-------------|--------------|-------------------|--------------|-----------------|-------------|------------|
| 2297200.86  | 286397.02    | 12.5              | 5009         | 793             | 2014-01-03  | 2017-12-30 |

## 02_yearly_growth.sql

```sql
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
```

**Result**

| order_year |  sales   | profit  | orders | margin_pct | sales_growth_pct |
|------------|----------|---------|--------|------------|------------------|
| 2014       | 484247.0 | 49544.0 | 969    | 10.2       |                  |
| 2015       | 470533.0 | 61619.0 | 1038   | 13.1       | -2.8             |
| 2016       | 609206.0 | 81795.0 | 1315   | 13.4       | 29.5             |
| 2017       | 733215.0 | 93439.0 | 1687   | 12.7       | 20.4             |

## 03_monthly_running_total.sql

```sql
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
```

**Result**

| order_month |  sales   | ytd_sales |
|-------------|----------|-----------|
| 01          | 43971.0  | 43971.0   |
| 02          | 20301.0  | 64273.0   |
| 03          | 58872.0  | 123145.0  |
| 04          | 36522.0  | 159666.0  |
| 05          | 44261.0  | 203928.0  |
| 06          | 52982.0  | 256909.0  |
| 07          | 45264.0  | 302174.0  |
| 08          | 63121.0  | 365295.0  |
| 09          | 87867.0  | 453161.0  |
| 10          | 77777.0  | 530938.0  |
| 11          | 118448.0 | 649386.0  |
| 12          | 83829.0  | 733215.0  |

## 04_subcategory_profit.sql

```sql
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
```

**Result**

|    category     | sub_category |  sales   |  profit  | margin_pct | status |
|-----------------|--------------|----------|----------|------------|--------|
| Furniture       | Tables       | 206966.0 | -17725.0 | -8.6       | Loss   |
| Furniture       | Bookcases    | 114880.0 | -3473.0  | -3.0       | Loss   |
| Office Supplies | Supplies     | 46674.0  | -1189.0  | -2.5       | Loss   |
| Office Supplies | Fasteners    | 3024.0   | 950.0    | 31.4       | Profit |
| Technology      | Machines     | 189239.0 | 3385.0   | 1.8        | Profit |
| Office Supplies | Labels       | 12486.0  | 5546.0   | 44.4       | Profit |
| Office Supplies | Art          | 27119.0  | 6528.0   | 24.1       | Profit |
| Office Supplies | Envelopes    | 16476.0  | 6964.0   | 42.3       | Profit |
| Furniture       | Furnishings  | 91705.0  | 13059.0  | 14.2       | Profit |
| Office Supplies | Appliances   | 107532.0 | 18138.0  | 16.9       | Profit |
| Office Supplies | Storage      | 223844.0 | 21279.0  | 9.5        | Profit |
| Furniture       | Chairs       | 328449.0 | 26590.0  | 8.1        | Profit |
| Office Supplies | Binders      | 203413.0 | 30222.0  | 14.9       | Profit |
| Office Supplies | Paper        | 78479.0  | 34054.0  | 43.4       | Profit |
| Technology      | Accessories  | 167380.0 | 41937.0  | 25.1       | Profit |
| Technology      | Phones       | 330007.0 | 44516.0  | 13.5       | Profit |
| Technology      | Copiers      | 149528.0 | 55618.0  | 37.2       | Profit |

## 05_top3_subcategory_by_region.sql

```sql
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
```

**Result**

| region  | profit_rank | sub_category | profit  |
|---------|-------------|--------------|---------|
| Central | 1           | Copiers      | 15609.0 |
| Central | 2           | Phones       | 12323.0 |
| Central | 3           | Accessories  | 7252.0  |
| East    | 1           | Copiers      | 17023.0 |
| East    | 2           | Phones       | 12315.0 |
| East    | 3           | Binders      | 11268.0 |
| South   | 1           | Phones       | 10767.0 |
| South   | 2           | Accessories  | 7005.0  |
| South   | 3           | Chairs       | 6612.0  |
| West    | 1           | Copiers      | 19327.0 |
| West    | 2           | Accessories  | 16485.0 |
| West    | 3           | Binders      | 16097.0 |

## 06_discount_impact.sql

```sql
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
```

**Result**

| discount_group | order_lines |   sales   |  profit  | margin_pct |
|----------------|-------------|-----------|----------|------------|
| 0%             | 4798        | 1087908.0 | 320988.0 | 29.5       |
| 1-20%          | 3803        | 846522.0  | 100785.0 | 11.9       |
| 21-40%         | 460         | 234138.0  | -35817.0 | -15.3      |
| 40%+           | 933         | 128632.0  | -99559.0 | -77.4      |

## 07_customer_tiers.sql

```sql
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
```

**Result**

| customer_tier | customers |   sales   | pct_of_total_sales |  profit  | avg_orders_per_customer |
|---------------|-----------|-----------|--------------------|----------|-------------------------|
| 1-Platinum    | 199       | 1266451.0 | 55.1               | 187855.0 | 7.9                     |
| 2-Gold        | 198       | 574886.0  | 25.0               | 52926.0  | 7.2                     |
| 3-Silver      | 198       | 330575.0  | 14.4               | 32078.0  | 5.9                     |
| 4-Bronze      | 198       | 125290.0  | 5.5                | 13538.0  | 4.2                     |

## 08_loss_states_root_cause.sql

```sql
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
```

**Result**

|     state      |  sales   |  profit  | avg_discount_pct | worst_sub_category | worst_sub_category_profit |
|----------------|----------|----------|------------------|--------------------|---------------------------|
| Texas          | 170188.0 | -25729.0 | 37.0             | Binders            | -14705.0                  |
| Ohio           | 78258.0  | -16971.0 | 32.5             | Machines           | -11771.0                  |
| Pennsylvania   | 116512.0 | -15560.0 | 32.9             | Binders            | -4571.0                   |
| Illinois       | 80166.0  | -12608.0 | 39.0             | Binders            | -7204.0                   |
| North Carolina | 55603.0  | -7491.0  | 28.4             | Machines           | -5385.0                   |
| Colorado       | 32108.0  | -6528.0  | 31.6             | Machines           | -4384.0                   |
| Tennessee      | 30662.0  | -5342.0  | 29.1             | Binders            | -3636.0                   |
| Arizona        | 35282.0  | -3428.0  | 30.4             | Tables             | -2282.0                   |
| Florida        | 89474.0  | -3399.0  | 29.9             | Binders            | -2761.0                   |
| Oregon         | 17431.0  | -1190.0  | 28.9             | Tables             | -1049.0                   |

## 09_big_customers_losing_money.sql

```sql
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
```

**Result**

|  customer_name   |   segment   | orders |  sales  | profit  | avg_discount_pct |
|------------------|-------------|--------|---------|---------|------------------|
| Cindy Stewart    | Consumer    | 6      | 5690.0  | -6626.0 | 20.0             |
| Grant Thornton   | Corporate   | 3      | 9351.0  | -4109.0 | 25.0             |
| Sean Braxton     | Corporate   | 7      | 8058.0  | -2083.0 | 24.1             |
| Sean Miller      | Home Office | 5      | 25043.0 | -1981.0 | 24.7             |
| Christine Phan   | Corporate   | 8      | 5888.0  | -1850.0 | 21.3             |
| Natalie Fritzler | Consumer    | 7      | 8323.0  | -1696.0 | 25.0             |
| Becky Martin     | Consumer    | 4      | 11790.0 | -1660.0 | 16.9             |
| Tom Prescott     | Consumer    | 5      | 5329.0  | -1087.0 | 46.2             |
| Zuschuss Carroll | Consumer    | 13     | 8026.0  | -1032.0 | 25.5             |
| Victoria Wilson  | Corporate   | 10     | 6134.0  | -875.0  | 16.1             |
| Joseph Airdo     | Consumer    | 8      | 6491.0  | -819.0  | 21.3             |
| Joseph Holt      | Consumer    | 6      | 7955.0  | -645.0  | 8.6              |
| Peter Fuller     | Consumer    | 4      | 9063.0  | -614.0  | 12.1             |
| Ross Baird       | Home Office | 8      | 5633.0  | -462.0  | 25.0             |
| Alex Avila       | Consumer    | 5      | 5564.0  | -363.0  | 9.1              |
| Stefania Perrino | Corporate   | 9      | 5440.0  | -270.0  | 25.0             |
| Kelly Lampkin    | Corporate   | 8      | 5016.0  | -183.0  | 29.5             |

