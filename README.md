# 🛒 Superstore Sales & Profit Analysis (R)

วิเคราะห์ข้อมูลยอดขายร้าน **Superstore** (ร้านขายเฟอร์นิเจอร์ อุปกรณ์สำนักงาน และสินค้าไอทีในสหรัฐฯ) ปี 2014–2017
เพื่อหาคำตอบว่า **อะไรทำให้ร้านได้กำไร และอะไรทำให้ขาดทุน** ด้วยภาษา **R** (`dplyr` + `ggplot2`) และ **SQL** (SQLite) — ตอบคำถามเดียวกันด้วย 2 เครื่องมือ แล้วได้ตัวเลขตรงกัน

> โปรเจคนี้เป็นส่วนหนึ่งของการเรียน Data Science Bootcamp (DataRockie BC13) — ใช้ความรู้จาก Data Transformation, Data Visualization และ Statistics

---

## 📌 สรุปสั้น ๆ (TL;DR)

- ร้านมี **ยอดขาย $2.30M กำไร $286K (กำไร 12.5%)** จาก 5,009 ออเดอร์ / ลูกค้า 793 ราย
- ยอดขายโตขึ้น **+51%** จากปี 2014 → 2017 และพีคทุกช่วง **ปลายปี (ก.ย.–ธ.ค.)**
- **ส่วนลดเกิน 20% = ขาดทุน** — ออเดอร์ที่ลดเกิน 20% ทำให้เสียกำไรรวม **$135K**
- สินค้า 3 กลุ่มที่ขาดทุน: **Tables, Bookcases, Supplies**
- ภาค **Central** ขายได้เยอะเป็นอันดับ 3 แต่กำไรต่ำสุด (7.9%) และรัฐที่ขาดทุนหนักสุดล้วน **ให้ส่วนลดเฉลี่ยสูงกว่าค่าเฉลี่ยร้านเกือบเท่าตัว**
- (จาก SQL) ลูกค้า **25% แรกสร้างยอดขาย 55%** ของทั้งร้าน และสินค้าอย่าง **Binders ที่ทั้งประเทศได้กำไร กลับขาดทุนหนักใน Texas และ Illinois**

---

## 🎯 คำถามทางธุรกิจ

1. ภาพรวมธุรกิจเป็นยังไง ยอดขายเติบโตไหม?
2. สินค้าหมวดไหนทำกำไร หมวดไหนขาดทุน?
3. ภูมิภาคไหน และลูกค้ากลุ่มไหนขายได้มากที่สุด?
4. การให้ส่วนลดทำให้กำไรหายไหม?
5. รัฐไหนขาดทุนมากที่สุด เพราะอะไร?

## 🗂️ ข้อมูล (Dataset)

`data/store.csv` — Superstore sample dataset: **9,994 แถว 21 คอลัมน์** (1 แถว = สินค้า 1 รายการในออเดอร์)

| คอลัมน์สำคัญ | ความหมาย |
|---|---|
| `Order Date` | วันที่สั่งซื้อ |
| `Segment` | กลุ่มลูกค้า: Consumer / Corporate / Home Office |
| `Region`, `State` | ภูมิภาค และรัฐ |
| `Category`, `Sub-Category` | หมวดสินค้า และหมวดย่อย |
| `Sales`, `Quantity`, `Discount`, `Profit` | ยอดขาย จำนวน ส่วนลด (0–0.8) และกำไร |

ไม่มี missing value ในข้อมูลชุดนี้ (เช็คด้วย `colSums(is.na(store))`)

---

## 📊 ผลการวิเคราะห์

### ภาพรวม (KPI)

| Total Sales | Total Profit | Profit Margin | Orders | Customers | ช่วงเวลา |
|---:|---:|---:|---:|---:|---|
| $2,297,201 | $286,397 | 12.5% | 5,009 | 793 | 3 ม.ค. 2014 – 30 ธ.ค. 2017 |

### Q1) ยอดขายเติบโตไหม?

| ปี | ยอดขาย | เติบโต | กำไร | Margin |
|---|---:|---:|---:|---:|
| 2014 | $484,247 | – | $49,544 | 10.2% |
| 2015 | $470,533 | -2.8% | $61,619 | 13.1% |
| 2016 | $609,206 | +29.5% | $81,795 | 13.4% |
| 2017 | $733,215 | +20.4% | $93,439 | 12.7% |

![Monthly sales](images/01_monthly_sales.png)

**Insight:** ยอดขายเติบโตต่อเนื่อง (2014 → 2017 โต 51% ส่วนกำไรโต 89%) และมี **seasonality ชัดเจน** — ยอดขายพุ่งช่วง ก.ย. / พ.ย. / ธ.ค. ทุกปี และตกต่ำสุดช่วง ม.ค.–ก.พ.

### Q2) สินค้าหมวดไหนกำไร / ขาดทุน?

![Profit by sub-category](images/02_subcategory_profit.png)

| ขาดทุน | กำไร | Margin |
|---|---:|---:|
| Tables | -$17,725 | -8.6% |
| Bookcases | -$3,473 | -3.0% |
| Supplies | -$1,189 | -2.5% |

**Insight:** กำไรมาจาก **Copiers ($55.6K, margin 37%)**, Phones และ Accessories เป็นหลัก ส่วน **Tables** ขายได้ถึง $207K แต่ขาดทุน $17.7K และ **Machines** ขายได้ $189K แต่ margin แค่ 1.8%

### Q3) ภูมิภาคไหน + ลูกค้ากลุ่มไหนขายดี?

![Sales by region and segment](images/03_region_segment.png)

| Region | ยอดขาย | กำไร | Margin |
|---|---:|---:|---:|
| West | $725,458 | $108,418 | 14.9% |
| East | $678,781 | $91,523 | 13.5% |
| Central | $501,240 | $39,706 | **7.9%** |
| South | $391,722 | $46,749 | 11.9% |

**Insight:** ลูกค้ากลุ่ม **Consumer** เป็นกลุ่มที่ซื้อมากที่สุดในทุกภูมิภาค ภาค West และ East ทำเงินมากที่สุด แต่ **Central** มี margin ต่ำสุด โดยเฉพาะกลุ่ม Consumer ใน Central ที่กำไรแค่ 3.4%

### Q4) ส่วนลดทำให้กำไรหายไหม? ⭐ (Insight สำคัญที่สุด)

![Profit margin by discount](images/04_discount_margin.png)

| ส่วนลด | จำนวนรายการ | กำไรรวม | Margin |
|---|---:|---:|---:|
| 0% | 4,798 | $320,988 | 29.5% |
| 1–20% | 3,803 | $100,785 | 11.9% |
| 21–40% | 460 | -$35,817 | **-15.3%** |
| 40%+ | 933 | -$99,559 | **-77.4%** |

**Insight:** ยิ่งลดมาก margin ยิ่งตก และ **พอลดเกิน 20% ร้านขาดทุนทันที** — รายการที่ลดเกิน 20% ทำให้ขาดทุนรวม $135K (เกือบครึ่งหนึ่งของกำไรทั้งร้าน)

> 💡 **เรื่องสถิติที่น่าสนใจ:** ค่า correlation ระหว่าง discount กับ profit รายแถวเท่ากับ **-0.22** (ความสัมพันธ์ "ต่ำ" ตามเกณฑ์ที่เรียน) แต่พอ **จัดกลุ่มแล้วดูค่าเฉลี่ย** กลับเห็นผลชัดมาก — เพราะ correlation วัดแค่ความสัมพันธ์แบบเส้นตรงของแต่ละแถว และกำไรแต่ละรายการแกว่งตามขนาดออเดอร์มาก บทเรียนคือ **อย่าดูตัวเลขสถิติตัวเดียว ต้องดูกราฟประกอบเสมอ**

### Q5) รัฐไหนขาดทุนมากที่สุด?

| State | ยอดขาย | กำไร | ส่วนลดเฉลี่ย |
|---|---:|---:|---:|
| Texas | $170,188 | -$25,729 | 37% |
| Ohio | $78,258 | -$16,971 | 32% |
| Pennsylvania | $116,512 | -$15,560 | 33% |
| Illinois | $80,166 | -$12,608 | 39% |
| North Carolina | $55,603 | -$7,491 | 28% |

**Insight:** ทั้ง 5 รัฐที่ขาดทุนหนักสุดให้ **ส่วนลดเฉลี่ย 28–39%** ขณะที่ค่าเฉลี่ยทั้งร้านอยู่ที่ **15.6%** → ต้นเหตุของการขาดทุนคือนโยบายส่วนลด ไม่ใช่เพราะขายไม่ได้

---

## 💼 ข้อเสนอแนะเชิงธุรกิจ

1. **ตั้งเพดานส่วนลดไม่เกิน 20%** — ส่วนลดที่เกินกว่านั้นขาดทุนทุกกรณี (เสียกำไรไป $135K)
2. **ทบทวนราคา / ต้นทุนของ Tables และ Bookcases** — ขายได้เยอะแต่ขาดทุน อาจต้องขึ้นราคา ลดส่วนลด หรือหาซัพพลายเออร์ใหม่
3. **ตรวจสอบนโยบายส่วนลดใน Texas, Ohio, Pennsylvania, Illinois** — ส่วนลดสูงกว่าค่าเฉลี่ยร้านเกือบ 2 เท่า
4. **เตรียมสต็อกและแคมเปญช่วง Q4** — เป็นช่วงที่ยอดขายสูงสุดของทุกปี
5. **ดันสินค้า margin สูง** เช่น Copiers, Accessories, Paper (margin 25–43%)

---

## 🗄️ SQL Analysis (SQLite)

ตอบคำถามเดิมซ้ำด้วย SQL (เพื่อเช็คว่าผลตรงกับ R) และเพิ่มคำถามที่ SQL ทำได้เด่น เช่น การจัดอันดับในกลุ่ม และแบ่ง segment ลูกค้า
👉 **ดู query ทั้งหมดพร้อมผลลัพธ์ได้ที่ [`sql/RESULTS.md`](sql/RESULTS.md)**

| ไฟล์ | คำถาม | สกิล SQL ที่ใช้ |
|---|---|---|
| [`01_kpi.sql`](sql/01_kpi.sql) | KPI ภาพรวม | `SUM`, `COUNT(DISTINCT)`, `MIN/MAX` |
| [`02_yearly_growth.sql`](sql/02_yearly_growth.sql) | ยอดขายโตปีละกี่ % | CTE, `strftime`, **`LAG()`** |
| [`03_monthly_running_total.sql`](sql/03_monthly_running_total.sql) | ยอดขายสะสมรายเดือนปี 2017 | **`SUM() OVER (ORDER BY)`** running total |
| [`04_subcategory_profit.sql`](sql/04_subcategory_profit.sql) | หมวดสินค้าไหนกำไร/ขาดทุน | `GROUP BY`, `CASE WHEN` |
| [`05_top3_subcategory_by_region.sql`](sql/05_top3_subcategory_by_region.sql) | Top 3 สินค้าทำกำไรของแต่ละภาค | **`RANK() OVER (PARTITION BY)`** |
| [`06_discount_impact.sql`](sql/06_discount_impact.sql) | ส่วนลดกับ margin | `CASE WHEN` แบ่งกลุ่ม |
| [`07_customer_tiers.sql`](sql/07_customer_tiers.sql) | แบ่งลูกค้า 4 ระดับตามยอดซื้อ | **`NTILE(4)`**, subquery |
| [`08_loss_states_root_cause.sql`](sql/08_loss_states_root_cause.sql) | รัฐที่ขาดทุน + สินค้าตัวการ | CTE 2 ก้อน + **`JOIN`**, `ROW_NUMBER()` |
| [`09_big_customers_losing_money.sql`](sql/09_big_customers_losing_money.sql) | ลูกค้ารายใหญ่ที่ทำให้ร้านขาดทุน | **`HAVING`** หลายเงื่อนไข |

### สิ่งที่ SQL เจอเพิ่ม

**1) ลูกค้า 25% แรกสร้างยอดขายเกินครึ่ง (`NTILE`)**

| ระดับลูกค้า | จำนวน | ยอดขาย | % ของยอดขายทั้งร้าน | กำไร | ออเดอร์เฉลี่ย/คน |
|---|---:|---:|---:|---:|---:|
| 1-Platinum | 199 | $1,266,451 | **55.1%** | $187,855 | 7.9 |
| 2-Gold | 198 | $574,886 | 25.0% | $52,926 | 7.2 |
| 3-Silver | 198 | $330,575 | 14.4% | $32,078 | 5.9 |
| 4-Bronze | 198 | $125,290 | 5.5% | $13,538 | 4.2 |

→ ควรมีโปรแกรมดูแลลูกค้ากลุ่ม Platinum เป็นพิเศษ เพราะเสียไปแค่ไม่กี่รายก็กระทบยอดขายมาก

**2) ขาดทุนเพราะ "สินค้าในรัฐนั้น" ไม่ใช่ "ตัวสินค้า" (`JOIN` + `ROW_NUMBER`)**

| รัฐ | กำไร | ส่วนลดเฉลี่ย | สินค้าที่ขาดทุนหนักสุดในรัฐ |
|---|---:|---:|---|
| Texas | -$25,729 | 37.0% | Binders (-$14,705) |
| Ohio | -$16,971 | 32.5% | Machines (-$11,771) |
| Pennsylvania | -$15,560 | 32.9% | Binders (-$4,571) |
| Illinois | -$12,608 | 39.0% | Binders (-$7,204) |
| North Carolina | -$7,491 | 28.4% | Machines (-$5,385) |

→ **Binders** ทั้งประเทศทำกำไร $30K แต่ใน Texas ขาดทุน $14.7K — สอดคล้องกับที่รัฐเหล่านี้ให้ส่วนลดเฉลี่ยสูงเกือบ 2 เท่าของค่าเฉลี่ยร้าน (15.6%) จึงควรแก้ที่ **นโยบายส่วนลดรายรัฐ** มากกว่าเลิกขายสินค้า

**3) มีลูกค้า 17 รายที่ซื้อเกิน $5,000 แต่ร้านกลับขาดทุน (`HAVING`)** — เช่น Sean Miller ลูกค้ายอดซื้อสูงสุดของร้าน ($25,043) แต่ร้านขาดทุน $1,981 จากลูกค้ารายนี้

**4) ผลตรงกับ R ทุกตัว** — KPI, การเติบโตรายปี, กำไรรายหมวด และกลุ่มส่วนลด ได้ตัวเลขเดียวกันทั้งสองเครื่องมือ

### 🧭 อธิบาย SQL แบบเข้าใจง่าย

- **CTE (`WITH ... AS`)** = ตั้งชื่อให้ผลลัพธ์ระหว่างทาง เหมือนสร้างชีตช่วยคิดก่อนทำสรุป อ่านง่ายกว่า subquery ซ้อนกันหลายชั้น
- **Window function (`OVER`)** = คำนวณ "ข้ามแถว" โดยไม่ยุบแถวทิ้ง เช่น `LAG()` ดึงค่าแถวก่อนหน้า, `RANK() OVER (PARTITION BY region ...)` จัดอันดับใหม่ทุกครั้งที่เปลี่ยนภาค, `NTILE(4)` แบ่งเป็น 4 กลุ่มเท่า ๆ กัน
- **`WHERE` vs `HAVING`** = `WHERE` กรอง *ก่อน* รวมกลุ่ม (กรองทีละแถว) ส่วน `HAVING` กรอง *หลัง* `GROUP BY` (กรองผลรวม เช่น `SUM(sales) > 5000`)
- **ลำดับที่ SQL ทำงานจริง:** `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`

---

## 🛠️ เครื่องมือ & สกิลที่ใช้

| สิ่งที่ใช้ | ใช้ทำอะไร | เรียนจาก |
|---|---|---|
| `readr`, `janitor` | อ่าน CSV + ทำชื่อคอลัมน์ให้เป็น snake_case | Live 08 Data Transformation |
| `dplyr` | `mutate`, `case_when`, `group_by`, `summarise`, `arrange`, `slice_max`, `lag` | Live 08 |
| `lubridate` | ดึงปี / ปัดวันที่เป็นรายเดือน | Live 08 |
| `ggplot2`, `scales` | line chart, bar chart, `reorder`, `scale_fill_manual`, `position = "dodge"` | Live 09 Data Visualization |
| Statistics | margin, % growth, correlation, การจัดกลุ่มเปรียบเทียบค่าเฉลี่ย | Live 11 Statistics |
| SQL (SQLite) | CTE, window functions (`LAG`, `RANK`, `ROW_NUMBER`, `NTILE`, running total), `JOIN`, `CASE WHEN`, `HAVING`, subquery | Live 05 SQL Sprint + 5.2 Masterclass |
| GitHub Actions | ให้ GitHub รันโค้ด R และ SQL อัตโนมัติแล้วบันทึกผลกลับเข้า repo | – |

---

## 🧭 อธิบายโค้ดแบบเข้าใจง่าย (`analysis.R`)

| ขั้นตอน | โค้ดทำอะไร | เปรียบเทียบให้เห็นภาพ |
|---|---|---|
| 0. โหลด packages | `library(dplyr)` ฯลฯ | หยิบเครื่องมือออกจากกล่อง |
| 1. อ่าน + ทำความสะอาด | `read_csv()` → `clean_names()` → `mutate()` เพิ่มคอลัมน์ปี / เดือน / กลุ่มส่วนลด (`case_when`) | เปิดไฟล์ Excel แล้วเพิ่มคอลัมน์ช่วยคิด |
| 2. KPI | `summarise(sum(sales), n_distinct(order_id) ...)` | ทำตัวเลขสรุปบนหัว dashboard |
| Q1 | `group_by(order_year)` → `summarise()` → `lag()` หา % เติบโต | Pivot table แยกตามปี |
| Q2 | `group_by(sub_category)` → กราฟแท่งแนวนอน `reorder()` เรียงจากกำไรน้อย → มาก, สีแดง = ขาดทุน | Pivot + Conditional formatting |
| Q3 | `group_by(region, segment)` → `geom_col(position = "dodge")` | กราฟแท่งเทียบกลุ่ม |
| Q4 | `group_by(discount_group)` → margin ต่อกลุ่ม + `cor()` | ทดสอบสมมติฐาน "ลดเยอะ = กำไรหาย" |
| Q5 | `group_by(state)` → `arrange(profit)` → `head(5)` | หา Top 5 ที่แย่ที่สุด |
| บันทึกผล | `ggsave()` → `images/`, `write_csv()` → `outputs/` | Export กราฟและตาราง |

ทุกขั้นเชื่อมกันด้วย pipe `%>%` อ่านว่า **"แล้วก็..."** เช่น
`store %>% group_by(region) %>% summarise(sales = sum(sales))` = "เอาข้อมูล store **แล้วก็** แบ่งกลุ่มตาม region **แล้วก็** รวมยอดขาย"

---

## 📁 โครงสร้างโปรเจค

```
superstore-sales-analysis/
├── analysis.R                  # โค้ดวิเคราะห์ทั้งหมด (มีคอมเมนต์ภาษาไทย)
├── data/store.csv              # ข้อมูลดิบ
├── images/                     # กราฟที่ได้ (สร้างอัตโนมัติ)
├── outputs/                    # ตารางสรุปเป็น CSV (สร้างอัตโนมัติ)
├── looker-studio/README.md     # คู่มือสร้าง Dashboard บน Looker Studio
├── sql/
│   ├── 00_create_table.sql     # สร้างตาราง store
│   ├── 01_...sql – 09_...sql   # query ตอบคำถามธุรกิจ (มีคอมเมนต์ภาษาไทย)
│   ├── run_all.sh              # import CSV เข้า SQLite แล้วรันทุก query
│   └── RESULTS.md              # query + ผลลัพธ์ทั้งหมด (สร้างอัตโนมัติ)
└── .github/workflows/
    ├── run-analysis.yml        # สั่ง GitHub รัน analysis.R ทุกครั้งที่แก้โค้ด
    └── run-sql.yml             # สั่ง GitHub รันทุก query ใน sql/
```

## ▶️ วิธีรันเอง

**แบบที่ 1 – RStudio / Posit Cloud**
1. ดาวน์โหลด repo นี้ (ปุ่ม **Code → Download ZIP**) หรืออัปโหลดเข้า Posit Cloud
2. เปิดโปรเจคแล้วติดตั้ง packages ครั้งแรก:
   ```r
   install.packages(c("readr", "dplyr", "ggplot2", "lubridate", "janitor", "scales"))
   ```
3. รัน `source("analysis.R")` → กราฟจะอยู่ใน `images/` ตารางอยู่ใน `outputs/`

**แบบที่ 2 – SQL บน sqliteonline.com (ไม่ต้องติดตั้งอะไร)**
1. เข้า [sqliteonline.com](https://sqliteonline.com) แล้วใช้เมนู Import นำเข้า `data/store.csv` เป็นตารางชื่อ `store`
2. ตั้งชื่อคอลัมน์ให้ตรงกับ `sql/00_create_table.sql` (snake_case เช่น `order_date`, `sub_category`) — query ทุกไฟล์อ้างชื่อแบบนี้
3. copy query จากไฟล์ `sql/01_...sql` ไปรันได้เลย

**แบบที่ 3 – GitHub Actions (อัตโนมัติ)**
แก้ไข `analysis.R` หรือไฟล์ใน `sql/` แล้ว push ขึ้น GitHub → workflow จะรันให้เองและ commit ผลใหม่กลับเข้ามา (หรือกด **Actions → Run R analysis / Run SQL analysis → Run workflow**)

---

## 🚀 สิ่งที่จะทำต่อ

- [ ] ทำ Dashboard บน **Looker Studio** จากข้อมูลชุดเดียวกัน (KPI scorecard + filter ตาม Region / Category) — กำลังทำตาม [คู่มือทีละขั้น](looker-studio/README.md)
- [x] เขียนคำถามเดียวกันด้วย **SQL** เพื่อเทียบกับ R
- [ ] ทดสอบทางสถิติว่า margin ของแต่ละกลุ่มส่วนลดต่างกันอย่างมีนัยสำคัญไหม (t-test / regression)
