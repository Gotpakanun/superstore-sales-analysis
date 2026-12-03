# =============================================================
# Superstore Sales Analysis
# วิเคราะห์ยอดขายและกำไรของร้าน Superstore ด้วย R (dplyr + ggplot2)
# ใช้สิ่งที่เรียนจาก DataRockie Bootcamp: Data Transformation, Data Viz, Stats
# =============================================================

# ---- 0) โหลด packages ----------------------------------------
# ถ้ายังไม่เคยติดตั้ง ให้รันบรรทัดนี้ครั้งแรกครั้งเดียว:
# install.packages(c("readr", "dplyr", "ggplot2", "lubridate", "janitor", "scales"))
library(readr)      # อ่านไฟล์ CSV
library(dplyr)      # จัดการข้อมูล: select, filter, mutate, summarise, group_by
library(ggplot2)    # วาดกราฟ
library(lubridate)  # จัดการวันที่
library(janitor)    # clean_names() ทำชื่อคอลัมน์ให้เป็น snake_case
library(scales)     # จัดรูปแบบตัวเลขบนแกนกราฟ เช่น $ และ %

dir.create("images", showWarnings = FALSE)
dir.create("outputs", showWarnings = FALSE)

# ---- 1) อ่านข้อมูล + ทำความสะอาด --------------------------------
store <- read_csv("data/store.csv", show_col_types = FALSE) %>%
  clean_names()            # "Order Date" -> order_date, "Sub-Category" -> sub_category

glimpse(store)             # ดูโครงสร้างข้อมูล: 9,994 แถว 21 คอลัมน์

# เช็ค missing value ทุกคอลัมน์ (ควรเป็น 0 ทั้งหมด)
colSums(is.na(store))

# เพิ่มคอลัมน์ที่ต้องใช้ในการวิเคราะห์
store <- store %>%
  mutate(
    order_date  = as_date(order_date),
    order_year  = year(order_date),
    order_month = floor_date(order_date, "month"),   # ปัดวันที่เป็นต้นเดือน
    discount_group = case_when(                       # แบ่งกลุ่มส่วนลด
      discount == 0    ~ "0%",
      discount <= 0.2  ~ "1-20%",
      discount <= 0.4  ~ "21-40%",
      TRUE             ~ "40%+"
    )
  )

# ---- 2) ภาพรวมธุรกิจ (KPI) ------------------------------------
kpi <- store %>%
  summarise(
    total_sales     = sum(sales),
    total_profit    = sum(profit),
    profit_margin   = total_profit / total_sales,
    total_orders    = n_distinct(order_id),
    total_customers = n_distinct(customer_id),
    first_order     = min(order_date),
    last_order      = max(order_date)
  )
print(kpi)
write_csv(kpi, "outputs/01_kpi.csv")

# ---- Q1) ยอดขายและกำไรเติบโตไหม? (รายปี + รายเดือน) ---------------
yearly <- store %>%
  group_by(order_year) %>%
  summarise(sales  = sum(sales),
            profit = sum(profit),
            orders = n_distinct(order_id)) %>%
  mutate(margin = profit / sales,
         sales_growth = sales / lag(sales) - 1)       # % เติบโตเทียบปีก่อน
print(yearly)
write_csv(yearly, "outputs/02_yearly.csv")

monthly <- store %>%
  group_by(order_month) %>%
  summarise(sales = sum(sales))

ggplot(monthly, aes(order_month, sales)) +
  geom_line(color = "#2563eb", linewidth = 0.9) +
  geom_point(color = "#2563eb", size = 1.5) +
  geom_smooth(method = "lm", se = FALSE, color = "gray50", linetype = "dashed") +
  scale_y_continuous(labels = label_dollar()) +
  labs(title = "Monthly Sales",
       subtitle = "Dashed line = linear trend",
       x = NULL, y = "Sales") +
  theme_minimal()
ggsave("images/01_monthly_sales.png", width = 8, height = 4.5, dpi = 150, bg = "white")

# ---- Q2) สินค้าหมวดไหนทำกำไร / ขาดทุน? ---------------------------
by_subcat <- store %>%
  group_by(category, sub_category) %>%
  summarise(sales = sum(sales), profit = sum(profit), .groups = "drop") %>%
  mutate(margin = profit / sales,
         status = if_else(profit >= 0, "Profit", "Loss")) %>%
  arrange(profit)
print(by_subcat, n = Inf)
write_csv(by_subcat, "outputs/03_subcategory.csv")

ggplot(by_subcat, aes(x = profit, y = reorder(sub_category, profit), fill = status)) +
  geom_col() +
  scale_fill_manual(values = c(Loss = "#dc2626", Profit = "#16a34a")) +
  scale_x_continuous(labels = label_dollar()) +
  labs(title = "Total Profit by Sub-Category",
       subtitle = paste("Loss-making:",
                        paste(by_subcat$sub_category[by_subcat$profit < 0], collapse = ", ")),
       x = "Profit", y = NULL, fill = NULL) +
  theme_minimal()
ggsave("images/02_subcategory_profit.png", width = 8, height = 5.5, dpi = 150, bg = "white")

# ---- Q3) ภูมิภาคไหน + ลูกค้ากลุ่มไหน ขายได้มากที่สุด? ---------------
by_region <- store %>%
  group_by(region, segment) %>%
  summarise(sales = sum(sales), profit = sum(profit), .groups = "drop")
write_csv(by_region, "outputs/04_region_segment.csv")

region_total <- store %>%
  group_by(region) %>%
  summarise(sales = sum(sales), profit = sum(profit)) %>%
  mutate(margin = profit / sales) %>%
  arrange(desc(sales))
print(region_total)
write_csv(region_total, "outputs/05_region.csv")

ggplot(by_region, aes(x = reorder(region, -sales), y = sales, fill = segment)) +
  geom_col(position = "dodge") +
  scale_fill_brewer(palette = "Set2") +
  scale_y_continuous(labels = label_dollar()) +
  labs(title = "Sales by Region and Customer Segment",
       x = NULL, y = "Sales", fill = "Segment") +
  theme_minimal()
ggsave("images/03_region_segment.png", width = 8, height = 4.5, dpi = 150, bg = "white")

# ---- Q4) การให้ส่วนลดทำให้กำไรหายไหม? -----------------------------
by_discount <- store %>%
  group_by(discount_group) %>%
  summarise(orders_lines = n(),
            sales  = sum(sales),
            profit = sum(profit)) %>%
  mutate(margin = profit / sales)
print(by_discount)
write_csv(by_discount, "outputs/06_discount.csv")

# correlation ระหว่าง discount กับ profit (สถิติจาก Live 11)
discount_cor <- cor(store$discount, store$profit)
print(paste("Correlation discount vs profit:", round(discount_cor, 3)))

ggplot(by_discount, aes(x = discount_group, y = margin,
                        fill = margin > 0)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = percent(margin, accuracy = 0.1),
                vjust = if_else(margin > 0, -0.4, 1.3))) +
  scale_fill_manual(values = c(`TRUE` = "#16a34a", `FALSE` = "#dc2626")) +
  scale_y_continuous(labels = label_percent()) +
  labs(title = "Profit Margin by Discount Level",
       subtitle = paste("Correlation (discount vs profit) =", round(discount_cor, 2)),
       x = "Discount", y = "Profit margin") +
  theme_minimal()
ggsave("images/04_discount_margin.png", width = 7, height = 4.5, dpi = 150, bg = "white")

# ---- Q5) รัฐไหนขาดทุนมากที่สุด? (Top 5) -----------------------------
loss_states <- store %>%
  group_by(state) %>%
  summarise(sales = sum(sales),
            profit = sum(profit),
            avg_discount = mean(discount)) %>%
  arrange(profit) %>%
  head(5)
print(loss_states)
write_csv(loss_states, "outputs/07_loss_states.csv")

# ---- Bonus: Top 10 ลูกค้าที่สร้างยอดขายสูงสุด ------------------------
top_customers <- store %>%
  group_by(customer_name, segment) %>%
  summarise(sales = sum(sales), profit = sum(profit),
            orders = n_distinct(order_id), .groups = "drop") %>%
  slice_max(sales, n = 10)
print(top_customers)
write_csv(top_customers, "outputs/08_top_customers.csv")

message("Done! ดูกราฟในโฟลเดอร์ images/ และตารางในโฟลเดอร์ outputs/")
