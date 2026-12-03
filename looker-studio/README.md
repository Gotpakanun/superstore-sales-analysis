# 📊 คู่มือสร้าง Superstore Dashboard บน Looker Studio (ทีละขั้น)

เป้าหมาย: ทำ **Dashboard 2 หน้า** จากข้อมูลชุดเดียวกับที่วิเคราะห์ด้วย R และ SQL ให้คนอื่นกดเล่น / กรองข้อมูลเองได้
ใช้เวลาประมาณ **30–45 นาที** · ใช้ความรู้จาก **Live 06 – Google Data Studio** (Connect → Create → Share)

---

## 🖼️ หน้าตาที่จะได้

**หน้า 1 – Overview**
```
┌───────────────────────────────────────────────────────────────┐
│  Superstore Sales Dashboard 2014–2017        [Date range ▼]   │
│  [Region ▼]  [Category ▼]  [Segment ▼]                        │
├──────────┬──────────┬──────────┬──────────┬───────────────────┤
│  Sales   │  Profit  │  Margin  │  Orders  │  Customers        │  ← Scorecards (KPI)
├──────────┴──────────┴──────────┴──────────┴───────────────────┤
│  Sales & Profit by Month (Time series)                        │
├───────────────────────────────┬───────────────────────────────┤
│  Profit by Sub-Category (Bar) │  Profit by State (Geo map)    │
└───────────────────────────────┴───────────────────────────────┘
```

**หน้า 2 – Discount & Profit**
```
┌───────────────────────────────────────────────────────────────┐
│  "ส่วนลดเกิน 20% = ขาดทุน"                    [Region ▼]       │
├───────────────────────────────┬───────────────────────────────┤
│  Profit Margin by Discount    │  Sales by Region × Segment    │
│  Group (Bar)                  │  (Stacked bar)                │
├───────────────────────────────┴───────────────────────────────┤
│  Table: State | Sales | Profit | Avg Discount | Margin (heatmap)│
└───────────────────────────────────────────────────────────────┘
```

---

## ขั้นที่ 1 – เอาข้อมูลเข้า Google Sheets (5 นาที)

1. ไฟล์ข้อมูลอยู่ในเครื่องที่ `D:\Claude\superstore-sales-analysis\data\store.csv`
   (หรือโหลดจาก GitHub: เปิดไฟล์ [`data/store.csv`](../data/store.csv) → กดปุ่ม **Download raw file**)
2. เปิด **[sheets.new](https://sheets.new)** เพื่อสร้าง Google Sheet ใหม่ ตั้งชื่อไฟล์ว่า `Superstore Data`
3. เมนู **File → Import → Upload** → เลือก `store.csv`
   - Import location: **Replace spreadsheet**
   - Separator type: **Detect automatically**
   - ✅ ติ๊ก **Convert text to numbers, dates, and formulas**
4. เช็คว่าได้ **9,995 แถว** (หัวตาราง 1 + ข้อมูล 9,994) และคอลัมน์ `Order Date` ชิดขวา (= เป็นวันที่แล้ว ✅ ตามที่เรียนใน Live 04: ตัวเลข/วันที่ชิดขวา ข้อความชิดซ้าย)

---

## ขั้นที่ 2 – Connect: สร้าง Report และเชื่อมข้อมูล (5 นาที)

1. เข้า **[lookerstudio.google.com](https://lookerstudio.google.com)** → กด **Blank report**
2. เลือก connector **Google Sheets** → เลือกไฟล์ `Superstore Data` → worksheet `store`
   - ✅ Use first row as headers
3. กด **Add** → **Add to report**
4. ตั้งชื่อ report มุมซ้ายบนว่า **Superstore Sales Dashboard**

### ตั้งค่าชนิดข้อมูล (สำคัญ!)
เมนู **Resource → Manage added data sources → Edit** แล้วเช็คคอลัมน์ Type / Default aggregation:

| Field | Type | Default Aggregation | ทำไม |
|---|---|---|---|
| Order Date, Ship Date | Date & Time → **Date** | – | ใช้ทำกราฟตามเวลา |
| Sales, Profit | Number (หรือ **Currency → USD**) | **Sum** | |
| Discount | Number → **Percent** | **Average** | ส่วนลดต้องดูเป็นค่าเฉลี่ย ไม่ใช่ผลรวม |
| Quantity | Number | Sum | |
| State | Geo → **Country subdivision (1st level)** | – | ไม่ตั้งตรงนี้ Geo map จะขึ้น *invalid dimension* |
| City | Geo → **City** | – | |
| Postal Code | Text | – | ไม่ใช่ตัวเลขที่เอาไปบวกกัน |
| Row ID | Number | **None** | |

---

## ขั้นที่ 3 – สร้าง Calculated Fields (5 นาที)

ยังอยู่ในหน้า Edit data source → กด **Add a field → Add calculated field** แล้วสร้างทีละตัว
(💡 พิมพ์ชื่อคอลัมน์แล้ว **เลือกจาก autocomplete** จะได้ไม่พิมพ์ผิด)

| ชื่อ Field | สูตร | ตั้ง Type |
|---|---|---|
| **Profit Margin** | `SUM(Profit) / SUM(Sales)` | Number → **Percent** |
| **Order Count** | `COUNT_DISTINCT(Order ID)` | Number |
| **Customer Count** | `COUNT_DISTINCT(Customer ID)` | Number |
| **Discount Group** | ดูสูตรด้านล่าง | Text |

```sql
CASE
  WHEN Discount = 0    THEN "0%"
  WHEN Discount <= 0.2 THEN "1-20%"
  WHEN Discount <= 0.4 THEN "21-40%"
  ELSE "40%+"
END
```

> 🧠 **ทำไม Profit Margin ต้องเป็น `SUM(Profit) / SUM(Sales)`?**
> ถ้าคำนวณ margin ทีละแถวแล้วเอามาเฉลี่ย ออเดอร์ $5 กับออเดอร์ $5,000 จะมีน้ำหนักเท่ากัน ซึ่งผิด ต้อง "รวมก่อนแล้วค่อยหาร" ถึงจะได้ margin จริงของร้าน (12.5%)

กด **Done** → **Close** กลับมาที่ report

---

## ขั้นที่ 4 – Create: หน้า 1 Overview (15 นาที)

> วิธีเพิ่มกราฟ: เมนู **Insert** → เลือกชนิดกราฟ → คลิกวางบน canvas → ตั้งค่าที่แผง **Setup** ด้านขวา (Dimension = แบ่งกลุ่มตามอะไร, Metric = ตัวเลขที่จะวัด)

### 4.1 หัวข้อ + Controls (ตัวกรอง)
1. **Insert → Text** พิมพ์ `Superstore Sales Dashboard 2014–2017` (ตัวหนา ขนาด 20–24)
2. **Insert → Date range control** วางมุมขวาบน → Default date range: **Auto** (ทั้งหมด)
3. **Insert → Drop-down list** 3 อัน: Control field = **Region**, **Category**, **Segment**

### 4.2 Scorecards (KPI 5 ตัว)
**Insert → Scorecard** แล้วตั้ง Metric ทีละอัน (copy อันแรก `Ctrl+C` / `Ctrl+V` แล้วเปลี่ยน metric จะเร็วกว่า):

| Scorecard | Metric | ตัวเลขที่ควรเห็น (ไม่กรองอะไร) |
|---|---|---|
| Sales | Sales (Sum) | **2.3M** (= $2,297,201) |
| Profit | Profit (Sum) | **286.4K** (= $286,397) |
| Profit Margin | Profit Margin | **12.5%** |
| Orders | Order Count | **5,009** |
| Customers | Customer Count | **793** |

✅ ถ้าตัวเลขตรงตามตาราง แปลว่าข้อมูลถูกต้อง ตรงกับผลจาก R และ SQL

### 4.3 Time series – ยอดขายรายเดือน
- **Insert → Time series chart**
- Dimension: **Order Date** → คลิกไอคอนปฏิทินข้าง field → เปลี่ยนเป็น **Year Month**
- Metric: **Sales**, **Profit**
- จะเห็นยอดพีคช่วง ก.ย.–ธ.ค. ทุกปี

### 4.4 Bar chart – กำไรตาม Sub-Category
- **Insert → Bar chart** → แผง Style เลือกแนวนอน (**Horizontal**)
- Dimension: **Sub-Category** · Metric: **Profit**
- Sort: **Profit → Ascending** (ขาดทุนขึ้นบนสุด: Tables, Bookcases, Supplies)
- แผง Style → **Number of bars = 17** ให้แสดงครบทุกหมวด

### 4.5 Geo map – กำไรรายรัฐ
- **Insert → Geo chart**
- Dimension: **State** · Metric: **Profit** · Zoom area: **United States**
- แผง Style → Color: Min = **แดง**, Mid = **ขาว**, Max = **เขียว** → รัฐที่ขาดทุน (Texas, Ohio, Pennsylvania, Illinois) จะเป็นสีแดงชัดเจน

👉 ลองคลิกที่ Dropdown **Region = Central** แล้วดูว่าทุกกราฟเปลี่ยนตามไหม

---

## ขั้นที่ 5 – Create: หน้า 2 Discount & Profit (10 นาที)

**Page → New page** ตั้งชื่อหน้า `Discount & Profit` · ตั้ง **Theme and layout → Layout → Navigation type: Tabs** (แถบเปลี่ยนหน้าด้านบนตามที่เรียนใน Live 06)

### 5.1 Profit Margin ตาม Discount Group ⭐
- **Insert → Column chart**
- Dimension: **Discount Group** · Metric: **Profit Margin**
- Sort: **Discount Group → Ascending**
- Style → ✅ **Show data labels**
- จะเห็น 29.5% → 11.9% → **-15.3%** → **-77.4%**
- เพิ่ม Text box ด้านบน: **"ส่วนลดเกิน 20% = ขาดทุนทุกกรณี (เสียกำไรรวม $135K)"** ← นี่คือ storytelling: บอก insight ในหัวข้อเลย ไม่ต้องให้คนดูเดาเอง

### 5.2 ยอดขายตาม Region × Segment
- **Insert → Stacked column chart**
- Dimension: **Region** · Breakdown dimension: **Segment** · Metric: **Sales**

### 5.3 ตารางรัฐ + Heatmap
- **Insert → Table with heatmap**
- Dimension: **State** · Metrics: **Sales**, **Profit**, **Discount** (Average), **Profit Margin**
- Sort: **Profit → Ascending** (รัฐที่ขาดทุนหนักสุดขึ้นก่อน)
- จะเห็นว่ารัฐที่ขาดทุนมี Discount เฉลี่ย 28–39% ขณะที่ทั้งร้านเฉลี่ย 15.6%

### 5.4 (Bonus) Parameter – จำลองนโยบายเพดานส่วนลด
ตามที่เรียนใน Live 06 เรื่อง Parameter:
1. Edit data source → **Add a parameter** → ชื่อ `Discount Cap`, Data type: Number (decimal), Default value: `0.2`, Permitted values: Any
2. Add calculated field ชื่อ `Within Discount Cap`:
   ```sql
   IF(Discount <= Discount Cap, "Within cap", "Over cap")
   ```
3. ใส่ **Pie chart** (Dimension: Within Discount Cap, Metric: Profit) + **Insert → Input box** ผูกกับ parameter `Discount Cap`
4. ลองพิมพ์ 0.1 / 0.2 / 0.3 แล้วดูว่ากำไรส่วนที่ "Over cap" เปลี่ยนไปยังไง

---

## ขั้นที่ 6 – ตกแต่ง (5 นาที)

- **Theme and layout → Theme**: เลือก **Simple** หรือ **Constellation** (เรียบ อ่านง่าย)
- ใช้สีให้มีความหมายเดียวกันทั้ง dashboard: **เขียว = กำไร, แดง = ขาดทุน**
- จัดกราฟให้ขอบตรงกัน (คลิกหลายอัน → คลิกขวา → **Align / Distribute**)
- ✅ คลิก **View** มุมขวาบน เพื่อดูแบบที่คนอื่นจะเห็น

---

## ขั้นที่ 7 – Share + ใส่ใน Portfolio

1. กด **Share → Manage access** → เปลี่ยนเป็น **Anyone with the link → Viewer**
   - ไม่ต้องแชร์ Google Sheet ให้คนอื่น — โดยค่าเริ่มต้น data source ใช้สิทธิ์ของเจ้าของ (Owner's credentials) คนดูจะเห็นแค่ dashboard
2. **Copy link**
3. ถ่ายภาพหน้าจอ dashboard หน้า 1 (กด `Win + Shift + S`) บันทึกเป็น `looker_dashboard.png`
4. ส่งลิงก์ + ภาพให้ Claude แล้วจะใส่ไว้ใน README หลักของ repo ให้ (หรือใส่เองใน README ส่วน "Dashboard")

---

## 🛟 แก้ปัญหาที่เจอบ่อย

| อาการ | สาเหตุ / วิธีแก้ |
|---|---|
| Geo map ขึ้น **invalid dimension** | ยังไม่ได้ตั้ง State เป็น Geo → Country subdivision (ขั้นที่ 2) |
| Time series ไม่ขึ้น / ขึ้นเส้นเดียว | Order Date ยังเป็น Text → เปลี่ยน Type เป็น Date และตั้ง Year Month |
| Profit Margin ขึ้น 0.12 แทน 12.5% | ยังไม่ได้ตั้ง Type เป็น **Percent** |
| Profit Margin ขึ้นค่าใหญ่ผิดปกติ | สูตรเขียนเป็น `Profit / Sales` (คิดทีละแถวแล้วเอามารวม) → ต้องใช้ `SUM(Profit) / SUM(Sales)` |
| Discount รวมได้เป็นหลักพัน | Default aggregation ยังเป็น Sum → เปลี่ยนเป็น **Average** |
| Scorecard Sales ไม่ใช่ 2.3M | ยังมีตัวกรองค้าง → ล้าง Dropdown/Date range ทั้งหมด หรือเช็คว่า import ครบ 9,994 แถว |

---

## 🎤 เอาไปเล่าตอนสัมภาษณ์ยังไง

> "ผมวิเคราะห์ข้อมูลยอดขายด้วย **SQL และ R** เจอว่าส่วนลดเกิน 20% ทำให้ร้านเสียกำไร $135K แล้วทำ **Dashboard บน Looker Studio** ให้ฝ่ายขายกรองดูเองได้ตามภาค/สินค้า และมี **parameter จำลองเพดานส่วนลด** ให้ผู้บริหารลองตัดสินใจนโยบายได้ทันที"

ประโยคนี้โชว์ครบ: ดึงข้อมูล (SQL) → วิเคราะห์ (R) → สื่อสาร (Dashboard) → ช่วยตัดสินใจ (Parameter)
